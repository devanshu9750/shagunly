import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/couple_signals.dart';
import '../../widgets/responsive_center.dart';

class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  String _publicUrl(String slug) {
    final base = Uri.base;
    final origin = base.hasScheme
        ? '${base.scheme}://${base.host}${base.hasPort ? ':${base.port}' : ''}'
        : '';
    // Flutter web hash/path URL strategy — path URL assumed with go_router.
    if (origin.isEmpty || origin == 'null://null') {
      return '/w/$slug';
    }
    return '$origin/w/$slug';
  }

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
          return const Center(child: Text('Create a wishlist first.'));
        }

        final url = _publicUrl(wl.slug);

        return ResponsiveCenter(
          maxWidth: 480,
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                'Guests scan this QR or open the link',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: QrImageView(
                  data: url,
                  version: QrVersions.auto,
                  size: 220,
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
                child: const Text('Open guest page'),
              ),
            ],
          ),
        );
      }),
    );
  }
}
