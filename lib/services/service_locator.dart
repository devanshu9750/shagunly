import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import 'auth_service.dart';
import 'firebase/firebase_auth_service.dart';
import 'firebase/firebase_wishlist_service.dart';
import 'local/local_auth_service.dart';
import 'local/local_store.dart';
import 'local/local_wishlist_service.dart';
import 'payment_mock.dart';
import 'wishlist_service.dart';

/// App-wide services. Defaults to local mock backend so Phase 1 runs without
/// Firebase credentials. Enable Firebase with:
/// `flutter run --dart-define=USE_FIREBASE=true` after `flutterfire configure`.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  late final AuthService auth;
  late final WishlistService wishlists;
  late final MockPaymentService payments;
  late final bool usingFirebase;

  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;

    const wantFirebase =
        bool.fromEnvironment('USE_FIREBASE', defaultValue: false);
    payments = MockPaymentService();

    if (wantFirebase && DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      auth = FirebaseAuthService();
      wishlists = FirebaseWishlistService();
      usingFirebase = true;
    } else {
      final store = LocalStore();
      await store.load();
      final localAuth = LocalAuthService(store);
      localAuth.bootstrap();
      auth = localAuth;
      wishlists = LocalWishlistService(store);
      usingFirebase = false;
    }

    _ready = true;
  }
}
