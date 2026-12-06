import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shagunly/services/local/local_auth_service.dart';
import 'package:shagunly/services/local/local_store.dart';

void main() {
  late LocalStore store;
  late LocalAuthService auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = LocalStore();
    await store.load();
    auth = LocalAuthService(store);
    auth.bootstrap();
  });

  test('sign up creates session and normalizes email', () async {
    final user = await auth.signUp(
      email: '  Priya@Example.com ',
      password: 'secret1',
      displayName: ' Priya ',
    );
    expect(user.email, 'priya@example.com');
    expect(user.displayName, 'Priya');
    expect(auth.currentUser?.id, user.id);
  });

  test('sign up rejects duplicate email', () async {
    await auth.signUp(
      email: 'a@b.com',
      password: 'secret1',
      displayName: 'A',
    );
    await expectLater(
      auth.signUp(email: 'a@b.com', password: 'secret1', displayName: 'B'),
      throwsA(isA<Exception>()),
    );
  });

  test('sign up rejects short password', () async {
    await expectLater(
      auth.signUp(email: 'a@b.com', password: '123', displayName: 'A'),
      throwsA(isA<Exception>()),
    );
  });

  test('sign in succeeds and sign out clears session', () async {
    await auth.signUp(
      email: 'a@b.com',
      password: 'secret1',
      displayName: 'A',
    );
    await auth.signOut();
    expect(auth.currentUser, isNull);

    final user = await auth.signIn(email: 'a@b.com', password: 'secret1');
    expect(user.email, 'a@b.com');
    expect(auth.currentUser?.email, 'a@b.com');
  });

  test('sign in fails for wrong password', () async {
    await auth.signUp(
      email: 'a@b.com',
      password: 'secret1',
      displayName: 'A',
    );
    await auth.signOut();
    await expectLater(
      auth.signIn(email: 'a@b.com', password: 'wrong!!'),
      throwsA(isA<Exception>()),
    );
  });

  test('bootstrap restores session from store', () async {
    final created = await auth.signUp(
      email: 'a@b.com',
      password: 'secret1',
      displayName: 'A',
    );

    final store2 = LocalStore();
    await store2.load();
    final auth2 = LocalAuthService(store2);
    auth2.bootstrap();
    expect(auth2.currentUser?.id, created.id);
  });
}
