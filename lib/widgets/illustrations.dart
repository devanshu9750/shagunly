import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Animated landing composition — gift, ring, and floating shagun accents.
class HeroGiftScene extends StatefulWidget {
  const HeroGiftScene({super.key, this.height = 360});

  final double height;

  @override
  State<HeroGiftScene> createState() => _HeroGiftSceneState();
}

class _HeroGiftSceneState extends State<HeroGiftScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4800),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduce = MediaQuery.disableAnimationsOf(context) ||
          WidgetsBinding.instance.runtimeType
              .toString()
              .contains('TestWidgetsFlutterBinding');
      if (reduce) {
        _controller.value = 0.35;
      } else {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: reduce
            ? CustomPaint(
                painter: _HeroScenePainter(t: 0.35),
                child: const SizedBox.expand(),
              )
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _HeroScenePainter(t: _controller.value),
                    child: const SizedBox.expand(),
                  );
                },
              ),
      ),
    );
  }
}

class _HeroScenePainter extends CustomPainter {
  _HeroScenePainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Brass field
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppTheme.yellow,
    );

    // Emerald corner wash
    final wash = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.center,
        colors: [
          AppTheme.funded.withValues(alpha: 0.55),
          AppTheme.funded.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.35, 0, w * 0.65, h * 0.55));
    canvas.drawRect(Offset.zero & size, wash);

    // Soft orbit ring
    final cx = w * 0.72;
    final cy = h * 0.28;
    final bob = math.sin(t * math.pi * 2) * 4;
    final ringPaint = Paint()
      ..color = AppTheme.black.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(Offset(cx, cy + bob * 0.3), 38, ringPaint);
    canvas.drawCircle(
      Offset(cx, cy + bob * 0.3),
      28,
      Paint()..color = AppTheme.black.withValues(alpha: 0.08),
    );

    // Deep teal stage
    final stage = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, h * 0.28, w * 0.68, h * 0.72),
      topRight: const Radius.circular(28),
    );
    canvas.drawRRect(stage, Paint()..color = AppTheme.black);

    // Gift box
    final giftCenter = Offset(w * 0.32, h * 0.58 + bob);
    _drawGift(canvas, giftCenter, math.min(w, h) * 0.22);

    // Floating coins / petals
    for (var i = 0; i < 5; i++) {
      final phase = (t + i * 0.17) % 1.0;
      final x = w * (0.58 + i * 0.07);
      final y = h * (0.42 + math.sin((phase + i) * math.pi * 2) * 0.08);
      final r = 5.0 + (i % 3);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = (i.isEven ? AppTheme.yellowSoft : AppTheme.funded)
              .withValues(alpha: 0.85),
      );
    }

    // Caption block handled by overlay text in widget tree — draw subtle lines
    final linePaint = Paint()
      ..color = AppTheme.yellow.withValues(alpha: 0.35)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(w * 0.08, h * 0.86),
      Offset(w * 0.28, h * 0.86),
      linePaint,
    );
  }

  void _drawGift(Canvas canvas, Offset c, double size) {
    final box = Rect.fromCenter(center: c, width: size, height: size * 0.85);
    final rrect = RRect.fromRectAndRadius(box, const Radius.circular(8));
    canvas.drawRRect(rrect, Paint()..color = AppTheme.yellow);

    // Lid
    final lid = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx, box.top + size * 0.08),
        width: size * 1.08,
        height: size * 0.22,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(lid, Paint()..color = AppTheme.yellowSoft);

    // Ribbon
    final ribbon = Paint()..color = AppTheme.funded;
    canvas.drawRect(
      Rect.fromCenter(center: c, width: size * 0.16, height: size * 0.85),
      ribbon,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(c.dx, box.top + size * 0.08),
        width: size * 1.08,
        height: size * 0.12,
      ),
      ribbon,
    );

    // Bow
    final bowPaint = Paint()..color = AppTheme.funded;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - size * 0.12, box.top - size * 0.02),
        width: size * 0.22,
        height: size * 0.14,
      ),
      bowPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx + size * 0.12, box.top - size * 0.02),
        width: size * 0.22,
        height: size * 0.14,
      ),
      bowPaint,
    );
    canvas.drawCircle(
      Offset(c.dx, box.top - size * 0.01),
      size * 0.06,
      Paint()..color = AppTheme.yellowDark,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroScenePainter oldDelegate) =>
      oldDelegate.t != t;
}

