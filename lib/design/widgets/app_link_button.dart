import 'package:flutter/material.dart';

import '../tokens.dart';

// El enlace de texto: «¿Olvidaste tu clave?», «Crear cuenta», «Inicia sesión» y «Saltar» (maqueta 4 y 5). Es la excepción de
// eAuction para los enlaces: no lleva ícono, pero no es un botón (`AppButton` sí lo exige). Responde en 48 aunque se vea en 38.
class AppLinkButton extends StatelessWidget {
  const AppLinkButton({super.key, required this.label, required this.onPressed, this.onDark = false});

  final String label;
  final VoidCallback? onPressed;
  // Sobre fondo oscuro (la bienvenida): en blanco.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = onDark ? AppPalette.white : colors.primary;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(AppSize.control, AppSize.control),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
        foregroundColor: color,
        disabledForegroundColor: color.withValues(alpha: 0.6),
        textStyle: AppText.link,
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.buttonCompact)),
      ),
      child: Text(label),
    );
  }
}
