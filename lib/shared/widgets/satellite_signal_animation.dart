import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';

/// Satellite hub with outward-propagating rings (ref: figma_make_src/animation).
class SatelliteSignalAnimation extends StatefulWidget {
  const SatelliteSignalAnimation({super.key, this.size = 200});

  final double size;

  @override
  State<SatelliteSignalAnimation> createState() => _SatelliteSignalAnimationState();
}

class _SatelliteSignalAnimationState extends State<SatelliteSignalAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  static double _easePulse(double t) => (1 - math.cos(t * math.pi * 2)) / 2;

  @override
  Widget build(BuildContext context) {
    final dim = widget.size;

    return AnimatedBuilder(
      animation: _loop,
      builder: (context, _) {
        final t = _loop.value;
        final hubScale = 0.96 + _easePulse(t) * 0.06;
        final hubGlow = 0.38 + _easePulse(t + 0.25) * 0.22;

        return RepaintBoundary(
          child: SizedBox(
            width: dim,
            height: dim,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(dim, dim),
                  painter: _ExpandingRingsPainter(progress: t),
                ),
                Transform.scale(
                  scale: hubScale,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFE8FF5A),
                          AppColors.primaryLime,
                          const Color(0xFF9EB82E),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryLime.withValues(alpha: hubGlow),
                          blurRadius: 26,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.satellite_alt_rounded,
                      size: 34,
                      color: AppColors.onPrimaryLime,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Expanding stroke + soft fill waves from the hub outward.
class _ExpandingRingsPainter extends CustomPainter {
  _ExpandingRingsPainter({required this.progress});

  final double progress;
  static const _lime = AppColors.primaryLime;
  static const _limeDeep = Color(0xFF6A8A28);
  static const _hubRadius = 36.0;
  static const _ringCount = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.48;
    final startR = _hubRadius + 2;

    for (var i = 0; i < _ringCount; i++) {
      final t = (progress + i / _ringCount) % 1.0;
      if (t < 0.03) continue;

      final radius = ui.lerpDouble(startR, maxR, t)!;
      final fade = math.pow(1 - t, 1.5).toDouble();

      // Soft filled wave — reads as the circle growing (ref frames 3–5).
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [
              _lime.withValues(alpha: fade * 0.14),
              _limeDeep.withValues(alpha: fade * 0.06),
              Colors.transparent,
            ],
            [0.85, 0.95, 1.0],
          ),
      );

      // Sharp leading edge.
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _lime.withValues(alpha: fade * 0.58),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ExpandingRingsPainter old) => old.progress != progress;
}
