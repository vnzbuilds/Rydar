import 'package:flutter/material.dart';

/// Inline vehicle art (fallback when SVG assets fail).
class MotoIllustration extends StatelessWidget {
  const MotoIllustration({super.key, this.width = 110, this.height = 72, this.color});

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _MotoPainter(color: color ?? const Color(0xFFCAFC42)),
    );
  }
}

class CarIllustration extends StatelessWidget {
  const CarIllustration({super.key, this.width = 110, this.height = 68, this.color});

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _CarPainter(color: color ?? const Color(0xFFF5F5F5)),
    );
  }
}

class _MotoPainter extends CustomPainter {
  _MotoPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 110;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * s
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void wheel(double cx, double cy, double r) {
      canvas.drawCircle(Offset(cx * s, cy * s), r * s, p);
      canvas.drawCircle(Offset(cx * s, cy * s), (r - 4) * s, p..strokeWidth = 1.5 * s);
    }

    wheel(22, 54, 17);
    wheel(88, 54, 17);
    canvas.drawLine(Offset(22 * s, 37 * s), Offset(40 * s, 18 * s), p);
    canvas.drawLine(Offset(40 * s, 18 * s), Offset(62 * s, 18 * s), p);
    canvas.drawLine(Offset(62 * s, 18 * s), Offset(88 * s, 37 * s), p);
    canvas.drawLine(Offset(62 * s, 18 * s), Offset(68 * s, 10 * s), p..strokeWidth = 2 * s);
    canvas.drawLine(Offset(68 * s, 10 * s), Offset(80 * s, 10 * s), p);
    canvas.drawLine(Offset(40 * s, 18 * s), Offset(62 * s, 18 * s), Paint()..color = color..strokeWidth = 4 * s..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CarPainter extends CustomPainter {
  _CarPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 110;
    final sy = size.height / 68;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * sx
      ..color = color
      ..strokeJoin = StrokeJoin.round;

    final body = Path()
      ..moveTo(8 * sx, 42 * sy)
      ..lineTo(8 * sx, 30 * sy)
      ..lineTo(12 * sx, 26 * sy)
      ..lineTo(28 * sx, 26 * sy)
      ..lineTo(38 * sx, 12 * sy)
      ..lineTo(72 * sx, 12 * sy)
      ..lineTo(84 * sx, 26 * sy)
      ..lineTo(98 * sx, 26 * sy)
      ..lineTo(102 * sx, 30 * sy)
      ..lineTo(102 * sx, 42 * sy)
      ..lineTo(98 * sx, 46 * sy)
      ..lineTo(12 * sx, 46 * sy)
      ..close();
    canvas.drawPath(body, p);

    void wheel(double cx, double cy) {
      canvas.drawCircle(Offset(cx * sx, cy * sy), 13 * sx, p);
      canvas.drawCircle(Offset(cx * sx, cy * sy), 6 * sx, p..strokeWidth = 1.5 * sx);
    }

    wheel(28, 46);
    wheel(82, 46);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
