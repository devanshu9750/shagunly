import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:signals/signals_flutter.dart';

import '../models/contribution.dart';
import '../models/wishlist.dart';
import '../models/wishlist_item.dart';
import '../services/service_locator.dart';
import 'auth_signals.dart';

class CoupleSignals {
  final wishlist = signal<Wishlist?>(null);
  final items = signal<List<WishlistItem>>([]);
  final contributions = signal<List<Contribution>>([]);
  final loading = signal(false);
  final error = signal<String?>(null);
  final busy = signal(false);

  StreamSubscription<List<WishlistItem>>? _itemsSub;
  StreamSubscription<List<Contribution>>? _contribSub;

  Future<void> loadForCurrentUser() async {
    final user = authSignals.currentUser.value;
    if (user == null) {
      wishlist.value = null;
      items.value = [];
      contributions.value = [];
      return;
    }

    loading.value = true;
    error.value = null;
    try {
      final wl = await ServiceLocator.instance.wishlists
          .getWishlistForOwner(user.id);
      wishlist.value = wl;
      await _bindStreams(wl?.id);
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading.value = false;
    }
  }

  Future<void> _bindStreams(String? wishlistId) async {
    await _itemsSub?.cancel();
    await _contribSub?.cancel();
    items.value = [];
    contributions.value = [];
    if (wishlistId == null) return;

    _itemsSub = ServiceLocator.instance.wishlists
        .watchItems(wishlistId)
        .listen((value) => items.value = value);
    _contribSub = ServiceLocator.instance.wishlists
        .watchContributions(wishlistId)
        .listen((value) => contributions.value = value);
  }

  Future<void> createWishlist({
    required String coupleDisplayName,
    required String slug,
  }) async {
    final user = authSignals.currentUser.value;
    if (user == null) throw Exception('Not signed in');

    busy.value = true;
    error.value = null;
    try {
      final available =
          await ServiceLocator.instance.wishlists.isSlugAvailable(slug);
      if (!available) {
        throw Exception('This link is already taken');
      }
      final wl = await ServiceLocator.instance.wishlists.createWishlist(
        ownerId: user.id,
        coupleDisplayName: coupleDisplayName,
        slug: slug,
      );
      wishlist.value = wl;
      await _bindStreams(wl.id);
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      busy.value = false;
    }
  }

  Future<bool> isSlugAvailable(String slug) {
    return ServiceLocator.instance.wishlists.isSlugAvailable(slug);
  }

  Future<void> addItem({
    required String title,
    required double targetAmount,
    String? description,
  }) async {
    final wl = wishlist.value;
    if (wl == null) throw Exception('No wishlist');
    busy.value = true;
    error.value = null;
    try {
      await ServiceLocator.instance.wishlists.addItem(
        wishlistId: wl.id,
        title: title,
        targetAmount: targetAmount,
        description: description,
      );
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      busy.value = false;
    }
  }

  Future<void> updateItem(WishlistItem item) async {
    final wl = wishlist.value;
    if (wl == null) throw Exception('No wishlist');
    busy.value = true;
    error.value = null;
    try {
      await ServiceLocator.instance.wishlists.updateItem(
        wishlistId: wl.id,
        item: item,
      );
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      busy.value = false;
    }
  }

  Future<void> deleteItem(String itemId) async {
    final wl = wishlist.value;
    if (wl == null) throw Exception('No wishlist');
    busy.value = true;
    error.value = null;
    try {
      await ServiceLocator.instance.wishlists.deleteItem(
        wishlistId: wl.id,
        itemId: itemId,
      );
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      busy.value = false;
    }
  }

  List<Contribution> contributionsForItem(String itemId) {
    return contributions.value.where((c) => c.itemId == itemId).toList();
  }

  Future<void> dispose() async {
    await _itemsSub?.cancel();
    await _contribSub?.cancel();
  }
}

CoupleSignals? _coupleSignals;

CoupleSignals get coupleSignals => _coupleSignals ??= CoupleSignals();

@visibleForTesting
void resetCoupleSignalsForTest() {
  unawaited(_coupleSignals?.dispose());
  _coupleSignals = null;
}
