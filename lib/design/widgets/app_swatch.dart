import 'package:flutter/material.dart';

import '../tokens.dart';

// La muestra de un color: el de una preferencia del cronómetro en su fila (maqueta del 8-Dic, 26) y cada opción de la hoja de
// color, del alto de un toque. La elegida lleva ✓ y el borde del color principal, para no depender solo del color.
class AppSwatch extends StatelessWidget {
  const AppSwatch({super.key, required this.color, this.size = AppSize.swatch, this.selected = false});

  final Color color;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // El ✓ va en blanco o en negro, el que contraste con la muestra.
    final check = ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? AppPalette.white : AppPalette.black;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: Border.all(
          color: selected ? colors.primary : colors.line,
          width: selected ? AppSize.focusBorderWidth : AppSize.hairline,
        ),
      ),
      child: selected ? Icon(Icons.check_rounded, size: AppSize.iconL, color: check) : null,
    );
  }
}
