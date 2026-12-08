import 'package:flutter/material.dart';

class UnitbvEmblem extends StatelessWidget {
  final double size;
  final Color? color;

  const UnitbvEmblem({
    super.key,
    this.size = 32,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveColor = color ?? (isDark ? Colors.white : Colors.black);

    return CustomPaint(
      size: Size(size, size),
      painter: _UnitbvEmblemPainter(effectiveColor),
    );
  }
}

class _UnitbvEmblemPainter extends CustomPainter {
  final Color color;

  _UnitbvEmblemPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Cele două linii orizontale de sus (frontonul)
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.84, h * 0.11), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.25, w * 0.84, h * 0.11), paint);

    // Cele 2 coloane din stânga
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.43, w * 0.11, h * 0.49), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.24, h * 0.43, w * 0.11, h * 0.49), paint);

    // Zona centrală (pătrat + cele două coloane scurte dedesubt)
    canvas.drawRect(Rect.fromLTWH(w * 0.40, h * 0.43, w * 0.20, h * 0.20), paint);
    final holePaint = Paint()..blendMode = BlendMode.clear;
    canvas.saveLayer(Rect.fromLTWH(0, 0, w, h), Paint());
    canvas.drawRect(Rect.fromLTWH(w * 0.40, h * 0.43, w * 0.20, h * 0.20), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.46, h * 0.49, w * 0.08, h * 0.08), holePaint);
    canvas.restore();

    canvas.drawRect(Rect.fromLTWH(w * 0.40, h * 0.69, w * 0.08, h * 0.23), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.52, h * 0.69, w * 0.08, h * 0.23), paint);

    // Cele 2 coloane din dreapta
    canvas.drawRect(Rect.fromLTWH(w * 0.65, h * 0.43, w * 0.11, h * 0.49), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.81, h * 0.43, w * 0.11, h * 0.49), paint);
  }

  @override
  bool shouldRepaint(covariant _UnitbvEmblemPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}