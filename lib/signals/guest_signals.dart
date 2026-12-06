import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:signals/signals_flutter.dart';

import '../models/contribution.dart';
import '../models/wishlist.dart';
import '../models/wishlist_item.dart';
import '../services/service_locator.dart';

class GuestSignals {
  final wishlist = signal<Wishlist?>(null);
  final items = signal<List<WishlistItem>>([]);
  final loading = signal(false);
  final error = signal<String?>(null);
  final busy = signal(false);
  final lastContribution = signal<Contribution?>(null);
  final lastContributionItemTitle = signal<String?>(null);

  final amountText = signal('');
  final guestName = signal('');
  final isAnonymous = signal(false);
  final selectedItem = signal<WishlistItem?>(null);

  StreamSubscription<Wishlist?>? _wishlistSub;
  StreamSubscription<List<WishlistItem>>? _itemsSub;

  Future<void> openSlug(String slug) async {
    loading.value = true;
    error.value = null;
    lastContribution.value = null;
    lastContributionItemTitle.value = null;
    await _wishlistSub?.cancel();
    await _itemsSub?.cancel();

    _wishlistSub = ServiceLocator.instance.wishlists
        .watchWishlistBySlug(slug)
        .listen((wl) async {
      wishlist.value = wl;
      await _itemsSub?.cancel();
      if (wl == null) {
        items.value = [];
        loading.value = false;
        error.value = 'Wishlist not found';
        return;
      }
      error.value = null;
      _itemsSub = ServiceLocator.instance.wishlists
          .watchItems(wl.id)
          .listen((value) {
        items.value = value;
        loading.value = false;
        final selected = selectedItem.value;
        if (selected != null) {
          final refreshed =
              value.where((e) => e.id == selected.id).firstOrNull;
          if (refreshed != null) {
            selectedItem.value = refreshed;
          }
        }
      });
    });
  }

  void selectItem(WishlistItem item) {
    selectedItem.value = item;
    amountText.value = '';
    guestName.value = '';
    isAnonymous.value = false;
    error.value = null;
  }

  Future<Contribution> submitContribution() async {
    final wl = wishlist.value;
    final item = selectedItem.value;
    if (wl == null || item == null) {
      throw Exception('Nothing selected');
    }

    final amount = double.tryParse(amountText.value.trim());
    if (amount == null || amount <= 0) {
      throw Exception('Enter an amount greater than 0');
    }

    final remaining = item.remaining;
    if (remaining <= 0) {
      throw Exception('This item is already fully funded');
    }
    if (amount > remaining) {
      throw Exception(
        'Amount exceeds remaining ₹${remaining.toStringAsFixed(0)}',
      );
    }

    busy.value = true;
    error.value = null;
    try {
      final paymentRef = await ServiceLocator.instance.payments.pay(
        amount: amount,
        itemTitle: item.title,
      );
      final contribution = await ServiceLocator.instance.wishlists.contribute(
        wishlistId: wl.id,
        itemId: item.id,
        amount: amount,
        isAnonymous: isAnonymous.value,
        guestName: isAnonymous.value ? null : guestName.value,
        paymentRef: paymentRef,
      );
      lastContribution.value = contribution;
      lastContributionItemTitle.value = item.title;
      return contribution;
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      busy.value = false;
    }
  }

  Future<void> dispose() async {
    await _wishlistSub?.cancel();
    await _itemsSub?.cancel();
  }
}

GuestSignals? _guestSignals;

GuestSignals get guestSignals => _guestSignals ??= GuestSignals();

@visibleForTesting
void resetGuestSignalsForTest() {
  unawaited(_guestSignals?.dispose());
  _guestSignals = null;
}
