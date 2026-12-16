import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PaymentConfettiOverlay extends StatefulWidget {
  final bool isSuccess;
  final Widget child;

  const PaymentConfettiOverlay({
    super.key,
    required this.isSuccess,
    required this.child,
  });

  @override
  State<PaymentConfettiOverlay> createState() => _PaymentConfettiOverlayState();
}

class _PaymentConfettiOverlayState extends State<PaymentConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    final random = Random();
    final colors = widget.isSuccess
        ? const [
            Color(0xFF006B6B), // Deep Teal
            Color(0xFFFED615), // Seawala Yellow
            Color(0xFF007C91), // Ocean Blue
            Color(0xFF2E7D32), // Emerald
            Color(0xFFFDFCE9), // Warm Cream
          ]
        : const [
            Color(0xFFD32F2F), // Alert Red
            Color(0xFFFF8F00), // Amber
            Color(0xFF64777D), // Slate
          ];

    _particles = List.generate(widget.isSuccess ? 65 : 28, (index) {
      return _ConfettiParticle(
        x: random.nextDouble(),
        y: -random.nextDouble() * 0.25,
        vx: (random.nextDouble() - 0.5) * 0.35,
        vy: 0.45 + random.nextDouble() * 0.65,
        size: 6 + random.nextDouble() * 7,
        rotation: random.nextDouble() * pi * 2,
        rotationSpeed: (random.nextDouble() - 0.5) * 8,
        color: colors[index % colors.length],
        isCircle: random.nextBool(),
      );
    });

    _playFeedback();
    _controller.forward();
  }

  Future<void> _playFeedback() async {
    try {
      if (widget.isSuccess) {
        HapticFeedback.mediumImpact();
        await _audioPlayer.setReleaseMode(ReleaseMode.stop);
        await _audioPlayer.play(AssetSource('notification.wav'), volume: 1.0);
      } else {
        HapticFeedback.heavyImpact();
      }
    } catch (_) {
      // Ignore audio errors on unsupported platforms
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              if (_controller.isCompleted) return const SizedBox.shrink();
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _ConfettiPainter(
                  particles: _particles,
                  progress: _controller.value,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ConfettiParticle {
  final double x;
  final double y;
  final double vx;
  final double vy;
  final double size;
  final double rotation;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;

  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final double opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    for (final p in particles) {
      final paint = Paint()..color = p.color.withValues(alpha: opacity);
      final double dx = (p.x + p.vx * progress) * size.width;
      final double dy = (p.y + p.vy * progress) * size.height;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.rotation + p.rotationSpeed * progress);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
