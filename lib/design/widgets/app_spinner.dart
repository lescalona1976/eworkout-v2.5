import 'package:flutter/material.dart';

import '../tokens.dart';

// La espera única de la app (eAuction, Luis 11-Nov): la ruedita circular, nunca shimmer. Tres tamaños:
// - `small`, dentro de un botón;
// - `medium`, en un cuadro o una fila;
// - `large`, en el centro de una pantalla que carga.
// Con `value`, muestra el avance; sin él, gira.
enum AppSpinnerSize {
  small(AppSize.progress, AppSize.progressStroke),
  medium(26, 2.6),
  large(40, 3.4);

  const AppSpinnerSize(this.dimension, this.stroke);

  final double dimension;
  final double stroke;
}

class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = AppSpinnerSize.small, this.value, this.color, this.dimension});

  final AppSpinnerSize size;
  final double? value;
  // Si no, el color principal; dentro de un botón relleno, el de su texto.
  final Color? color;
  // Alrededor de otra pieza (el anillo de una foto que sube): ocupa su tamaño, con el trazo de [size].
  final double? dimension;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: dimension ?? size.dimension,
      child: CircularProgressIndicator(
        strokeWidth: size.stroke,
        value: value,
        color: color ?? colors.primary,
        // Con avance, la pista se ve; girando, no hace falta.
        backgroundColor: value == null ? null : colors.line,
      ),
    );
  }
}
