import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A palette preview swatch, like Grit/Android: a circle divided into pie
/// slices of the palette's key colors. The selected one uses a scalloped
/// ("sunny") shape with a primary overlay and a check mark.
class PaletteCircle extends StatelessWidget {
  const PaletteCircle({
    super.key,
    required this.colors,
    required this.selected,
    required this.onTap,
    required this.overlayColor,
    required this.checkColor,
    this.size = 50,
  });

  /// The slice colors, drawn clockwise.
  final List<Color> colors;
  final bool selected;
  final VoidCallback onTap;
  final Color overlayColor;
  final Color checkColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ShapeBorder shape = selected
        ? const StarBorder(
            points: 9,
            innerRadiusRatio: 0.82,
            pointRounding: 0.5,
            valleyRounding: 0.5,
          )
        : const CircleBorder();

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: ShapeBorderClipper(shape: shape),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _PiePainter(colors)),
                  if (selected)
                    ColoredBox(color: overlayColor.withValues(alpha: 0.7)),
                ],
              ),
            ),
            if (selected)
              Center(child: Icon(Icons.check, color: checkColor, size: 22)),
          ],
        ),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.colors);

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;
    final rect = Offset.zero & size;
    final sweep = 2 * math.pi / colors.length;
    for (var i = 0; i < colors.length; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, i * sweep - math.pi / 2, sweep, true, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter old) => old.colors != colors;
}
