import 'package:flutter/material.dart';
import 'dart:math' as math;

class ScrapbookCard extends StatelessWidget {
  final Widget child;
  final double rotation;

  const ScrapbookCard({
    Key? key,
    required this.child,
    this.rotation = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation * math.pi / 180,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF5), // Warmer card color
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9B7A5F).withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: const Color(0xFF9B7A5F).withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: const Color(0xFFE8DDD0).withOpacity(0.5),
            width: 1,
          ),
        ),
        child: CustomPaint(
          painter: TornEdgePainter(),
          child: child,
        ),
      ),
    );
  }
}

class TornEdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4C4B0).withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(0, 0);

    // Top edge with slight irregularity
    for (double i = 0; i < size.width; i += 5) {
      path.lineTo(i, math.Random(i.toInt()).nextDouble() * 2);
    }

    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);

    // Bottom edge with slight irregularity
    for (double i = size.width; i > 0; i -= 5) {
      path.lineTo(i, size.height - math.Random(i.toInt()).nextDouble() * 2);
    }

    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}