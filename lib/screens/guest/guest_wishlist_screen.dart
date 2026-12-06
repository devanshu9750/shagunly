import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/guest_signals.dart';
import '../../widgets/item_progress_tile.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/status_view.dart';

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
      appBar: AppBar(
        title: SignalBuilder(builder: (context) {
          final name = guestSignals.wishlist.value?.coupleDisplayName;
          return Text(name ?? 'Wishlist');
        }),
      ),
      body: SignalBuilder(builder: (context) {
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

        return ResponsiveCenter(
          maxWidth: 720,
          child: ListView(
            children: [
              Text(
                'Contribute to ${wl.coupleDisplayName}\'s wishlist',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Pick an item and put any amount you wish (up to what remains). Payments are mocked for now.',
              ),
              const SizedBox(height: 24),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'Nothing here yet. The couple hasn’t added items — check back soon.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              else
                ...items.map(
                  (item) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ItemProgressTile(
                      item: item,
                      onTap: item.isFullyFunded
                          ? null
                          : () {
                              guestSignals.selectItem(item);
                              context.go(
                                '/w/${widget.slug}/contribute/${item.id}',
                              );
                            },
                      trailing: item.isFullyFunded
                          ? const Chip(label: Text('Funded'))
                          : const Icon(Icons.chevron_right),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
