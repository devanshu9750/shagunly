import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../signals/auth_signals.dart';
import '../theme/app_theme.dart';
import '../widgets/atmosphere_background.dart';
import '../widgets/brand_mark.dart';
import '../widgets/illustrations.dart';
import '../widgets/motion.dart';
import '../widgets/responsive_center.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      body: AtmosphereBackground(
        variant: AtmosphereVariant.night,
        child: SafeArea(
          child: wide ? const _DesktopHero() : const _MobileHero(),
        ),
      ),
    );
  }
}

class _MobileHero extends StatelessWidget {
  const _MobileHero();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tall = constraints.maxHeight >= 640;
        final visualHeight = tall ? 200.0 : 140.0;
        return ResponsiveCenter(
          maxWidth: 520,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: SignalBuilder(builder: (context) {
            final user = authSignals.currentUser.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BrandMark(onDark: true),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: Text(
                    'Fund the wishlist, not the envelope.',
                    style:
                        Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppTheme.parchment,
                            ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 220),
                  child: Text(
                    'Couples share a QR. Guests pick an item and contribute any amount.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.yellowSoft,
                        ),
                  ),
                ),
                const Spacer(),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 280),
                  child: Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      HeroGiftScene(height: visualHeight),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                        child: Text(
                          'Scan. Choose. Contribute.',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppTheme.yellow),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 400),
                  child: _CtaBlock(userName: user?.displayName),
                ),
              ],
            );
          }),
        );
      },
    );
  }
}

class _DesktopHero extends StatelessWidget {
  const _DesktopHero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
      child: SignalBuilder(builder: (context) {
        final user = authSignals.currentUser.value;
        return Row(
          children: [
            Expanded(
              flex: 5,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const BrandMark(onDark: true),
                        const SizedBox(height: 28),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 120),
                          child: Text(
                            'Fund the wishlist, not the envelope.',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(color: AppTheme.parchment),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 220),
                          child: Text(
                            'Couples share a QR. Guests pick an item and contribute any amount.',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: AppTheme.yellowSoft,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 360),
                          child: _CtaBlock(
                            userName: user?.displayName,
                            alignStart: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              flex: 4,
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 240),
                child: Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    const HeroGiftScene(height: 420),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                      child: Text(
                        'Scan.\nChoose.\nContribute.',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.yellow,
                                  height: 1.15,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _CtaBlock extends StatelessWidget {
  const _CtaBlock({this.userName, this.alignStart = false});

  final String? userName;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final cross = alignStart
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch;

    if (userName != null) {
      return Column(
        crossAxisAlignment: cross,
        children: [
          Text(
            'Signed in as $userName',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.yellowSoft,
                ),
          ),
          const SizedBox(height: 14),
          PressableScale(
            child: FilledButton(
              onPressed: () => context.go('/app'),
              style: FilledButton.styleFrom(
                minimumSize: Size(alignStart ? 220 : double.infinity, 52),
              ),
              child: const Text('Go to dashboard'),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: cross,
      children: [
        PressableScale(
          child: FilledButton(
            onPressed: () => context.go('/signup'),
            style: FilledButton.styleFrom(
              minimumSize: Size(alignStart ? 260 : double.infinity, 52),
            ),
            child: const Text('Create your wishlist'),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.go('/login'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.yellow,
            side: const BorderSide(color: AppTheme.yellow, width: 1.5),
            minimumSize: Size(alignStart ? 160 : double.infinity, 52),
          ),
          child: const Text('Sign in'),
        ),
      ],
    );
  }
}