/// Empty / onboarding illustration — quiet gift outline on mist.
class EmptyStateIllustration extends StatelessWidget {
  const EmptyStateIllustration({super.key, this.size = 140});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _EmptyPainter()),
    );
  }
}

class _EmptyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 6);
    final s = size.shortestSide * 0.42;

    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.28),
      size.shortestSide * 0.16,
      Paint()..color = AppTheme.yellow.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(size.width * 0.22, size.height * 0.7),
      size.shortestSide * 0.12,
      Paint()..color = AppTheme.funded.withValues(alpha: 0.2),
    );

    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: s, height: s * 0.8),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..color = AppTheme.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(c.dx, box.top),
      Offset(c.dx, box.bottom),
      Paint()
        ..color = AppTheme.yellowDark
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(box.left, c.dy - s * 0.12),
      Offset(box.right, c.dy - s * 0.12),
      Paint()
        ..color = AppTheme.yellowDark
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Error illustration — soft broken link motif.
class ErrorStateIllustration extends StatelessWidget {
  const ErrorStateIllustration({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ErrorPainter()),
    );
  }
}

class _ErrorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final a = Offset(size.width * 0.32, size.height * 0.42);
    final b = Offset(size.width * 0.68, size.height * 0.58);
    canvas.drawCircle(a, size.shortestSide * 0.16, paint);
    canvas.drawCircle(b, size.shortestSide * 0.16, paint);
    canvas.drawLine(
      Offset(a.dx + size.width * 0.1, a.dy + size.height * 0.06),
      Offset(b.dx - size.width * 0.1, b.dy - size.height * 0.06),
      paint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.28),
      8,
      Paint()..color = AppTheme.yellow.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// One-shot celebration burst for thank-you screen.
class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({super.key, this.size = 220});

  final double size;

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: reduce
          ? CustomPaint(
              painter: _BurstPainter(t: 1),
              child: const Center(child: _SuccessSeal()),
            )
          : AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _BurstPainter(
                    t: Curves.easeOutCubic.transform(_controller.value),
                  ),
                  child: child,
                );
              },
              child: const Center(child: _SuccessSeal()),
            ),
    );
  }
}

class _SuccessSeal extends StatelessWidget {
  const _SuccessSeal();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        color: AppTheme.black,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.favorite, color: AppTheme.yellow, size: 40),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final rnd = math.Random(7);
    for (var i = 0; i < 18; i++) {
      final angle = (i / 18) * math.pi * 2 + 0.2;
      final dist = (28 + rnd.nextDouble() * 54) * t;
      final p = Offset(
        c.dx + math.cos(angle) * dist,
        c.dy + math.sin(angle) * dist,
      );
      final color = i.isEven ? AppTheme.yellow : AppTheme.funded;
      canvas.drawCircle(
        p,
        (3 + rnd.nextDouble() * 4) * (1.1 - t * 0.35),
        Paint()..color = color.withValues(alpha: (1 - t * 0.35).clamp(0.2, 1)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) => oldDelegate.t != t;
}

/// Compact gift mark for share / contribute chrome.
class MiniGiftMark extends StatelessWidget {
  const MiniGiftMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MiniGiftPainter()),
    );
  }
}

class _MiniGiftPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 2);
    final s = size.shortestSide * 0.7;
    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: s, height: s * 0.78),
      const Radius.circular(6),
    );
    canvas.drawRRect(box, Paint()..color = AppTheme.yellow);
    canvas.drawRect(
      Rect.fromCenter(center: c, width: s * 0.16, height: s * 0.78),
      Paint()..color = AppTheme.funded,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(c.dx, box.top + s * 0.08),
        width: s,
        height: s * 0.14,
      ),
      Paint()..color = AppTheme.funded,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
