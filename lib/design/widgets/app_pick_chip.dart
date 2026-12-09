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
