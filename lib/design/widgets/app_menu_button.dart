import 'package:flutter/material.dart';

import '../tokens.dart';

// El ☰ de la navegación v3 (Luis, 8-Dic): sin texto, de 38, en la pastilla crema, arriba a la izquierda del cronómetro y de
// Trabajos, que no llevan la barra de pestañas. Abre el menú lateral. El número de avisos llega con el tramo de notificaciones.
class AppMenuButton extends StatelessWidget {
  const AppMenuButton({super.key, required this.onPressed, required this.semanticLabel});

  // Null: apagado (con el trabajo corriendo, navegación v3).
  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSize.control,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(AppSize.control),
            tapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.primary,
            disabledBackgroundColor: colors.surfaceMid,
            disabledForegroundColor: colors.outline,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.buttonCompact)),
          ),
          child: const Icon(Icons.menu_rounded, size: AppSize.iconXl),
        ),
      ),
    );
  }
}
