import 'package:flutter/material.dart';

import '../tokens.dart';

// El botón de arriba del cronómetro (maqueta del cronómetro, entregas 1 y 2; eAuction 2.0, `_Pick`): lo que se elige, con su
// ícono o su muestra delante y la flecha que dice que abre una hoja. Sin [onTap] queda apagado, en gris y sin flecha
// (con el trabajo corriendo), con la misma opacidad que un botón apagado de la barra de abajo.
class AppPickChip extends StatelessWidget {
  const AppPickChip({super.key, required this.leading, required this.label, required this.onTap});

  final Widget leading;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onTap != null;
    final ink = enabled ? colors.ink : colors.outline;
    return Semantics(
      button: true,
      enabled: enabled,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSize.control),
          padding: const EdgeInsets.fromLTRB(AppSpace.ms, AppSpace.xxs, AppSpace.s, AppSpace.xxs),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(opacity: enabled ? 1 : 0.6, child: leading),
              const SizedBox(width: AppSpace.sm),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.chip.copyWith(color: ink),
                ),
              ),
              if (enabled) ...[
                const SizedBox(width: AppSpace.xxs),
                Icon(Icons.expand_more_rounded, size: AppSize.iconL, color: colors.muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Un aviso de un renglón entre los botones de arriba del cronómetro (maqueta del reloj, 13-Dic): «Agendados de hoy: 3», «En vivo
/// ahora: 1» o el agendado cargado. Con [onTap] abre algo y lleva la flecha; con [onClose], una ✕ que lo suelta: solo la ✕, para
/// que un toque en el texto no lo quite.
class AppNoticeChip extends StatelessWidget {
  const AppNoticeChip({
    super.key,
    required this.leading,
    required this.label,
    required this.fill,
    required this.line,
    this.semanticsLabel,
    this.onTap,
    this.onClose,
    this.closeLabel,
  });

  final Widget leading;
  final String label;
  final Color fill;
  final Color line;
  final String? semanticsLabel;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final String? closeLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onClose = this.onClose;
    final body = Semantics(
      button: onTap != null,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: AppSpace.sm),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.chip.copyWith(color: colors.ink),
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.muted),
        ],
      ),
    );
    final chip = Container(
      constraints: const BoxConstraints(minHeight: AppSize.control),
      padding: EdgeInsets.only(left: AppSpace.ms, right: onClose == null ? AppSpace.s : 0),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: line, width: AppSize.borderWidth),
      ),
      child: onClose == null
          ? body
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: body),
                Semantics(
                  button: true,
                  label: closeLabel,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onClose,
                    child: SizedBox(
                      width: AppSize.control,
                      height: AppSize.control,
                      child: Icon(Icons.close_rounded, size: AppSize.iconL, color: colors.ink),
                    ),
                  ),
                ),
              ],
            ),
    );
    if (onTap == null) return chip;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: chip);
  }
}
