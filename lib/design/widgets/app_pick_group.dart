import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_text_fit.dart';

// Los datos que se eligen en una hoja, juntos en una tarjeta con separadores, como los ajustes del iPhone (Luis, 13-Nov;
// maqueta de la ficha del workout, opción 2). Cada fila: la etiqueta, el valor a la derecha y la flecha. Sin `onTap`, la
// fila es de solo lectura: el valor tenue y un candado en vez de la flecha.

class AppPickGroup extends StatelessWidget {
  const AppPickGroup({super.key, required this.children});

  final List<AppPickRow> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: AppSize.hairline, thickness: AppSize.hairline, color: colors.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

class AppPickRow extends StatelessWidget {
  const AppPickRow({super.key, required this.label, this.value = '', this.leading, this.onTap});

  final String label;
  final String value;

  /// Algo antes del valor, como el punto de un color.
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locked = onTap == null;
    final labelStyle = AppText.small.copyWith(color: colors.muted);
    final valueStyle = AppText.small.copyWith(color: locked ? colors.muted : colors.ink, fontWeight: FontWeight.w700);
    final large = hasLargeText(context);
    return Semantics(
      button: !locked,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touch),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: large ? AppSpace.s : 0),
            child: Row(
              children: [
                if (large)
                  // Con la letra grande del teléfono, el valor va debajo: lado a lado no caben.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppWordText(label, style: labelStyle),
                        if (leading != null || value.isNotEmpty)
                          Row(
                            children: [
                              ?leading,
                              if (leading != null && value.isNotEmpty) const SizedBox(width: AppSpace.s),
                              if (value.isNotEmpty) Expanded(child: AppWordText(value, style: valueStyle)),
                            ],
                          ),
                      ],
                    ),
                  )
                else ...[
                  Text(label, style: labelStyle),
                  const SizedBox(width: AppSpace.m),
                  // El valor, pegado a la derecha junto a la flecha.
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ?leading,
                        if (leading != null && value.isNotEmpty) const SizedBox(width: AppSpace.s),
                        if (value.isNotEmpty)
                          Flexible(
                            child: Text(
                              value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: valueStyle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(width: AppSpace.xs),
                Icon(
                  locked ? Icons.lock_outline_rounded : Icons.chevron_right_rounded,
                  size: AppSize.iconSmall,
                  color: colors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
