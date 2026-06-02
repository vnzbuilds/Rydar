import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';

/// Top-down car seat layout from Figma Make `SeatSelection.tsx`.
class CarSeatDiagram extends StatelessWidget {
  const CarSeatDiagram({super.key, required this.seats});

  final int seats;

  @override
  Widget build(BuildContext context) {
    final isSix = seats >= 6;
    final height = isSix ? 330.0 : 270.0;
    return SizedBox(
      width: 170,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: isSix ? 340 : 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryLime.withValues(alpha: 0.13),
                  AppColors.primaryLime.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
                stops: const [0, 0.5, 0.72],
              ),
            ),
          ),
          CustomPaint(
            size: Size(170, height),
            painter: _CarSeatDiagramPainter(seats: seats),
          ),
        ],
      ),
    );
  }
}

class _CarSeatDiagramPainter extends CustomPainter {
  _CarSeatDiagramPainter({required this.seats});

  final int seats;
  static const _lime = AppColors.primaryLime;
  static const _body = Color(0xFF1B1814);

  @override
  void paint(Canvas canvas, Size size) {
    final isSix = seats >= 6;

    final bodyPath = isSix ? _bodyPath6() : _bodyPath4();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = _body
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = _lime.withValues(alpha: 0.18)
        ..strokeWidth = 1.5,
    );

    final glowCenter = Offset(85, isSix ? 147 : 132);
    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        glowCenter,
        isSix ? 66 : 60,
        [_lime.withValues(alpha: 0.07), _lime.withValues(alpha: 0)],
        [0, 1],
      );
    canvas.drawPath(bodyPath, glowPaint);

    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(46, 52)
        ..quadraticBezierTo(85, 36, 124, 52),
      dash,
    );

    canvas.drawCircle(
      const Offset(85, 66),
      9,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(
      const Offset(85, 66),
      3.5,
      Paint()..color = Colors.white.withValues(alpha: 0.1),
    );

    _seat(canvas, 33, 86, 44, 48, _lime.withValues(alpha: 0.55));
    _seat(canvas, 93, 86, 44, 48, _lime);
    _seat(canvas, 79, 94, 12, 32, Colors.black.withValues(alpha: 0.38), radius: 4);

    if (isSix) {
      _seat(canvas, 28, 150, 114, 54, _lime);
      canvas.drawLine(
        const Offset(85, 157),
        const Offset(85, 197),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.22)
          ..strokeWidth = 2,
      );
      _seat(canvas, 33, 222, 44, 48, _lime);
      _seat(canvas, 93, 222, 44, 48, _lime);
    } else {
      _seat(canvas, 33, 150, 44, 48, _lime);
      _seat(canvas, 93, 150, 44, 48, _lime);
    }
  }

  void _seat(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    Color fill, {
    double radius = 10,
  }) {
    final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawRRect(rect, Paint()..color = fill);
  }

  Path _bodyPath4() {
    return Path()
      ..moveTo(85, 12)
      ..cubicTo(62, 12, 26, 32, 22, 78)
      ..cubicTo(18, 124, 18, 168, 24, 202)
      ..cubicTo(30, 232, 54, 252, 85, 252)
      ..cubicTo(116, 252, 140, 232, 146, 202)
      ..cubicTo(152, 168, 152, 124, 148, 78)
      ..cubicTo(144, 32, 108, 12, 85, 12)
      ..close();
  }

  Path _bodyPath6() {
    return Path()
      ..moveTo(85, 12)
      ..cubicTo(62, 12, 26, 32, 22, 78)
      ..cubicTo(18, 130, 18, 188, 24, 232)
      ..cubicTo(30, 268, 54, 312, 85, 312)
      ..cubicTo(116, 312, 140, 268, 146, 232)
      ..cubicTo(152, 188, 152, 130, 148, 78)
      ..cubicTo(144, 32, 108, 12, 85, 12)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _CarSeatDiagramPainter old) => old.seats != seats;
}
