import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/guest_signals.dart';
import '../../theme/app_theme.dart';
import '../../widgets/atmosphere_background.dart';
import '../../widgets/illustrations.dart';
import '../../widgets/motion.dart';
import '../../widgets/page_intro.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/shagun_app_bar.dart';
import '../../widgets/status_view.dart';

class ContributionSuccessScreen extends StatelessWidget {
  const ContributionSuccessScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ShagunAppBar(title: 'Thank you'),
      body: AtmosphereBackground(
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
            padding: EdgeInsets.zero,
            children: [
              PageIntro(
                eyebrow: 'Gift recorded',
                title: 'Thank you',
                body: couple == null
                    ? 'Your contribution was recorded.'
                    : 'Your gift toward $couple\'s wishlist was recorded.',
              ),
              ResponsiveCenter(
                maxWidth: 480,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ScaleFadeIn(
                      child: const Center(
                        child: CelebrationBurst(size: 200),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 180),
                      child: Material(
                        color: AppTheme.black,
                        borderRadius: AppTheme.radiusLg,
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'RECEIPT',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: AppTheme.yellowSoft,
                                      letterSpacing: 1.3,
                                      fontSize: 11,
                                    ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '₹${c.amount.toStringAsFixed(0)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(color: AppTheme.yellow),
                              ),
                              const SizedBox(height: 18),
                              if (itemTitle != null)
                                _row(context, 'Item', itemTitle),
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
                    ),
                    const SizedBox(height: 24),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 280),
                      child: PressableScale(
                        child: FilledButton(
                          onPressed: () => context.go('/w/$slug'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: const Text('Back to wishlist'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.yellowSoft,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.parchment,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
