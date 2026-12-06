import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shagunly/services/local/local_store.dart';
import 'package:shagunly/services/local/local_wishlist_service.dart';

void main() {
  late LocalStore store;
  late LocalWishlistService wishlists;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = LocalStore();
    await store.load();
    wishlists = LocalWishlistService(store);
  });

  test('createWishlist normalizes slug and rejects duplicates', () async {
    final wl = await wishlists.createWishlist(
      ownerId: 'owner1',
      coupleDisplayName: 'Priya & Arjun',
      slug: ' Priya & Arjun ',
    );
    expect(wl.slug, 'priya-arjun');

    await expectLater(
      wishlists.createWishlist(
        ownerId: 'owner2',
        coupleDisplayName: 'Other',
        slug: 'priya-arjun',
      ),
      throwsA(predicate((e) => e.toString().contains('already taken'))),
    );

    await expectLater(
      wishlists.createWishlist(
        ownerId: 'owner1',
        coupleDisplayName: 'Again',
        slug: 'something-else',
      ),
      throwsA(predicate((e) => e.toString().contains('already have'))),
    );
  });

  test('item CRUD updates lists', () async {
    final wl = await wishlists.createWishlist(
      ownerId: 'owner1',
      coupleDisplayName: 'Couple',
      slug: 'couple',
    );

    final item = await wishlists.addItem(
      wishlistId: wl.id,
      title: 'Honeymoon',
      targetAmount: 50000,
      description: 'Bali',
    );
    expect(item.fundedAmount, 0);

    var items = await wishlists.getItems(wl.id);
    expect(items, hasLength(1));

    final updated = await wishlists.updateItem(
      wishlistId: wl.id,
      item: item.copyWith(title: 'Honeymoon trip', targetAmount: 60000),
    );
    expect(updated.title, 'Honeymoon trip');
    expect(updated.targetAmount, 60000);

    await wishlists.deleteItem(wishlistId: wl.id, itemId: item.id);
    items = await wishlists.getItems(wl.id);
    expect(items, isEmpty);
  });

  test('addItem validates title and budget', () async {
    final wl = await wishlists.createWishlist(
      ownerId: 'owner1',
      coupleDisplayName: 'Couple',
      slug: 'couple',
    );

    await expectLater(
      wishlists.addItem(wishlistId: wl.id, title: '  ', targetAmount: 100),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      wishlists.addItem(wishlistId: wl.id, title: 'X', targetAmount: 0),
      throwsA(isA<Exception>()),
    );
  });

  test('contribute funds item named or anonymously', () async {
    final wl = await wishlists.createWishlist(
      ownerId: 'owner1',
      coupleDisplayName: 'Couple',
      slug: 'couple',
    );
    final item = await wishlists.addItem(
      wishlistId: wl.id,
      title: 'Mixer',
      targetAmount: 10000,
    );

    final named = await wishlists.contribute(
      wishlistId: wl.id,
      itemId: item.id,
      amount: 1000,
      isAnonymous: false,
      guestName: 'Riya',
      paymentRef: 'mock_1',
    );
    expect(named.displayName, 'Riya');
    expect(named.isAnonymous, isFalse);

    final anon = await wishlists.contribute(
      wishlistId: wl.id,
      itemId: item.id,
      amount: 500,
      isAnonymous: true,
      guestName: 'ShouldIgnore',
      paymentRef: 'mock_2',
    );
    expect(anon.displayName, 'Anonymous');
    expect(anon.isAnonymous, isTrue);

    final emptyName = await wishlists.contribute(
      wishlistId: wl.id,
      itemId: item.id,
      amount: 250,
      isAnonymous: false,
      guestName: '',
      paymentRef: 'mock_3',
    );
    expect(emptyName.isAnonymous, isTrue);

    final items = await wishlists.getItems(wl.id);
    expect(items.first.fundedAmount, 1750);
  });

  test('contribute rejects non-positive amount', () async {
    final wl = await wishlists.createWishlist(
      ownerId: 'owner1',
      coupleDisplayName: 'Couple',
      slug: 'couple',
    );
    final item = await wishlists.addItem(
      wishlistId: wl.id,
      title: 'Mixer',
      targetAmount: 10000,
    );

    await expectLater(
      wishlists.contribute(
        wishlistId: wl.id,
        itemId: item.id,
        amount: 0,
        isAnonymous: true,
        paymentRef: 'x',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('contribute rejects amount above remaining budget', () async {
    final wl = await wishlists.createWishlist(
      ownerId: 'owner1',
      coupleDisplayName: 'Couple',
      slug: 'couple',
    );
    final item = await wishlists.addItem(
      wishlistId: wl.id,
      title: 'Mixer',
      targetAmount: 1000,
    );
    await wishlists.contribute(
      wishlistId: wl.id,
      itemId: item.id,
      amount: 800,
      isAnonymous: true,
      paymentRef: 'a',
    );

    await expectLater(
      wishlists.contribute(
        wishlistId: wl.id,
        itemId: item.id,
        amount: 300,
        isAnonymous: true,
        paymentRef: 'b',
      ),
      throwsA(predicate((e) => e.toString().contains('remaining'))),
    );
  });

  test('lookup by slug and owner', () async {
    final wl = await wishlists.createWishlist(
      ownerId: 'owner1',
      coupleDisplayName: 'Couple',
      slug: 'our-wedding',
    );
    expect((await wishlists.getWishlistBySlug('our-wedding'))?.id, wl.id);
    expect((await wishlists.getWishlistForOwner('owner1'))?.id, wl.id);
    expect(await wishlists.isSlugAvailable('our-wedding'), isFalse);
    expect(await wishlists.isSlugAvailable('free-slug'), isTrue);
  });
}
