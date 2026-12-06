import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../models/contribution.dart';
import '../../models/user_profile.dart';
import '../../models/wishlist.dart';
import '../../models/wishlist_item.dart';

class StoredUser {
  StoredUser({required this.profile, required this.password});

  UserProfile profile;
  String password;
}

/// In-browser / local persistence that mirrors the Firestore data shape.
class LocalStore {
  LocalStore({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  static const _prefsKey = 'shagunly_local_store_v1';
  static const _sessionKey = 'shagunly_session_user_id';

  final Uuid _uuid;
  final Map<String, StoredUser> users = {};
  final Map<String, Wishlist> wishlists = {};
  final Map<String, List<WishlistItem>> itemsByWishlist = {};
  final Map<String, List<Contribution>> contributionsByWishlist = {};

  final _wishlistControllers = <String, StreamController<Wishlist?>>{};
  final _itemsControllers = <String, StreamController<List<WishlistItem>>>{};
  final _contributionsControllers =
      <String, StreamController<List<Contribution>>>{};

  String? sessionUserId;

  String newId() => _uuid.v4();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    sessionUserId = prefs.getString(_sessionKey);

    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;

    final data = jsonDecode(raw) as Map<String, dynamic>;

    final usersMap = data['users'] as Map<String, dynamic>? ?? {};
    users.clear();
    usersMap.forEach((id, value) {
      final map = value as Map<String, dynamic>;
      users[id] = StoredUser(
        profile: UserProfile.fromMap(id, map),
        password: map['password'] as String? ?? '',
      );
    });

    final wishlistsMap = data['wishlists'] as Map<String, dynamic>? ?? {};
    wishlists.clear();
    wishlistsMap.forEach((id, value) {
      wishlists[id] = Wishlist.fromMap(id, value as Map<String, dynamic>);
    });

    final itemsMap = data['items'] as Map<String, dynamic>? ?? {};
    itemsByWishlist.clear();
    itemsMap.forEach((wishlistId, value) {
      final list = (value as List<dynamic>).map((e) {
        final map = e as Map<String, dynamic>;
        return WishlistItem.fromMap(map['id'] as String, map);
      }).toList();
      itemsByWishlist[wishlistId] = list;
    });

    final contribMap = data['contributions'] as Map<String, dynamic>? ?? {};
    contributionsByWishlist.clear();
    contribMap.forEach((wishlistId, value) {
      final list = (value as List<dynamic>).map((e) {
        final map = e as Map<String, dynamic>;
        return Contribution.fromMap(map['id'] as String, map);
      }).toList();
      contributionsByWishlist[wishlistId] = list;
    });
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'users': {
        for (final entry in users.entries)
          entry.key: {
            ...entry.value.profile.toMap(),
            'password': entry.value.password,
          },
      },
      'wishlists': {
        for (final entry in wishlists.entries) entry.key: entry.value.toMap(),
      },
      'items': {
        for (final entry in itemsByWishlist.entries)
          entry.key: [
            for (final item in entry.value) {'id': item.id, ...item.toMap()},
          ],
      },
      'contributions': {
        for (final entry in contributionsByWishlist.entries)
          entry.key: [
            for (final c in entry.value) {'id': c.id, ...c.toMap()},
          ],
      },
    };
    await prefs.setString(_prefsKey, jsonEncode(payload));
    if (sessionUserId == null) {
      await prefs.remove(_sessionKey);
    } else {
      await prefs.setString(_sessionKey, sessionUserId!);
    }
  }

  Wishlist? findBySlug(String slug) {
    for (final wishlist in wishlists.values) {
      if (wishlist.slug == slug) return wishlist;
    }
    return null;
  }

  Wishlist? findByOwner(String ownerId) {
    for (final wishlist in wishlists.values) {
      if (wishlist.ownerId == ownerId) return wishlist;
    }
    return null;
  }

  Stream<Wishlist?> watchWishlistBySlug(String slug) {
    final key = 'slug:$slug';
    final controller = _wishlistControllers.putIfAbsent(
      key,
      () => StreamController<Wishlist?>.broadcast(),
    );
    scheduleMicrotask(() {
      if (!controller.isClosed) {
        controller.add(findBySlug(slug));
      }
    });
    return controller.stream;
  }

  void emitWishlistBySlug(String slug) {
    _wishlistControllers['slug:$slug']?.add(findBySlug(slug));
  }

  Stream<List<WishlistItem>> watchItems(String wishlistId) {
    final controller = _itemsControllers.putIfAbsent(
      wishlistId,
      () => StreamController<List<WishlistItem>>.broadcast(),
    );
    scheduleMicrotask(() {
      if (!controller.isClosed) {
        final items = List<WishlistItem>.from(
          itemsByWishlist[wishlistId] ?? const [],
        )..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        controller.add(items);
      }
    });
    return controller.stream;
  }

  void emitItems(String wishlistId) {
    final items = List<WishlistItem>.from(
      itemsByWishlist[wishlistId] ?? const [],
    )..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _itemsControllers[wishlistId]?.add(items);
  }

  Stream<List<Contribution>> watchContributions(String wishlistId) {
    final controller = _contributionsControllers.putIfAbsent(
      wishlistId,
      () => StreamController<List<Contribution>>.broadcast(),
    );
    scheduleMicrotask(() {
      if (!controller.isClosed) {
        final list = List<Contribution>.from(
          contributionsByWishlist[wishlistId] ?? const [],
        )..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        controller.add(list);
      }
    });
    return controller.stream;
  }

  void emitContributions(String wishlistId) {
    final list = List<Contribution>.from(
      contributionsByWishlist[wishlistId] ?? const [],
    )..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _contributionsControllers[wishlistId]?.add(list);
  }
}
