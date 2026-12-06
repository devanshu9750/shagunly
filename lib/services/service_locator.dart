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

/// App-wide services.
///
/// Uses Firebase automatically when `firebase_options.dart` is configured.
/// Force the local mock with: `--dart-define=USE_LOCAL=true`
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  // Non-final so tests can reset and re-init the locator.
  late AuthService auth;
  late WishlistService wishlists;
  late MockPaymentService payments;
  late bool usingFirebase;

  bool _ready = false;

  /// [forceLocal] overrides dart-define; useful in widget tests.
  Future<void> init({bool? forceLocal}) async {
    if (_ready) return;

    const defineLocal = bool.fromEnvironment('USE_LOCAL', defaultValue: false);
    final useLocal = forceLocal ?? defineLocal;

    final useFirebase = !useLocal && DefaultFirebaseOptions.isConfigured;

    if (useFirebase) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      auth = FirebaseAuthService();
      wishlists = FirebaseWishlistService();
      payments = MockPaymentService();
      usingFirebase = true;
    } else {
      final store = LocalStore();
      await store.load();
      final localAuth = LocalAuthService(store);
      localAuth.bootstrap();
      auth = localAuth;
      wishlists = LocalWishlistService(store);
      // Instant mock pay in tests / local runs keeps UI snappy.
      payments = MockPaymentService(delay: Duration.zero);
      usingFirebase = false;
    }

    _ready = true;
  }

  /// Test-only: allow re-init in the same process.
  void resetForTest() {
    _ready = false;
  }
}
