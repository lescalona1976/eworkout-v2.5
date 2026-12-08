import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_spinner.dart';

enum AppButtonVariant {
  // Relleno con el color principal: la acción principal de la pantalla.
  primary,
  // Contorno con el color principal: Cancelar y las acciones secundarias.
  outline,
  // Solo texto, con su ícono: acciones terciarias.
  text,
  // Relleno rojo: confirmar algo que no se deshace, como Eliminar.
  danger,
  // Contorno rojo: el botón que lleva a eliminar, antes de confirmar.
  dangerOutline,
  // Sobre fondo oscuro (la bienvenida): relleno blanco con el texto del fondo, como eAuction.
  light,
}

// Los dos altos de botón de la maqueta: 48 (el grande, a lo ancho) y 38 (el compacto, el de la regla de 38 × 38).
enum AppButtonSize { regular, compact }

// El botón único de la app, como el de eAuction 2.0. Mientras `loading` está activo, muestra su ruedita y no responde.
// Todo botón con texto lleva ícono (CLAUDE.md, Diseño): se exige al construirlo, también en los de solo texto.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.loading = false,
    this.expand = true,
  }) : assert(
         icon != null || leading != null || trailingIcon != null,
         'AppButton: todo botón con texto lleva su ícono (CLAUDE.md, Diseño).',
       );

  final String label;
  final VoidCallback? onPressed;
  // El ícono antes del texto; `leading` lo reemplaza cuando hace falta un dibujo que no es de Material.
  final IconData? icon;
  final Widget? leading;
  // El ícono después del texto: «Siguiente ›» de la bienvenida (eAuction).
  final IconData? trailingIcon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.primary => (colors.primary, colors.onPrimary, null),
      AppButtonVariant.outline => (Colors.transparent, colors.primary, colors.primary),
      AppButtonVariant.text => (Colors.transparent, colors.primary, null),
      AppButtonVariant.danger => (colors.error, colors.onError, null),
      AppButtonVariant.dangerOutline => (Colors.transparent, colors.error, colors.error),
      AppButtonVariant.light => (AppPalette.white, AppPalette.night, null),
    };
    final compact = size == AppButtonSize.compact;
    final height = compact ? AppSize.control : AppSize.touch;
    final radius = compact ? AppRadius.buttonCompact : AppRadius.button;

    final content = loading
        ? AppSpinner(color: foreground)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null || icon != null) ...[
                leading ?? Icon(icon, size: compact ? AppSize.iconL : AppSize.iconSmall),
                const SizedBox(width: AppSpace.s),
              ],
              // Siempre en una línea: si no cabe, se achica en vez de partirse (eAuction, 16-Nov).
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, softWrap: false, textAlign: TextAlign.center),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpace.xs),
                Icon(trailingIcon, size: compact ? AppSize.iconL : AppSize.iconSmall),
              ],
            ],
          );

    final button = TextButton(
      onPressed: loading ? null : onPressed,
      style: TextButton.styleFrom(
        minimumSize: Size(height, height),
        maximumSize: Size(double.infinity, height),
        padding: EdgeInsets.symmetric(horizontal: compact ? AppSpace.ml : AppSpace.l),
        backgroundColor: background,
        foregroundColor: foreground,
        disabledForegroundColor: foreground.withValues(alpha: 0.6),
        disabledBackgroundColor: background == Colors.transparent ? background : background.withValues(alpha: 0.6),
        textStyle: compact ? AppText.buttonCompact : AppText.button,
        // El toque responde en 48 aunque el botón compacto mida 38, como el margen de toque de eAuction.
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: border == null ? BorderSide.none : BorderSide(color: border, width: AppSize.borderWidth),
        ),
      ),
      child: content,
    );

    return Semantics(
      button: true,
      label: loading ? label : null,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}

// El botón cuadrado de ícono, de 38 × 38 con contorno (la regla de 38 de eAuction y la maqueta). Lleva su texto para el lector
// de pantalla.
class AppIconButton extends StatelessWidget {
  const AppIconButton({super.key, this.icon, this.glyph, required this.onPressed, required this.semanticLabel})
    : assert(icon != null || glyph != null, 'AppIconButton lleva ícono o glifo');

  final IconData? icon;
  // Un glifo propio en lugar del ícono de Material: la carita de Face ID (eAuction `FaceIdIcon`).
  final Widget? glyph;
  final VoidCallback? onPressed;
  final String semanticLabel;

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
            foregroundColor: colors.primary,
            side: BorderSide(color: colors.primary, width: AppSize.borderWidth),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.buttonCompact)),
          ),
          child: glyph ?? Icon(icon, size: AppSize.iconXl),
        ),
      ),
    );
  }
}
