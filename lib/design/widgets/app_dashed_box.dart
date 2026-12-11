import 'package:flutter/material.dart';

import '../tokens.dart';

// Un recuadro de borde punteado: lo agendado (maqueta del programado, entregas 1 y 2), en dorado, para distinguirlo de lo hecho.
class AppDashedBox extends StatelessWidget {
  const AppDashedBox({super.key, required this.child, required this.color, required this.background, this.radius});

  final Widget child;
  final Color color;
  final Color background;
  final double? radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedPainter(color: color, background: background, radius: radius ?? AppRadius.tile),
    child: child,
  );
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({required this.color, required this.background, required this.radius});

  final Color color;
  final Color background;
  final double radius;

  static const _dash = 5.0;
  static const _gap = 4.0;
  // El trazo va centrado en el borde: medio grueso hacia adentro.
  static const _inset = AppSize.borderWidth / 2;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = _inset;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2),
      Radius.circular(radius),
    );
    canvas.drawRRect(rect, Paint()..color = background);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSize.borderWidth;
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += _dash + _gap) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) => old.color != color || old.background != background || old.radius != radius;
}
