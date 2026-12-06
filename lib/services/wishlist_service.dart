import '../models/contribution.dart';
import '../models/wishlist.dart';
import '../models/wishlist_item.dart';

abstract class WishlistService {
  Future<Wishlist?> getWishlistForOwner(String ownerId);

  Future<Wishlist?> getWishlistBySlug(String slug);

  Stream<Wishlist?> watchWishlistBySlug(String slug);

  Future<Wishlist> createWishlist({
    required String ownerId,
    required String coupleDisplayName,
    required String slug,
  });

  Future<bool> isSlugAvailable(String slug);

  Stream<List<WishlistItem>> watchItems(String wishlistId);

  Future<List<WishlistItem>> getItems(String wishlistId);

  Future<WishlistItem> addItem({
    required String wishlistId,
    required String title,
    required double targetAmount,
    String? description,
  });

  Future<WishlistItem> updateItem({
    required String wishlistId,
    required WishlistItem item,
  });

  Future<void> deleteItem({
    required String wishlistId,
    required String itemId,
  });

  Stream<List<Contribution>> watchContributions(String wishlistId);

  Future<Contribution> contribute({
    required String wishlistId,
    required String itemId,
    required double amount,
    required bool isAnonymous,
    String? guestName,
    required String paymentRef,
  });
}
