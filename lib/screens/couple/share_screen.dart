import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:signals/signals_flutter.dart';

import '../../config/app_config.dart';
import '../../signals/couple_signals.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/status_view.dart';

class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Share'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/app'),
        ),
      ),
      body: SignalBuilder(builder: (context) {
        final wl = coupleSignals.wishlist.value;
        if (wl == null) {
          return StatusView.empty(
            title: 'No wishlist yet',
            message: 'Create a wishlist before sharing a link or QR.',
            actionLabel: 'Create wishlist',
            onAction: () => context.go('/app/create'),
          );
        }

        final url = AppConfig.guestWishlistUrl(wl.slug);

        return ResponsiveCenter(
          maxWidth: 480,
          child: ListView(
            children: [
              const SizedBox(height: 16),
              Text(
                'Guests scan this QR or open the link',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'This link always points to the live site so phones can open it.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: QrImageView(
                    data: url,
                    version: QrVersions.auto,
                    size: 220,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SelectableText(
                url,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: url));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link copied')),
                    );
                  }
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copy link'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/w/${wl.slug}'),
                child: const Text('Preview guest page'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }
}
