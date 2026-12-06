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
import 'page_transitions.dart';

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
        pageBuilder: (context, state) => fadeRisePage(
          key: state.pageKey,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => fadeRisePage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/signup',
        pageBuilder: (context, state) => fadeRisePage(
          key: state.pageKey,
          child: const SignupScreen(),
        ),
      ),
      GoRoute(
        path: '/app',
        pageBuilder: (context, state) => fadeRisePage(
          key: state.pageKey,
          child: const DashboardScreen(),
        ),
        routes: [
          GoRoute(
            path: 'create',
            pageBuilder: (context, state) => fadeRisePage(
              key: state.pageKey,
              child: const CreateWishlistScreen(),
            ),
          ),
          GoRoute(
            path: 'share',
            pageBuilder: (context, state) => fadeRisePage(
              key: state.pageKey,
              child: const ShareScreen(),
            ),
          ),
          GoRoute(
            path: 'items/new',
            pageBuilder: (context, state) => fadeRisePage(
              key: state.pageKey,
              child: const ItemFormScreen(),
            ),
          ),
          GoRoute(
            path: 'items/:itemId',
            pageBuilder: (context, state) => fadeRisePage(
              key: state.pageKey,
              child: ItemFormScreen(
                itemId: state.pathParameters['itemId'],
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/w/:slug',
        pageBuilder: (context, state) => fadeRisePage(
          key: state.pageKey,
          child: GuestWishlistScreen(
            slug: state.pathParameters['slug']!,
          ),
        ),
        routes: [
          GoRoute(
            path: 'contribute/:itemId',
            pageBuilder: (context, state) => fadeRisePage(
              key: state.pageKey,
              child: ContributeScreen(
                slug: state.pathParameters['slug']!,
                itemId: state.pathParameters['itemId']!,
              ),
            ),
          ),
          GoRoute(
            path: 'success',
            pageBuilder: (context, state) => fadeRisePage(
              key: state.pageKey,
              duration: const Duration(milliseconds: 420),
              child: ContributionSuccessScreen(
                slug: state.pathParameters['slug']!,
              ),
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
