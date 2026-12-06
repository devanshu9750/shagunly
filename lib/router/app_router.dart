import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/couple/create_wishlist_screen.dart';
import '../screens/couple/dashboard_screen.dart';
import '../screens/couple/item_form_screen.dart';
import '../screens/couple/share_screen.dart';
import '../screens/guest/contribute_screen.dart';
import '../screens/guest/contribution_success_screen.dart';
import '../screens/guest/guest_wishlist_screen.dart';
import '../screens/home_screen.dart';
import '../signals/auth_signals.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: authSignals.refreshListenable,
    redirect: (context, state) {
      final signedIn = authSignals.isSignedIn;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/signup';
      final isAppRoute = loc.startsWith('/app');

      if (!signedIn && isAppRoute) {
        return '/login';
      }
      if (signedIn && isAuthRoute) {
        return '/app';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/app',
        builder: (context, state) => const DashboardScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const CreateWishlistScreen(),
          ),
          GoRoute(
            path: 'share',
            builder: (context, state) => const ShareScreen(),
          ),
          GoRoute(
            path: 'items/new',
            builder: (context, state) => const ItemFormScreen(),
          ),
          GoRoute(
            path: 'items/:itemId',
            builder: (context, state) => ItemFormScreen(
              itemId: state.pathParameters['itemId'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/w/:slug',
        builder: (context, state) => GuestWishlistScreen(
          slug: state.pathParameters['slug']!,
        ),
        routes: [
          GoRoute(
            path: 'contribute/:itemId',
            builder: (context, state) => ContributeScreen(
              slug: state.pathParameters['slug']!,
              itemId: state.pathParameters['itemId']!,
            ),
          ),
          GoRoute(
            path: 'success',
            builder: (context, state) => ContributionSuccessScreen(
              slug: state.pathParameters['slug']!,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
}
