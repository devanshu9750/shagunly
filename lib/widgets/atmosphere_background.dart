import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Full-bleed atmosphere — teal night or cool mist day with soft brass wash.
class AtmosphereBackground extends StatelessWidget {
  const AtmosphereBackground({
    super.key,
    required this.child,
    this.variant = AtmosphereVariant.parchment,
  });

  final Widget child;
  final AtmosphereVariant variant;

  @override
  Widget build(BuildContext context) {
    final isNight = variant == AtmosphereVariant.night;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isNight
                  ? const [
                      AppTheme.black,
                      Color(0xFF0A2C27),
                      Color(0xFF123F38),
                    ]
                  : const [
                      Color(0xFFF5FAF8),
                      AppTheme.parchment,
                      Color(0xFFDCE9E4),
                    ],
            ),
          ),
        ),
        Positioned(
          top: -120,
          right: -80,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.yellow.withValues(alpha: isNight ? 0.26 : 0.22),
                    AppTheme.yellow.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -140,
          left: -100,
          child: IgnorePointer(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (isNight ? const Color(0xFF2A8F78) : AppTheme.black)
                        .withValues(alpha: isNight ? 0.22 : 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

enum AtmosphereVariant { parchment, night }
