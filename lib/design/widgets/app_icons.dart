import 'package:flutter/material.dart';

// El ícono de Face ID de eAuction (su maqueta del 10-Nov), dibujado aquí para no sumar un paquete de SVG.
// Toma el color y el tamaño del IconTheme, como un ícono normal.
class FaceIdIcon extends StatelessWidget {
  const FaceIdIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = theme.size ?? 24;
    return CustomPaint(size: Size.square(size), painter: _FaceIdPainter(theme.color ?? Colors.black));
  }
}

class _FaceIdPainter extends CustomPainter {
  _FaceIdPainter(this.color);

  final Color color;

  // El radio de las esquinas del marco, en la cuadrícula de 24 del dibujo.
  static const _corner = Radius.circular(2.5);

  @override
  void paint(Canvas canvas, Size size) {
    // El dibujo original es de 24×24.
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      // Las cuatro esquinas del marco.
      ..moveTo(3, 8)
      ..lineTo(3, 5.5)
      ..arcToPoint(const Offset(5.5, 3), radius: _corner)
      ..lineTo(8, 3)
      ..moveTo(16, 3)
      ..lineTo(18.5, 3)
      ..arcToPoint(const Offset(21, 5.5), radius: _corner)
      ..lineTo(21, 8)
      ..moveTo(21, 16)
      ..lineTo(21, 18.5)
      ..arcToPoint(const Offset(18.5, 21), radius: _corner)
      ..lineTo(16, 21)
      ..moveTo(8, 21)
      ..lineTo(5.5, 21)
      ..arcToPoint(const Offset(3, 18.5), radius: _corner)
      ..lineTo(3, 16)
      // Ojos, nariz y sonrisa.
      ..moveTo(8.5, 9)
      ..lineTo(8.5, 10.5)
      ..moveTo(15.5, 9)
      ..lineTo(15.5, 10.5)
      ..moveTo(12, 9)
      ..lineTo(12, 13.2)
      ..lineTo(10.9, 13.2)
      ..moveTo(9, 16.2)
      ..cubicTo(10.8, 17.6, 13.2, 17.6, 15, 16.2);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FaceIdPainter oldDelegate) => oldDelegate.color != color;
}
