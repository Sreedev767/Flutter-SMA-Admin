import 'package:flutter/material.dart';

class EmblemLogo extends StatelessWidget {
  final double size;
  final Color color;

  const EmblemLogo({
    super.key,
    this.size = 56.0,
    this.color = const Color(0xFF8E8E93),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.65,
      child: CustomPaint(
        painter: _EmblemPainter(color: color),
      ),
    );
  }
}

class _EmblemPainter extends CustomPainter {
  final Color color;

  _EmblemPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = color;

    final outerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(outerRRect, paint);

    final innerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.22,
        size.height * 0.25,
        size.width * 0.56,
        size.height * 0.5,
      ),
      Radius.circular(size.height * 0.25),
    );
    canvas.drawRRect(innerRRect, paint);

    final centerPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = color;

    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      size.height * 0.1,
      centerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
