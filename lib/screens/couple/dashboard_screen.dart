import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../config/app_config.dart';
import '../../signals/auth_signals.dart';
import '../../signals/couple_signals.dart';
import '../../theme/app_theme.dart';
import '../../widgets/atmosphere_background.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/page_intro.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/section_header.dart';
import '../../widgets/shagun_app_bar.dart';
import '../../widgets/status_view.dart';
import '../../widgets/illustrations.dart';
import '../../widgets/motion.dart';
import '../../widgets/wishlist_item_row.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    coupleSignals.loadForCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ShagunAppBar(
        title: 'Your wishlist',
        actions: [
          IconButton(
            tooltip: 'Share / QR',
            onPressed: () => context.go('/app/share'),
            icon: const Icon(Icons.qr_code_2, color: AppTheme.yellow),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await authSignals.signOut();
              if (context.mounted) context.go('/');
            },
            icon: const Icon(Icons.logout, color: AppTheme.yellow),
          ),
        ],
      ),
      floatingActionButton: SignalBuilder(builder: (context) {
        final wl = coupleSignals.wishlist.value;
        if (wl == null) return const SizedBox.shrink();
        return FloatingActionButton.extended(
          onPressed: () => context.go('/app/items/new'),
          icon: const Icon(Icons.add),
          label: const Text('Add item'),
        );
      }),
      body: AtmosphereBackground(
        child: SignalBuilder(builder: (context) {
          if (coupleSignals.loading.value) {
            return const StatusView.loading(message: 'Loading your wishlist…');
          }

          final loadError = coupleSignals.error.value;
          final wl = coupleSignals.wishlist.value;
          if (wl == null) {
            if (loadError != null) {
              return StatusView.error(
                title: 'Couldn’t load wishlist',
                message: loadError,
                actionLabel: 'Retry',
                onAction: () => coupleSignals.loadForCurrentUser(),
              );
            }
            return StatusView.empty(
              title: 'No wishlist yet',
              message: 'Create one to start collecting contributions.',
              actionLabel: 'Create wishlist',
              onAction: () => context.go('/app/create'),
            );
          }

          final items = coupleSignals.items.value;
          final contributions = coupleSignals.contributions.value;
          final publicUrl = AppConfig.guestWishlistUrl(wl.slug);
          final funded = items.fold<double>(0, (s, i) => s + i.fundedAmount);
          final target = items.fold<double>(0, (s, i) => s + i.targetAmount);

          return FadeSlideIn(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: PageIntro(
                    eyebrow: 'Couple dashboard',
                    title: wl.coupleDisplayName,
                    body: 'Share the link. Watch gifts land item by item.',
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${funded.toStringAsFixed(0)}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(color: AppTheme.yellow),
                        ),
                        Text(
                          target > 0
                              ? 'of ₹${target.toStringAsFixed(0)}'
                              : 'raised',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.yellowSoft,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ResponsiveCenter(
                    maxWidth: 800,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.line),
                            color: AppTheme.fieldFill.withValues(alpha: 0.85),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: SelectableText(
                                  publicUrl,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => context.go('/app/share'),
                                child: const Text('QR'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        const SectionHeader(
                          title: 'Wishlist items',
                          subtitle: 'Edit an item or watch its funding climb.',
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: ResponsiveCenter(
                      maxWidth: 800,
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          const EmptyStateIllustration(size: 120),
                          const SizedBox(height: 16),
                          Text(
                            'No items yet. Tap “Add item” to get started.',
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final itemContribs =
                            coupleSignals.contributionsForItem(item.id);
                        return StaggeredItem(
                          index: index,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              WishlistItemRow(
                                item: item,
                                index: index,
                                onTap: () =>
                                    context.go('/app/items/${item.id}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Delete item?'),
                                        content:
                                            Text('Remove "${item.title}"?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (ok == true) {
                                      await coupleSignals.deleteItem(item.id);
                                    }
                                  },
                                ),
                              ),
                              if (itemContribs.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 44,
                                    bottom: 12,
                                  ),
                                  child: Wrap(
                                    spacing: 10,
                                    runSpacing: 6,
                                    children: itemContribs
                                        .take(4)
                                        .map(
                                          (c) => Text(
                                            '${c.displayName} · ₹${c.amount.toStringAsFixed(0)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                if (contributions.isNotEmpty)
                  SliverToBoxAdapter(
                    child: ResponsiveCenter(
                      maxWidth: 800,
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SectionHeader(title: 'Recent gifts'),
                          const SizedBox(height: 12),
                          ...contributions.take(8).map((c) {
                            final itemTitle = items
                                .where((i) => i.id == c.itemId)
                                .map((i) => i.title)
                                .firstOrNull;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c.displayName,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                        Text(
                                          itemTitle ?? 'Item',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '₹${c.amount.toStringAsFixed(0)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(color: AppTheme.yellowDark),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
