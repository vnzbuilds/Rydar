import 'package:flutter/material.dart';

enum ProviderVehicleType { car, moto, van, suv }

/// Line-art vehicle icons from Figma Make ComparingLoader.
class ProviderVehicleIcon extends StatelessWidget {
  const ProviderVehicleIcon({
    super.key,
    required this.type,
    required this.color,
    this.width = 28,
    this.height = 22,
  });

  final ProviderVehicleType type;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _ProviderVehiclePainter(type: type, color: color),
    );
  }
}

class _ProviderVehiclePainter extends CustomPainter {
  _ProviderVehiclePainter({required this.type, required this.color});

  final ProviderVehicleType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final sx = size.width / 28;
    final sy = size.height / (type == ProviderVehicleType.moto ? 22 : 20);

    void wheel(double cx, double cy, double r) {
      canvas.drawCircle(Offset(cx * sx, cy * sy), r * sx, p..strokeWidth = 2 * sx);
    }

    switch (type) {
      case ProviderVehicleType.moto:
        wheel(6, 16, 5);
        wheel(22, 16, 5);
        canvas.drawLine(Offset(6 * sx, 11 * sy), Offset(10 * sx, 6 * sy), p);
        canvas.drawLine(Offset(10 * sx, 6 * sy), Offset(18 * sx, 6 * sy), p);
        canvas.drawLine(Offset(18 * sx, 6 * sy), Offset(22 * sx, 11 * sy), p);
        canvas.drawLine(Offset(18 * sx, 6 * sy), Offset(20 * sx, 2 * sy), p..strokeWidth = 1.5 * sx);
        canvas.drawLine(Offset(20 * sx, 2 * sy), Offset(24 * sx, 2 * sy), p);
        break;
      case ProviderVehicleType.van:
      case ProviderVehicleType.suv:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(2 * sx, 7 * sy, 24 * sx, 10 * sy),
            Radius.circular(3 * sx),
          ),
          p,
        );
        canvas.drawLine(Offset(6 * sx, 7 * sy), Offset(9 * sx, 2 * sy), p);
        canvas.drawLine(Offset(9 * sx, 2 * sy), Offset(22 * sx, 2 * sy), p);
        canvas.drawLine(Offset(22 * sx, 2 * sy), Offset(26 * sx, 7 * sy), p);
        wheel(7, 17, 3);
        wheel(21, 17, 3);
        break;
      case ProviderVehicleType.car:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(2 * sx, 8 * sy, 24 * sx, 9 * sy),
            Radius.circular(3 * sx),
          ),
          p,
        );
        canvas.drawLine(Offset(5 * sx, 8 * sy), Offset(8 * sx, 3 * sy), p);
        canvas.drawLine(Offset(8 * sx, 3 * sy), Offset(20 * sx, 3 * sy), p);
        canvas.drawLine(Offset(20 * sx, 3 * sy), Offset(23 * sx, 8 * sy), p);
        wheel(7.5, 17, 2.5);
        wheel(20.5, 17, 2.5);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ProviderVehiclePainter old) =>
      old.type != type || old.color != color;
}
