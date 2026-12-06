import '../../models/contribution.dart';
import '../../models/wishlist.dart';
import '../../models/wishlist_item.dart';
import '../wishlist_service.dart';
import 'local_store.dart';

class LocalWishlistService implements WishlistService {
  LocalWishlistService(this._store);

  final LocalStore _store;

  String _normalizeSlug(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  @override
  Future<Wishlist?> getWishlistForOwner(String ownerId) async {
    return _store.findByOwner(ownerId);
  }

  @override
  Future<Wishlist?> getWishlistBySlug(String slug) async {
    return _store.findBySlug(slug);
  }

  @override
  Stream<Wishlist?> watchWishlistBySlug(String slug) {
    return _store.watchWishlistBySlug(slug);
  }

  @override
  Future<bool> isSlugAvailable(String slug) async {
    final normalized = _normalizeSlug(slug);
    if (normalized.isEmpty) return false;
    return _store.findBySlug(normalized) == null;
  }

  @override
  Future<Wishlist> createWishlist({
    required String ownerId,
    required String coupleDisplayName,
    required String slug,
  }) async {
    final existing = _store.findByOwner(ownerId);
    if (existing != null) {
      throw Exception('You already have a wishlist');
    }

    final normalized = _normalizeSlug(slug);
    if (normalized.isEmpty) {
      throw Exception('Slug is invalid');
    }
    if (_store.findBySlug(normalized) != null) {
      throw Exception('This link is already taken');
    }

    final wishlist = Wishlist(
      id: _store.newId(),
      ownerId: ownerId,
      coupleDisplayName: coupleDisplayName.trim(),
      slug: normalized,
      createdAt: DateTime.now(),
    );
    _store.wishlists[wishlist.id] = wishlist;
    _store.itemsByWishlist[wishlist.id] = [];
    _store.contributionsByWishlist[wishlist.id] = [];
    await _store.save();
    _store.emitWishlistBySlug(normalized);
    return wishlist;
  }

  @override
  Stream<List<WishlistItem>> watchItems(String wishlistId) {
    return _store.watchItems(wishlistId);
  }

  @override
  Future<List<WishlistItem>> getItems(String wishlistId) async {
    final items = List<WishlistItem>.from(
      _store.itemsByWishlist[wishlistId] ?? const [],
    )..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items;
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

    final current = _store.itemsByWishlist.putIfAbsent(wishlistId, () => []);
    final item = WishlistItem(
      id: _store.newId(),
      title: title.trim(),
      description: description?.trim().isEmpty == true
          ? null
          : description?.trim(),
      targetAmount: targetAmount,
      fundedAmount: 0,
      sortOrder: current.length,
    );
    current.add(item);
    await _store.save();
    _store.emitItems(wishlistId);
    return item;
  }

  @override
  Future<WishlistItem> updateItem({
    required String wishlistId,
    required WishlistItem item,
  }) async {
    final current = _store.itemsByWishlist[wishlistId];
    if (current == null) {
      throw Exception('Wishlist not found');
    }
    final index = current.indexWhere((e) => e.id == item.id);
    if (index < 0) {
      throw Exception('Item not found');
    }
    if (item.title.trim().isEmpty) {
      throw Exception('Title is required');
    }
    if (item.targetAmount <= 0) {
      throw Exception('Budget must be greater than 0');
    }
    current[index] = item;
    await _store.save();
    _store.emitItems(wishlistId);
    return item;
  }

  @override
  Future<void> deleteItem({
    required String wishlistId,
    required String itemId,
  }) async {
    final current = _store.itemsByWishlist[wishlistId];
    if (current == null) return;
    current.removeWhere((e) => e.id == itemId);
    await _store.save();
    _store.emitItems(wishlistId);
  }

  @override
  Stream<List<Contribution>> watchContributions(String wishlistId) {
    return _store.watchContributions(wishlistId);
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

    final items = _store.itemsByWishlist[wishlistId];
    if (items == null) {
      throw Exception('Wishlist not found');
    }
    final index = items.indexWhere((e) => e.id == itemId);
    if (index < 0) {
      throw Exception('Item not found');
    }

    final item = items[index];
    if (item.remaining <= 0) {
      throw Exception('This item is already fully funded');
    }
    if (amount > item.remaining) {
      throw Exception(
        'Amount exceeds remaining ₹${item.remaining.toStringAsFixed(0)}',
      );
    }

    final anonymous = isAnonymous ||
        guestName == null ||
        guestName.trim().isEmpty;

    final contribution = Contribution(
      id: _store.newId(),
      itemId: itemId,
      guestName: anonymous ? null : guestName.trim(),
      isAnonymous: anonymous,
      amount: amount,
      status: 'mock_success',
      createdAt: DateTime.now(),
      paymentRef: paymentRef,
    );

    items[index] = item.copyWith(fundedAmount: item.fundedAmount + amount);

    _store.contributionsByWishlist
        .putIfAbsent(wishlistId, () => [])
        .add(contribution);

    await _store.save();
    _store.emitItems(wishlistId);
    _store.emitContributions(wishlistId);

    final wishlist = _store.wishlists[wishlistId];
    if (wishlist != null) {
      _store.emitWishlistBySlug(wishlist.slug);
    }

    return contribution;
  }
}
