import 'package:flutter/material.dart';

import '../tokens.dart';

// El interruptor único de eAuction: la forma nativa de cada teléfono; encendido con el color principal, y sobre fondo oscuro con
// el dorado de la marca (maqueta 5); apagado, gris neutro.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged, this.onDark = false});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: onDark ? AppPalette.gold : colors.primary,
      activeThumbColor: AppPalette.white,
      inactiveTrackColor: onDark ? AppPalette.onDarkFaint : colors.line,
      inactiveThumbColor: AppPalette.white,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

// Un renglón con texto a la izquierda y el interruptor a la derecha; todo el renglón responde.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onDark = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touch),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: AppText.small.copyWith(color: onDark ? AppPalette.onDarkSoft : colors.ink)),
              ),
              AppSwitch(value: value, onChanged: onChanged, onDark: onDark),
            ],
          ),
        ),
      ),
    );
  }
}
