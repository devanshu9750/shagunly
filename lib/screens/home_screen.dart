import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../services/service_locator.dart';
import '../signals/auth_signals.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_center.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveCenter(
        maxWidth: 560,
        child: SignalBuilder(builder: (context) {
          final user = authSignals.currentUser.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              Text(
                'Shagunly',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.black,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'Wedding wishlists guests can fund — scan, choose, contribute.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 32),
              if (user == null) ...[
                ElevatedButton(
                  onPressed: () => context.go('/signup'),
                  child: const Text('Create your wishlist'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Sign in'),
                ),
              ] else ...[
                Text(
                  'Signed in as ${user.displayName}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go('/app'),
                  child: const Text('Go to dashboard'),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                ServiceLocator.instance.usingFirebase
                    ? 'Backend: Firebase'
                    : 'Backend: local mock (persists in this browser)',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        }),
      ),
    );
  }
}
