import 'package:flutter/material.dart';

class PatternOverlay extends StatelessWidget {
  final double opacity;
  const PatternOverlay({super.key, this.opacity = 0.055});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(painter: _PatternPainter()),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = const Color(0xFFFFB800)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    final linePaint = Paint()
      ..color = const Color(0xFFFF6B00)
      ..strokeWidth = 0.25;

    for (int i = 0; i < 8; i++) {
      final x = 48.0 * i + 4;
      for (int j = 0; j < 20; j++) {
        canvas.drawCircle(Offset(x, 44.0 * j + 22), 1.2, dotPaint);
      }
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    canvas.drawLine(
        const Offset(0, 200), Offset(size.width, 600), linePaint);
    canvas.drawLine(
        Offset(size.width, 150), const Offset(0, 650), linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AmbientOrb extends StatelessWidget {
  final double? top, bottom, left, right;
  final double size;
  final Color color;

  const AmbientOrb({
    super.key,
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}
