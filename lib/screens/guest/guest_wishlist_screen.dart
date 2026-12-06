import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/guest_signals.dart';
import '../../widgets/item_progress_tile.dart';
import '../../widgets/responsive_center.dart';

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
          return const Center(child: CircularProgressIndicator());
        }

        final err = guestSignals.error.value;
        final wl = guestSignals.wishlist.value;
        if (wl == null) {
          return Center(child: Text(err ?? 'Wishlist not found'));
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
                'Pick an item and put any amount you wish. Payments are mocked for now.',
              ),
              const SizedBox(height: 24),
              if (items.isEmpty)
                const Text('No items on this wishlist yet.')
              else
                ...items.map(
                  (item) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ItemProgressTile(
                      item: item,
                      onTap: () {
                        guestSignals.selectItem(item);
                        context.go('/w/${widget.slug}/contribute/${item.id}');
                      },
                      trailing: const Icon(Icons.chevron_right),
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
