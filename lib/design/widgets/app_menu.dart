import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_text_fit.dart';

// Las filas de Más, las de eAuction 2.0 (`app_menu.dart`, decisión 46): un grupo con su título y filas con el recuadro de su
// ícono, el nombre, un valor o el número de avisos y la flecha (o lo que vaya a la derecha, como un interruptor).
class AppMenuGroup extends StatelessWidget {
  const AppMenuGroup({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final title = this.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) AppMenuTitle(title),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(AppRadius.tile),
            border: Border.all(color: colors.line),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.tile),
            child: Column(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) Divider(height: AppSpace.hair, thickness: AppSpace.hair, color: colors.line),
                  child,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// El título de una sección, en mayúsculas pequeñas.
class AppMenuTitle extends StatelessWidget {
  const AppMenuTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.sm),
    child: Semantics(
      header: true,
      child: Text(text.toUpperCase(), style: AppText.label.copyWith(color: context.colors.muted)),
    ),
  );
}

class AppMenuRow extends StatelessWidget {
  const AppMenuRow({
    super.key,
    required this.icon,
    this.glyph,
    required this.label,
    this.subtitle,
    this.value,
    this.trailing,
    this.status,
    this.onTap,
    this.danger = false,
    this.badge,
  });

  final IconData icon;
  // Un dibujo propio en lugar de [icon]: el cronómetro de Karelis en la fila de sus preferencias.
  final Widget? glyph;
  final String label;
  // Una línea más pequeña bajo el nombre, completa, sin truncar el nombre.
  final String? subtitle;
  // Con la letra grande del teléfono, debajo del nombre.
  final String? value;
  // En lugar de la flecha: un interruptor, un estado.
  final Widget? trailing;
  // Un estado en palabras, en lugar de la flecha. Con la letra grande del teléfono va debajo, para no quitarle el lugar al nombre.
  final Widget? status;
  final VoidCallback? onTap;
  final bool danger;
  // Un número en rojo, ya con su tope (los avisos sin leer, «99+»), como el de la pestaña Más (tramo 3c; eAuction, igual).
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = danger ? colors.error : colors.primary;
    final value = this.value;
    final subtitle = this.subtitle;
    final badge = this.badge;
    final status = this.status;
    final statusBelow = status != null && hasLargeText(context);
    final valueBelow = value != null && value.isNotEmpty && hasLargeText(context);
    return Semantics(
      button: onTap != null,
      label: [label, ?subtitle, ?value, ?badge].join(', '),
      excludeSemantics: trailing == null && status == null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.ms, vertical: AppSpace.s),
            child: Row(
              children: [
                Container(
                  width: AppSize.control,
                  height: AppSize.control,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.surfaceMid, borderRadius: BorderRadius.circular(AppRadius.s)),
                  child: IconTheme(
                    data: IconThemeData(color: tint, size: AppSize.iconXl),
                    child: glyph ?? Icon(icon),
                  ),
                ),
                const SizedBox(width: AppSpace.ms),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppWordText(label, style: AppText.link.copyWith(color: danger ? colors.error : colors.ink)),
                      if (subtitle != null && subtitle.isNotEmpty)
                        AppWordText(subtitle, style: AppText.small.copyWith(color: colors.muted)),
                      if (statusBelow) status,
                      if (valueBelow) AppWordText(value, style: AppText.small.copyWith(color: colors.muted)),
                    ],
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: AppSpace.s),
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: AppSize.menuBadgeWidth,
                      minHeight: AppSize.menuBadgeHeight,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: colors.error, borderRadius: BorderRadius.circular(AppRadius.pill)),
                    child: Text(badge, style: AppText.navBadge.copyWith(color: colors.onError)),
                  ),
                  const SizedBox(width: AppSpace.xs),
                ],
                // El valor ocupa lo que mide (con tope), para que las flechas queden en la misma columna (eAuction, Luis 16-Nov).
                if (value != null && value.isNotEmpty && !valueBelow) ...[
                  const SizedBox(width: AppSpace.s),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppSize.menuValueMax),
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppText.small.copyWith(color: colors.muted),
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
                ],
                // Sin flecha, su lugar queda: valores y flechas en la misma columna en todas las filas.
                trailing ??
                    (statusBelow ? null : status) ??
                    (onTap == null
                        ? const SizedBox(width: AppSize.iconXl)
                        : Icon(Icons.chevron_right_rounded, color: colors.muted, size: AppSize.iconXl)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
