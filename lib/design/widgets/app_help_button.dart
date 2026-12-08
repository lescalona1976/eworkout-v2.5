import 'package:flutter/material.dart';

import '../tokens.dart';

// La ayuda «?» de 38, en casi toda pantalla (Luis, 7-Dic). Sobre la foto del login va en blanco; en las páginas, con el borde de
// los controles de la barra.
class AppHelpButton extends StatelessWidget {
  const AppHelpButton({super.key, required this.onPressed, required this.semanticLabel, this.onDark = false});

  final VoidCallback onPressed;
  final String semanticLabel;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSize.control,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(AppSize.control),
            tapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: onDark ? Colors.transparent : colors.card,
            foregroundColor: onDark ? AppPalette.white : colors.primary,
            side: BorderSide(color: onDark ? AppPalette.onDarkLine : colors.line, width: AppSize.borderWidth),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.buttonCompact)),
          ),
          child: const Icon(Icons.help_outline_rounded, size: AppSize.iconXl),
        ),
      ),
    );
  }
}
