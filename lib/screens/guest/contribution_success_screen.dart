import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/guest_signals.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/status_view.dart';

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
          final itemTitle = guestSignals.lastContributionItemTitle.value;
          final couple = guestSignals.wishlist.value?.coupleDisplayName;

          if (c == null) {
            return StatusView.empty(
              title: 'No receipt here yet',
              message: 'Contribute to an item to see your thank-you note.',
              actionLabel: 'Back to wishlist',
              onAction: () => context.go('/w/$slug'),
            );
          }

          return ListView(
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.check_circle, size: 72, color: Colors.green),
              const SizedBox(height: 16),
              Text(
                'Thank you!',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                couple == null
                    ? 'Your contribution was recorded.'
                    : 'Your gift toward $couple\'s wishlist was recorded.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Receipt',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      _row(
                        context,
                        'Amount',
                        '₹${c.amount.toStringAsFixed(0)}',
                      ),
                      if (itemTitle != null) _row(context, 'Item', itemTitle),
                      _row(context, 'From', c.displayName),
                      if (c.paymentRef != null)
                        _row(context, 'Reference', c.paymentRef!),
                      _row(
                        context,
                        'When',
                        '${c.createdAt.toLocal()}'.split('.').first,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go('/w/$slug'),
                child: const Text('Back to wishlist'),
              ),
              const SizedBox(height: 24),
            ],
          );
        }),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
