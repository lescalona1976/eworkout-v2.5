import 'package:flutter/material.dart';

import '../tokens.dart';

// La píldora de eAuction 2.0 (`app_pill_chip.dart`): ícono y palabra. Con `active` es un interruptor y se rellena encendida; sin
// él es una acción y va sin relleno. En eWorkout, el color del modo es el principal. Caballos la usa para los filtros (Todos,
// Favoritos, Nuevos) y el chip «N por subir».
class AppPillChip extends StatelessWidget {
  const AppPillChip({super.key, required this.icon, required this.label, required this.onTap, this.active});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool? active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final on = active ?? false;
    final ink = on ? colors.onPrimary : colors.primary;
    return Semantics(
      toggled: active,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSize.control),
          padding: const EdgeInsets.fromLTRB(AppSpace.s, AppSpace.xxs, AppSpace.ms, AppSpace.xxs),
          decoration: BoxDecoration(
            color: on ? colors.primary : null,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: on ? colors.primary : colors.line, width: AppSize.borderWidth),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSize.iconM, color: ink),
              const SizedBox(width: AppSpace.xs),
              Text(label, style: AppText.chip.copyWith(color: ink)),
            ],
          ),
        ),
      ),
    );
  }
}
