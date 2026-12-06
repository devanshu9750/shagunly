import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../config/app_config.dart';
import '../../signals/auth_signals.dart';
import '../../signals/couple_signals.dart';
import '../../widgets/item_progress_tile.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/status_view.dart';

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
      appBar: AppBar(
        title: const Text('Your wishlist'),
        actions: [
          IconButton(
            tooltip: 'Share / QR',
            onPressed: () => context.go('/app/share'),
            icon: const Icon(Icons.qr_code),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await authSignals.signOut();
              if (context.mounted) context.go('/');
            },
            icon: const Icon(Icons.logout),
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
      body: SignalBuilder(builder: (context) {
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

        return ResponsiveCenter(
          maxWidth: 800,
          child: ListView(
            children: [
              Text(
                wl.coupleDisplayName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              SelectableText(publicUrl),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go('/app/share'),
                  icon: const Icon(Icons.share),
                  label: const Text('Share link & QR'),
                ),
              ),
              const Divider(height: 32),
              Text('Items', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No items yet. Tap “Add item” to get started.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              else
                ...items.map((item) {
                  final itemContribs =
                      coupleSignals.contributionsForItem(item.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        ItemProgressTile(
                          item: item,
                          onTap: () => context.go('/app/items/${item.id}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete item?'),
                                  content: Text('Remove "${item.title}"?'),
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
                        if (itemContribs.isNotEmpty) ...[
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Contributions',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 6),
                                ...itemContribs.take(5).map(
                                      (c) => Text(
                                        '${c.displayName} — ₹${c.amount.toStringAsFixed(0)}',
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              if (contributions.isNotEmpty) ...[
                const Divider(height: 32),
                Text(
                  'Recent contributions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ...contributions.take(10).map((c) {
                  final itemTitle = items
                      .where((i) => i.id == c.itemId)
                      .map((i) => i.title)
                      .firstOrNull;
                  return ListTile(
                    dense: true,
                    title: Text(c.displayName),
                    subtitle: Text(itemTitle ?? 'Item'),
                    trailing: Text('₹${c.amount.toStringAsFixed(0)}'),
                  );
                }),
              ],
              const SizedBox(height: 80),
            ],
          ),
        );
      }),
    );
  }
}
