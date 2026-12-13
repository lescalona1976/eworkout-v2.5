import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_text_fit.dart';

// Elegir una de pocas opciones, lado a lado, cada una con su ícono y su nombre: la apariencia, el idioma y la superficie. El de
// eAuction 2.0 (`app_segmented.dart`), sin sus variantes de la galería. Sin ícono, solo la palabra: el periodo de Tendencias, cinco
// opciones que se encogen antes de cortarse (maqueta del 12-Dic).
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({super.key, required this.options, required this.value, required this.onChanged});

  final List<(T value, IconData? icon, String label)> options;
  final T value;
  final ValueChanged<T> onChanged;

  Widget _label(String label, bool selected, AppColors colors, TextScaler? scaler) => Text(
    label,
    maxLines: 1,
    textScaler: scaler,
    style: AppText.chip.copyWith(color: selected ? colors.primary : colors.muted),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Una sola letra para todas: con la grande del teléfono crecen juntas, hasta donde cabe la más larga junto a su ícono.
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - AppSpace.xs) / options.length;
        final hasIcon = options.any((option) => option.$2 != null);
        final icon = hasIcon ? AppSize.iconL + AppSpace.sm : 0.0;
        final scaler = fitTextScaler(
          context,
          texts: [for (final (_, _, label) in options) label],
          style: AppText.chip,
          room: cell - icon - AppSpace.xs - AppSpace.hair,
          min: AppSize.rowTextMinScale,
        );
        // Con la letra grande y sin lugar ni para la normal, una opción sobre otra («Solo con Wi-Fi»).
        final stacked = hasIcon && hasLargeText(context) && scaler.scale(1) < 1;
        Widget option((T, IconData?, String) entry) {
          final (option, icon, label) = entry;
          return Semantics(
            button: true,
            selected: option == value,
            label: label,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(option),
              child: AnimatedContainer(
                duration: AppDuration.quick,
                height: AppSize.segmented,
                decoration: BoxDecoration(
                  color: option == value ? colors.card : null,
                  borderRadius: BorderRadius.circular(AppRadius.s),
                  border: option == value ? Border.all(color: colors.primary, width: AppSize.borderWidth) : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: AppSize.iconL, color: option == value ? colors.primary : colors.muted),
                      const SizedBox(width: AppSpace.sm),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _label(label, option == value, colors, stacked ? null : scaler),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.all(AppSpace.xxs),
          decoration: BoxDecoration(color: colors.surfaceMid, borderRadius: BorderRadius.circular(AppRadius.field)),
          child: stacked
              ? Column(mainAxisSize: MainAxisSize.min, children: [for (final entry in options) option(entry)])
              : Row(children: [for (final entry in options) Expanded(child: option(entry))]),
        );
      },
    );
  }
}

// Una opción en forma de píldora, para elegir entre más opciones de las que caben lado a lado (el pelaje del caballo sin asignar).
// La de eAuction (`AppFilterChip`), sin su cuenta: con [leading] a la izquierda (la muestra del pelaje) y ✓ en la elegida, para no
// depender solo del color.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({super.key, required this.label, required this.selected, required this.onTap, this.leading});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = selected ? colors.onPrimaryContainer : colors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.primaryContainer : colors.card,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? colors.primary : colors.line, width: AppSize.borderWidth),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.control),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.ms),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: AppSpace.sm)],
                  Text(label, style: AppText.chip.copyWith(color: ink)),
                  if (selected) ...[
                    const SizedBox(width: AppSpace.xs),
                    Icon(Icons.check_rounded, size: AppSize.iconM, color: colors.primary),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
