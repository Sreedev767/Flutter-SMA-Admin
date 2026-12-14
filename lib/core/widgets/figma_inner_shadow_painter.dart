import 'package:flutter/material.dart';

/// Theme-Aware Figma Inner Shadow Spec Painter:
/// - Dark Mode: #09090A background with deep 6-layer inner shadows
/// - Light Mode: Clean white (#FFFFFF) background with soft slate inner shadows
class FigmaInnerShadowPainter extends CustomPainter {
  final double borderRadius;
  final Color backgroundColor;
  final bool isDarkMode;

  FigmaInnerShadowPainter({
    this.borderRadius = 28.0,
    this.backgroundColor = const Color(0xFF09090A),
    this.isDarkMode = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // 1. Solid Background Color
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRRect(rrect, bgPaint);

    // List of Inner Shadows based on Theme Mode
    final innerShadows = isDarkMode
        ? const [
            _InnerShadowSpec(
              offset: Offset(0, 20),
              blur: 10,
              spread: -20,
              color: Color(0xFF222222),
            ),
            _InnerShadowSpec(
              offset: Offset(0, -20),
              blur: 10,
              spread: -20,
              color: Color(0xFF222222),
            ),
            _InnerShadowSpec(
              offset: Offset(0, 1),
              blur: 0,
              spread: 0,
              color: Color(0xFF1A1A1A),
            ),
            _InnerShadowSpec(
              offset: Offset(0, -1),
              blur: 0,
              spread: 0,
              color: Color(0xFF1A1A1A),
            ),
            _InnerShadowSpec(
              offset: Offset(0, 4),
              blur: 0.5,
              spread: -4,
              color: Color(0xFF666666),
            ),
            _InnerShadowSpec(
              offset: Offset(0, -4),
              blur: 0.5,
              spread: -4,
              color: Color(0xFF666666),
            ),
          ]
        : const [
            _InnerShadowSpec(
              offset: Offset(0, 10),
              blur: 8,
              spread: -10,
              color: Color(0x1F94A3B8),
            ),
            _InnerShadowSpec(
              offset: Offset(0, -10),
              blur: 8,
              spread: -10,
              color: Color(0x1F94A3B8),
            ),
            _InnerShadowSpec(
              offset: Offset(0, 1),
              blur: 0,
              spread: 0,
              color: Color(0xFFE2E8F0),
            ),
            _InnerShadowSpec(
              offset: Offset(0, -1),
              blur: 0,
              spread: 0,
              color: Color(0xFFE2E8F0),
            ),
            _InnerShadowSpec(
              offset: Offset(0, 2),
              blur: 0.5,
              spread: -2,
              color: Color(0xFFCBD5E1),
            ),
            _InnerShadowSpec(
              offset: Offset(0, -2),
              blur: 0.5,
              spread: -2,
              color: Color(0xFFCBD5E1),
            ),
          ];

    for (final shadow in innerShadows) {
      _paintInnerShadow(canvas, rect, rrect, shadow);
    }
  }

  void _paintInnerShadow(
    Canvas canvas,
    Rect rect,
    RRect rrect,
    _InnerShadowSpec shadow,
  ) {
    canvas.save();
    canvas.clipRRect(rrect);

    final shadowBounds = rect.inflate(40.0);
    final shadowPath = Path()
      ..addRect(shadowBounds)
      ..addRRect(rrect.deflate(shadow.spread))
      ..fillType = PathFillType.evenOdd;

    final paint = Paint()
      ..color = shadow.color
      ..maskFilter = shadow.blur > 0
          ? MaskFilter.blur(BlurStyle.normal, shadow.blur)
          : null;

    canvas.translate(shadow.offset.dx, shadow.offset.dy);
    canvas.drawPath(shadowPath, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FigmaInnerShadowPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.isDarkMode != isDarkMode ||
        oldDelegate.borderRadius != borderRadius;
  }
}

class _InnerShadowSpec {
  final Offset offset;
  final double blur;
  final double spread;
  final Color color;

  const _InnerShadowSpec({
    required this.offset,
    required this.blur,
    required this.spread,
    required this.color,
  });
}
