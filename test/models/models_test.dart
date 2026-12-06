import 'package:flutter_test/flutter_test.dart';
import 'package:shagunly/models/contribution.dart';
import 'package:shagunly/models/user_profile.dart';
import 'package:shagunly/models/wishlist.dart';
import 'package:shagunly/models/wishlist_item.dart';

void main() {
  group('WishlistItem', () {
    test('progress and remaining clamp correctly', () {
      const item = WishlistItem(
        id: '1',
        title: 'Honeymoon',
        targetAmount: 10000,
        fundedAmount: 2500,
        sortOrder: 0,
      );
      expect(item.progress, 0.25);
      expect(item.remaining, 7500);
      expect(item.isFullyFunded, isFalse);
    });

    test('is fully funded when funded meets target', () {
      const item = WishlistItem(
        id: '1',
        title: 'Camera',
        targetAmount: 5000,
        fundedAmount: 5000,
        sortOrder: 0,
      );
      expect(item.progress, 1.0);
      expect(item.remaining, 0);
      expect(item.isFullyFunded, isTrue);
    });

    test('overfunding still clamps progress to 1', () {
      const item = WishlistItem(
        id: '1',
        title: 'Camera',
        targetAmount: 1000,
        fundedAmount: 1500,
        sortOrder: 0,
      );
      expect(item.progress, 1.0);
      expect(item.isFullyFunded, isTrue);
    });

    test('zero target yields zero progress', () {
      const item = WishlistItem(
        id: '1',
        title: 'Odd',
        targetAmount: 0,
        fundedAmount: 10,
        sortOrder: 0,
      );
      expect(item.progress, 0);
    });

    test('round-trips through map', () {
      const item = WishlistItem(
        id: 'abc',
        title: 'Trip',
        description: 'Goa',
        targetAmount: 20000,
        fundedAmount: 1000,
        sortOrder: 2,
      );
      final restored = WishlistItem.fromMap(item.id, item.toMap());
      expect(restored.title, item.title);
      expect(restored.description, item.description);
      expect(restored.targetAmount, item.targetAmount);
      expect(restored.fundedAmount, item.fundedAmount);
      expect(restored.sortOrder, item.sortOrder);
    });
  });

  group('Contribution', () {
    test('displayName uses guest name when not anonymous', () {
      final c = Contribution(
        id: '1',
        itemId: 'i',
        amount: 500,
        isAnonymous: false,
        guestName: '  Riya  ',
        status: 'mock_success',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(c.displayName, 'Riya');
    });

    test('displayName is Anonymous when flagged or empty', () {
      final anon = Contribution(
        id: '1',
        itemId: 'i',
        amount: 500,
        isAnonymous: true,
        guestName: 'Riya',
        status: 'mock_success',
        createdAt: DateTime(2026, 1, 1),
      );
      final empty = Contribution(
        id: '2',
        itemId: 'i',
        amount: 500,
        isAnonymous: false,
        guestName: '   ',
        status: 'mock_success',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(anon.displayName, 'Anonymous');
      expect(empty.displayName, 'Anonymous');
    });

    test('round-trips through map', () {
      final c = Contribution(
        id: 'c1',
        itemId: 'i1',
        amount: 250,
        isAnonymous: false,
        guestName: 'Aman',
        status: 'mock_success',
        createdAt: DateTime.parse('2026-03-01T10:00:00.000'),
        paymentRef: 'mock_x',
      );
      final restored = Contribution.fromMap(c.id, c.toMap());
      expect(restored.itemId, 'i1');
      expect(restored.amount, 250);
      expect(restored.guestName, 'Aman');
      expect(restored.paymentRef, 'mock_x');
      expect(restored.createdAt, c.createdAt);
    });
  });

  group('UserProfile & Wishlist', () {
    test('UserProfile round-trips', () {
      const user = UserProfile(
        id: 'u1',
        email: 'a@b.com',
        displayName: 'Priya',
      );
      final restored = UserProfile.fromMap(user.id, user.toMap());
      expect(restored.email, 'a@b.com');
      expect(restored.displayName, 'Priya');
    });

    test('Wishlist round-trips', () {
      final wl = Wishlist(
        id: 'w1',
        ownerId: 'u1',
        coupleDisplayName: 'Priya & Arjun',
        slug: 'priya-arjun',
        createdAt: DateTime.parse('2026-02-01T12:00:00.000'),
      );
      final restored = Wishlist.fromMap(wl.id, wl.toMap());
      expect(restored.slug, 'priya-arjun');
      expect(restored.coupleDisplayName, 'Priya & Arjun');
      expect(restored.createdAt, wl.createdAt);
    });
  });
}
