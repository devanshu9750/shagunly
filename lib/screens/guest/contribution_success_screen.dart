import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/guest_signals.dart';
import '../../widgets/responsive_center.dart';

class ContributionSuccessScreen extends StatelessWidget {
  const ContributionSuccessScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thank you')),
      body: ResponsiveCenter(
        maxWidth: 480,
        child: SignalBuilder(builder: (context) {
          final c = guestSignals.lastContribution.value;
          return Column(
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.check_circle, size: 72, color: Colors.green),
              const SizedBox(height: 16),
              Text(
                'Contribution recorded',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              if (c != null) ...[
                Text(
                  '₹${c.amount.toStringAsFixed(0)} from ${c.displayName}',
                  textAlign: TextAlign.center,
                ),
                if (c.paymentRef != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Ref: ${c.paymentRef}',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go('/w/$slug'),
                child: const Text('Back to wishlist'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
