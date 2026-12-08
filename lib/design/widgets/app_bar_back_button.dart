import 'package:flutter/material.dart';

import '../tokens.dart';

// Volver en la barra de arriba, encerrado y de 38 como el logo (eAuction, `AppBarBackButton`, decisión 32). Reemplaza la flecha
// suelta de Flutter.
class AppBarBackButton extends StatelessWidget {
  const AppBarBackButton({super.key, this.onPressed, this.label});

  final VoidCallback? onPressed;
  // Para el lector de pantalla; si no, el «Atrás» del sistema.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label ?? MaterialLocalizations.of(context).backButtonTooltip,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSize.control,
        child: OutlinedButton(
          onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(AppSize.control),
            tapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: colors.card,
            foregroundColor: colors.ink,
            side: BorderSide(color: colors.line, width: AppSize.borderWidth),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.buttonCompact)),
          ),
          child: const Icon(Icons.arrow_back_rounded, size: AppSize.iconXl),
        ),
      ),
    );
  }
}
