import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:signals/signals_flutter.dart';

import '../../config/app_config.dart';
import '../../signals/couple_signals.dart';
import '../../theme/app_theme.dart';
import '../../widgets/atmosphere_background.dart';
import '../../widgets/illustrations.dart';
import '../../widgets/motion.dart';
import '../../widgets/page_intro.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/shagun_app_bar.dart';
import '../../widgets/status_view.dart';

class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ShagunAppBar(
        title: 'Share',
        leading: ShagunBackButton(onPressed: () => context.go('/app')),
      ),
      body: AtmosphereBackground(
        child: SignalBuilder(builder: (context) {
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

          return FadeSlideIn(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                PageIntro(
                  eyebrow: 'Invite guests',
                  title: 'Scan & give',
                  body:
                      'Print this QR or send the link. Phones always open the live site.',
                ),
                ResponsiveCenter(
                  maxWidth: 420,
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
                  child: Column(
                    children: [
                      const ScaleFadeIn(child: MiniGiftMark(size: 48)),
                      const SizedBox(height: 16),
                      ScaleFadeIn(
                        delay: const Duration(milliseconds: 80),
                        child: Material(
                          color: AppTheme.black,
                          borderRadius: AppTheme.radiusLg,
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              children: [
                                Material(
                                  color: AppTheme.yellow,
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: QrImageView(
                                      data: url,
                                      version: QrVersions.auto,
                                      size: 200,
                                      backgroundColor: AppTheme.yellow,
                                      eyeStyle: const QrEyeStyle(
                                        eyeShape: QrEyeShape.square,
                                        color: AppTheme.black,
                                      ),
                                      dataModuleStyle:
                                          const QrDataModuleStyle(
                                        dataModuleShape:
                                            QrDataModuleShape.square,
                                        color: AppTheme.black,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  wl.coupleDisplayName,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: AppTheme.yellow),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 160),
                        child: SelectableText(
                          url,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(height: 20),
                      PressableScale(
                        child: FilledButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: url));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Link copied')),
                              );
                            }
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                          ),
                          icon: const Icon(Icons.copy),
                          label: const Text('Copy link'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => context.go('/w/${wl.slug}'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                        ),
                        child: const Text('Preview guest page'),
                      ),
                    ],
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
