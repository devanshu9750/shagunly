import 'package:flutter_test/flutter_test.dart';
import 'package:shagunly/services/service_locator.dart';
import 'package:shagunly/signals/auth_signals.dart';
import 'package:shagunly/signals/couple_signals.dart';
import 'package:shagunly/signals/guest_signals.dart';

import '../helpers/test_harness.dart';

void main() {
  setUp(() async {
    await setUpLocalBackend();
  });

  group('AuthSignals', () {
    test('sign up and sign out update currentUser', () async {
      await authSignals.signUp(
        email: 'couple@example.com',
        password: 'secret1',
        displayName: 'Priya',
      );
      // Allow auth stream to emit.
      await Future<void>.delayed(Duration.zero);
      expect(authSignals.isSignedIn, isTrue);
      expect(authSignals.currentUser.value?.email, 'couple@example.com');

      await authSignals.signOut();
      await Future<void>.delayed(Duration.zero);
      expect(authSignals.isSignedIn, isFalse);
    });

    test('sign in with bad password sets error', () async {
      await authSignals.signUp(
        email: 'couple@example.com',
        password: 'secret1',
        displayName: 'Priya',
      );
      await authSignals.signOut();
      await Future<void>.delayed(Duration.zero);

      await expectLater(
        authSignals.signIn(
          email: 'couple@example.com',
          password: 'nope!!!',
        ),
        throwsA(isA<Exception>()),
      );
      expect(authSignals.error.value, isNotNull);
    });
  });

  group('CoupleSignals + GuestSignals', () {
    test('create wishlist, add item, guest contributes', () async {
      await authSignals.signUp(
        email: 'couple@example.com',
        password: 'secret1',
        displayName: 'Priya',
      );
      await Future<void>.delayed(Duration.zero);

      await coupleSignals.createWishlist(
        coupleDisplayName: 'Priya & Arjun',
        slug: 'priya-arjun',
      );
      expect(coupleSignals.wishlist.value?.slug, 'priya-arjun');

      await coupleSignals.addItem(
        title: 'Honeymoon',
        targetAmount: 10000,
        description: 'Bali',
      );
      await Future<void>.delayed(Duration.zero);
      expect(coupleSignals.items.value, hasLength(1));

      await guestSignals.openSlug('priya-arjun');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(guestSignals.wishlist.value?.slug, 'priya-arjun');
      expect(guestSignals.items.value, hasLength(1));

      final item = guestSignals.items.value.first;
      guestSignals.selectItem(item);
      guestSignals.amountText.value = '1500';
      guestSignals.guestName.value = 'Riya';
      guestSignals.isAnonymous.value = false;

      final contribution = await guestSignals.submitContribution();
      expect(contribution.amount, 1500);
      expect(contribution.displayName, 'Riya');
      expect(guestSignals.lastContribution.value?.id, contribution.id);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(guestSignals.items.value.first.fundedAmount, 1500);
    });

    test('anonymous contribution and invalid amount', () async {
      await authSignals.signUp(
        email: 'couple2@example.com',
        password: 'secret1',
        displayName: 'A',
      );
      await Future<void>.delayed(Duration.zero);
      await coupleSignals.createWishlist(
        coupleDisplayName: 'A & B',
        slug: 'a-b',
      );
      await coupleSignals.addItem(title: 'Item', targetAmount: 5000);
      await Future<void>.delayed(Duration.zero);

      await guestSignals.openSlug('a-b');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      guestSignals.selectItem(guestSignals.items.value.first);

      guestSignals.amountText.value = '0';
      await expectLater(
        guestSignals.submitContribution(),
        throwsA(isA<Exception>()),
      );

      guestSignals.amountText.value = '200';
      guestSignals.isAnonymous.value = true;
      final c = await guestSignals.submitContribution();
      expect(c.displayName, 'Anonymous');
      expect(guestSignals.lastContributionItemTitle.value, 'Item');
    });

    test('rejects contribution above remaining', () async {
      await authSignals.signUp(
        email: 'couple4@example.com',
        password: 'secret1',
        displayName: 'E',
      );
      await Future<void>.delayed(Duration.zero);
      await coupleSignals.createWishlist(
        coupleDisplayName: 'E & F',
        slug: 'e-f',
      );
      await coupleSignals.addItem(title: 'Lamp', targetAmount: 500);
      await Future<void>.delayed(Duration.zero);

      await guestSignals.openSlug('e-f');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      guestSignals.selectItem(guestSignals.items.value.first);
      guestSignals.amountText.value = '600';
      guestSignals.isAnonymous.value = true;

      await expectLater(
        guestSignals.submitContribution(),
        throwsA(predicate((e) => e.toString().contains('remaining'))),
      );
    });

    test('openSlug sets error for missing wishlist', () async {
      await guestSignals.openSlug('does-not-exist');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(guestSignals.wishlist.value, isNull);
      expect(guestSignals.error.value, 'Wishlist not found');
    });

    test('deleteItem removes from couple items signal', () async {
      await authSignals.signUp(
        email: 'couple3@example.com',
        password: 'secret1',
        displayName: 'C',
      );
      await Future<void>.delayed(Duration.zero);
      await coupleSignals.createWishlist(
        coupleDisplayName: 'C & D',
        slug: 'c-d',
      );
      await coupleSignals.addItem(title: 'Gone', targetAmount: 1000);
      await Future<void>.delayed(Duration.zero);
      final id = coupleSignals.items.value.first.id;
      await coupleSignals.deleteItem(id);
      await Future<void>.delayed(Duration.zero);
      expect(coupleSignals.items.value, isEmpty);
    });
  });

  test('ServiceLocator reports local backend', () {
    expect(ServiceLocator.instance.usingFirebase, isFalse);
  });
}
