import 'dart:math';
import 'package:flutter/material.dart';

class SeawalaOrderSuccessHero extends StatefulWidget {
  const SeawalaOrderSuccessHero({super.key});

  @override
  State<SeawalaOrderSuccessHero> createState() => _SeawalaOrderSuccessHeroState();
}

class _SeawalaOrderSuccessHeroState extends State<SeawalaOrderSuccessHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_FallingSeafood> _seafoodItems;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3700),
    )..forward();

    final random = Random(42);
    const colors = [
      Color(0xFFFFD814),
      Color(0xFFFFFFFF),
      Color(0xFFF5A623),
      Color(0xFFA7DDD5),
      Color(0xFFFFE98A),
    ];

    _seafoodItems = List.generate(22, (i) {
      return _FallingSeafood(
        type: i % 4, // 0: fish, 1: prawn, 2: crab, 3: ice cube
        targetX: 85 + random.nextDouble() * 70,
        startOffsetX: (random.nextDouble() - 0.5) * 90,
        startRotation: (random.nextDouble() - 0.5) * pi,
        delayMs: 150 + i * 85 + (random.nextDouble() * 50).toInt(),
        size: 18 + random.nextDouble() * 10,
        color: colors[i % colors.length],
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF005F5A), Color(0xFF00847D)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Radial center glow
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.05),
                radius: 0.55,
                colors: [Color(0xFF0A8B82), Colors.transparent],
              ),
            ),
          ),

          // Concentric subtle rings + bubbles
          CustomPaint(
            size: Size.infinite,
            painter: _HeroBackdropPainter(),
          ),

          // 240x210 Package + Falling Seafood + Lid + Success Badge
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final double elapsedMs = _controller.value * 3700;

              // Box settle (3150ms - 3550ms)
              double scaleX = 1.0;
              double scaleY = 1.0;
              if (elapsedMs >= 3150 && elapsedMs <= 3550) {
                final t = (elapsedMs - 3150) / 400;
                if (t < 0.45) {
                  final k = t / 0.45;
                  scaleX = 1.0 + 0.035 * k;
                  scaleY = 1.0 - 0.03 * k;
                } else {
                  final k = (t - 0.45) / 0.55;
                  scaleX = 1.035 - 0.035 * k;
                  scaleY = 0.97 + 0.03 * k;
                }
              }

              // Lid close (2650ms - 3300ms)
              final double lidProgress =
                  ((elapsedMs - 2650) / 650).clamp(0.0, 1.0);
              final double lidCurve = Curves.easeOutBack.transform(lidProgress);

              // Badge pop (3200ms - 3650ms)
              final double badgeProgress =
                  ((elapsedMs - 3200) / 450).clamp(0.0, 1.0);
              final double badgeScale = badgeProgress == 0
                  ? 0.0
                  : Curves.elasticOut.transform(badgeProgress);

              // Checkmark draw (3480ms - 3700ms)
              final double tickProgress =
                  ((elapsedMs - 3480) / 220).clamp(0.0, 1.0);

              return Transform.scale(
                scaleX: scaleX,
                scaleY: scaleY,
                child: SizedBox(
                  width: 240,
                  height: 210,
                  child: Stack(
                    children: [
                      // Package body + falling seafood + closing lid
                      CustomPaint(
                        size: const Size(240, 210),
                        painter: _PackageScenePainter(
                          elapsedMs: elapsedMs,
                          seafoodItems: _seafoodItems,
                          lidProgress: lidCurve,
                        ),
                      ),

                      // Success badge at right corner of box
                      Positioned(
                        top: 64,
                        right: 2,
                        child: Transform.scale(
                          scale: badgeScale,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFFD814),
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 16,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: CustomPaint(
                              painter: _BadgeTickPainter(progress: tickProgress),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(
      center,
      142,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.13)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawCircle(
      center,
      112,
      Paint()
        ..color = const Color(0xFFFFD814).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final bubblePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(Offset(size.width * 0.13, size.height * 0.20), 6, bubblePaint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.28), 10, bubblePaint);
    canvas.drawCircle(Offset(size.width * 0.24, size.height * 0.75), 4.5, bubblePaint);
    canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.78), 7.5, bubblePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FallingSeafood {
  final int type;
  final double targetX;
  final double startOffsetX;
  final double startRotation;
  final int delayMs;
  final double size;
  final Color color;

  _FallingSeafood({
    required this.type,
    required this.targetX,
    required this.startOffsetX,
    required this.startRotation,
    required this.delayMs,
    required this.size,
    required this.color,
  });
}

class _PackageScenePainter extends CustomPainter {
  final double elapsedMs;
  final List<_FallingSeafood> seafoodItems;
  final double lidProgress;

  _PackageScenePainter({
    required this.elapsedMs,
    required this.seafoodItems,
    required this.lidProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Package inside
    final inside = Path()
      ..moveTo(48, 104)
      ..lineTo(120, 76)
      ..lineTo(192, 104)
      ..lineTo(120, 130)
      ..close();
    canvas.drawPath(inside, Paint()..color = const Color(0xFFD9AA2B));

    // 2. Falling seafood items (clipped above box bottom)
    for (final item in seafoodItems) {
      final double t = ((elapsedMs - item.delayMs) / 850).clamp(0.0, 1.0);
      if (t <= 0 || t >= 1.0 && lidProgress > 0.7) continue;

      final double easeT = Curves.easeIn.transform(t);
      final double x = item.targetX + item.startOffsetX * (1.0 - easeT);
      final double y = -40 + 142 * easeT;
      final double rot = item.startRotation * (1.0 - easeT);
      final double alpha = (t < 0.15) ? (t / 0.15) : (1.0 - lidProgress * 0.8);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      final paint = Paint()..color = item.color.withValues(alpha: alpha.clamp(0.0, 1.0));
      if (item.type == 0) {
        // Fish
        final body = Path()
          ..moveTo(-item.size * 0.4, 0)
          ..quadraticBezierTo(0, -item.size * 0.35, item.size * 0.4, 0)
          ..quadraticBezierTo(0, item.size * 0.35, -item.size * 0.4, 0)
          ..close();
        canvas.drawPath(body, paint);
      } else if (item.type == 1) {
        // Prawn
        canvas.drawArc(
          Rect.fromCenter(center: Offset.zero, width: item.size * 0.8, height: item.size * 0.8),
          0,
          pi * 1.3,
          false,
          paint..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.round,
        );
      } else if (item.type == 2) {
        // Crab
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: item.size * 0.9, height: item.size * 0.55),
          paint,
        );
      } else {
        // Ice cube
        final icePaint = Paint()..color = const Color(0xFFE0F7FA).withValues(alpha: (alpha * 0.9).clamp(0.0, 1.0));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: item.size * 0.65, height: item.size * 0.65),
            const Radius.circular(3),
          ),
          icePaint,
        );
      }
      canvas.restore();
    }

    // 3. Main front-left body
    final frontLeft = Path()
      ..moveTo(48, 104)
      ..lineTo(120, 130)
      ..lineTo(120, 185)
      ..lineTo(56, 165)
      ..close();
    canvas.drawPath(frontLeft, Paint()..color = const Color(0xFFE7B936));

    // 4. Main front-right body
    final frontRight = Path()
      ..moveTo(120, 130)
      ..lineTo(192, 104)
      ..lineTo(184, 165)
      ..lineTo(120, 185)
      ..close();
    canvas.drawPath(frontRight, Paint()..color = const Color(0xFFF9D34F));

    // 5. Front highlight
    final highlight = Path()
      ..moveTo(62, 122)
      ..lineTo(112, 140)
      ..lineTo(112, 172)
      ..lineTo(65, 158)
      ..close();
    canvas.drawPath(highlight, Paint()..color = const Color(0xFFF4CD49).withValues(alpha: 0.65));

    // 6. SEAWALA branding text
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'SEAWALA\n',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF00706B),
          height: 1.1,
        ),
        children: [
          TextSpan(
            text: 'FRESH SEAFOOD',
            style: TextStyle(
              fontSize: 6,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, const Offset(124, 146));

    // 7. Closing Lid
    final double lidYOffset = -25 * (1.0 - lidProgress);
    canvas.save();
    canvas.translate(0, lidYOffset);

    final lidTop = Path()
      ..moveTo(48, 104)
      ..lineTo(120, 76)
      ..lineTo(192, 104)
      ..lineTo(120, 132)
      ..close();
    canvas.drawPath(lidTop, Paint()..color = const Color(0xFFFFD84A));
    canvas.drawPath(
      lidTop,
      Paint()
        ..color = const Color(0xFFE5B82E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final lidEdge = Path()
      ..moveTo(48, 104)
      ..lineTo(120, 132)
      ..lineTo(192, 104)
      ..lineTo(192, 114)
      ..lineTo(120, 143)
      ..lineTo(48, 115)
      ..close();
    canvas.drawPath(lidEdge, Paint()..color = const Color(0xFFE5B52C));

    // Small teal seal centered on top face of box
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(113, 98, 14, 12), const Radius.circular(3)),
      Paint()..color = const Color(0xFF00706B),
    );
    final sealTick = Path()
      ..moveTo(116, 104)
      ..lineTo(119, 107)
      ..lineTo(124, 101);
    canvas.drawPath(
      sealTick,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PackageScenePainter oldDelegate) =>
      oldDelegate.elapsedMs != elapsedMs || oldDelegate.lidProgress != lidProgress;
}

class _BadgeTickPainter extends CustomPainter {
  final double progress;
  _BadgeTickPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = const Color(0xFF00706B)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final p1 = Offset(size.width * 0.24, size.height * 0.50);
    final p2 = Offset(size.width * 0.42, size.height * 0.68);
    final p3 = Offset(size.width * 0.76, size.height * 0.32);

    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress < 0.45) {
      final t = progress / 0.45;
      path.lineTo(p1.dx + (p2.dx - p1.dx) * t, p1.dy + (p2.dy - p1.dy) * t);
    } else {
      path.lineTo(p2.dx, p2.dy);
      final t = (progress - 0.45) / 0.55;
      path.lineTo(p2.dx + (p3.dx - p2.dx) * t, p2.dy + (p3.dy - p2.dy) * t);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BadgeTickPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
