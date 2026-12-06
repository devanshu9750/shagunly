import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/contribution.dart';
import '../../models/wishlist.dart';
import '../../models/wishlist_item.dart';
import '../wishlist_service.dart';

class FirebaseWishlistService implements WishlistService {
  FirebaseWishlistService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _wishlists =>
      _db.collection('wishlists');

  String _normalizeSlug(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  Wishlist _wishlistFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final createdAt = data['createdAt'];
    return Wishlist(
      id: doc.id,
      ownerId: data['ownerId'] as String? ?? '',
      coupleDisplayName: data['coupleDisplayName'] as String? ?? '',
      slug: data['slug'] as String? ?? '',
      createdAt: createdAt is Timestamp
          ? createdAt.toDate()
          : DateTime.tryParse(createdAt?.toString() ?? '') ?? DateTime.now(),
    );
  }

  @override
  Future<Wishlist?> getWishlistForOwner(String ownerId) async {
    final snap =
        await _wishlists.where('ownerId', isEqualTo: ownerId).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return _wishlistFromDoc(snap.docs.first);
  }

  @override
  Future<Wishlist?> getWishlistBySlug(String slug) async {
    final snap =
        await _wishlists.where('slug', isEqualTo: slug).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return _wishlistFromDoc(snap.docs.first);
  }

  @override
  Stream<Wishlist?> watchWishlistBySlug(String slug) {
    return _wishlists.where('slug', isEqualTo: slug).limit(1).snapshots().map(
      (snap) {
        if (snap.docs.isEmpty) return null;
        return _wishlistFromDoc(snap.docs.first);
      },
    );
  }

  @override
  Future<bool> isSlugAvailable(String slug) async {
    final normalized = _normalizeSlug(slug);
    if (normalized.isEmpty) return false;
    final existing = await getWishlistBySlug(normalized);
    return existing == null;
  }

  @override
  Future<Wishlist> createWishlist({
    required String ownerId,
    required String coupleDisplayName,
    required String slug,
  }) async {
    final existing = await getWishlistForOwner(ownerId);
    if (existing != null) {
      throw Exception('You already have a wishlist');
    }
    final normalized = _normalizeSlug(slug);
    if (normalized.isEmpty) {
      throw Exception('Slug is invalid');
    }
    if (!await isSlugAvailable(normalized)) {
      throw Exception('This link is already taken');
    }

    final doc = _wishlists.doc();
    final wishlist = Wishlist(
      id: doc.id,
      ownerId: ownerId,
      coupleDisplayName: coupleDisplayName.trim(),
      slug: normalized,
      createdAt: DateTime.now(),
    );
    await doc.set({
      'ownerId': wishlist.ownerId,
      'coupleDisplayName': wishlist.coupleDisplayName,
      'slug': wishlist.slug,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return wishlist;
  }

  @override
  Stream<List<WishlistItem>> watchItems(String wishlistId) {
    return _wishlists
        .doc(wishlistId)
        .collection('items')
        .orderBy('sortOrder')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => WishlistItem.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<List<WishlistItem>> getItems(String wishlistId) async {
    final snap = await _wishlists
        .doc(wishlistId)
        .collection('items')
        .orderBy('sortOrder')
        .get();
    return snap.docs
        .map((doc) => WishlistItem.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<WishlistItem> addItem({
    required String wishlistId,
    required String title,
    required double targetAmount,
    String? description,
  }) async {
    if (title.trim().isEmpty) {
      throw Exception('Title is required');
    }
    if (targetAmount <= 0) {
      throw Exception('Budget must be greater than 0');
    }

    final col = _wishlists.doc(wishlistId).collection('items');
    final existing = await col.get();
    final doc = col.doc();
    final item = WishlistItem(
      id: doc.id,
      title: title.trim(),
      description:
          description?.trim().isEmpty == true ? null : description?.trim(),
      targetAmount: targetAmount,
      fundedAmount: 0,
      sortOrder: existing.size,
    );
    await doc.set(item.toMap());
    return item;
  }

  @override
  Future<WishlistItem> updateItem({
    required String wishlistId,
    required WishlistItem item,
  }) async {
    if (item.title.trim().isEmpty) {
      throw Exception('Title is required');
    }
    if (item.targetAmount <= 0) {
      throw Exception('Budget must be greater than 0');
    }
    await _wishlists
        .doc(wishlistId)
        .collection('items')
        .doc(item.id)
        .update(item.toMap());
    return item;
  }

  @override
  Future<void> deleteItem({
    required String wishlistId,
    required String itemId,
  }) async {
    await _wishlists
        .doc(wishlistId)
        .collection('items')
        .doc(itemId)
        .delete();
  }

  @override
  Stream<List<Contribution>> watchContributions(String wishlistId) {
    return _wishlists
        .doc(wishlistId)
        .collection('contributions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        final data = doc.data();
        final createdAt = data['createdAt'];
        return Contribution(
          id: doc.id,
          itemId: data['itemId'] as String? ?? '',
          guestName: data['guestName'] as String?,
          isAnonymous: data['isAnonymous'] as bool? ?? true,
          amount: (data['amount'] as num?)?.toDouble() ?? 0,
          status: data['status'] as String? ?? 'mock_success',
          createdAt: createdAt is Timestamp
              ? createdAt.toDate()
              : DateTime.tryParse(createdAt?.toString() ?? '') ?? DateTime.now(),
          paymentRef: data['paymentRef'] as String?,
        );
      }).toList();
    });
  }

  @override
  Future<Contribution> contribute({
    required String wishlistId,
    required String itemId,
    required double amount,
    required bool isAnonymous,
    String? guestName,
    required String paymentRef,
  }) async {
    if (amount <= 0) {
      throw Exception('Amount must be greater than 0');
    }

    final anonymous =
        isAnonymous || guestName == null || guestName.trim().isEmpty;

    final itemRef =
        _wishlists.doc(wishlistId).collection('items').doc(itemId);
    final contribRef =
        _wishlists.doc(wishlistId).collection('contributions').doc();

    return _db.runTransaction((tx) async {
      final itemSnap = await tx.get(itemRef);
      if (!itemSnap.exists) {
        throw Exception('Item not found');
      }
      final item = WishlistItem.fromMap(itemSnap.id, itemSnap.data()!);
      if (item.remaining <= 0) {
        throw Exception('This item is already fully funded');
      }
      if (amount > item.remaining) {
        throw Exception(
          'Amount exceeds remaining ₹${item.remaining.toStringAsFixed(0)}',
        );
      }
      tx.update(itemRef, {'fundedAmount': item.fundedAmount + amount});

      final contribution = Contribution(
        id: contribRef.id,
        itemId: itemId,
        guestName: anonymous ? null : guestName.trim(),
        isAnonymous: anonymous,
        amount: amount,
        status: 'mock_success',
        createdAt: DateTime.now(),
        paymentRef: paymentRef,
      );
      tx.set(contribRef, {
        ...contribution.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return contribution;
    });
  }
}
