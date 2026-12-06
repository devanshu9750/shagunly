import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/guest_signals.dart';
import '../../theme/app_theme.dart';
import '../../widgets/atmosphere_background.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/page_intro.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/shagun_app_bar.dart';
import '../../widgets/status_view.dart';
import '../../widgets/illustrations.dart';
import '../../widgets/motion.dart';
import '../../widgets/wishlist_item_row.dart';

class GuestWishlistScreen extends StatefulWidget {
  const GuestWishlistScreen({super.key, required this.slug});

  final String slug;

  @override
  State<GuestWishlistScreen> createState() => _GuestWishlistScreenState();
}

class _GuestWishlistScreenState extends State<GuestWishlistScreen> {
  @override
  void initState() {
    super.initState();
    guestSignals.openSlug(widget.slug);
  }

  @override
  void didUpdateWidget(covariant GuestWishlistScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slug != widget.slug) {
      guestSignals.openSlug(widget.slug);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ShagunAppBar(title: 'Shagunly'),
      body: AtmosphereBackground(
        child: SignalBuilder(builder: (context) {
          if (guestSignals.loading.value &&
              guestSignals.wishlist.value == null) {
            return const StatusView.loading(message: 'Opening wishlist…');
          }

          final err = guestSignals.error.value;
          final wl = guestSignals.wishlist.value;
          if (wl == null) {
            return StatusView.error(
              title: 'Wishlist not found',
              message: err ??
                  'Check the link or ask the couple for an updated QR code.',
            );
          }

          final items = guestSignals.items.value;

          return FadeSlideIn(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: PageIntro(
                    eyebrow: 'A gift for',
                    title: wl.coupleDisplayName,
                    body:
                        'Choose something meaningful and put any amount toward it.',
                  ),
                ),
                SliverToBoxAdapter(
                  child: ResponsiveCenter(
                    maxWidth: 720,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Text(
                      'Payments are mocked for now — no real money moves yet.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: ResponsiveCenter(
                      maxWidth: 720,
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          const EmptyStateIllustration(size: 130),
                          const SizedBox(height: 16),
                          Text(
                            'Nothing here yet. The couple hasn’t added items — check back soon.',
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: AppTheme.black.withValues(alpha: 0.12),
                      ),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return StaggeredItem(
                          index: index,
                          child: WishlistItemRow(
                            item: item,
                            index: index,
                            showContributeHint: true,
                            onTap: item.isFullyFunded
                                ? null
                                : () {
                                    guestSignals.selectItem(item);
                                    context.go(
                                      '/w/${widget.slug}/contribute/${item.id}',
                                    );
                                  },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
