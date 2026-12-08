import 'package:flutter/material.dart';

import '../tokens.dart';

// Deslizar una fila para quitarla, el de eAuction 2.0 (`app_swipe_delete.dart`), con el fondo rojo. [confirm] pregunta y quita;
// si devuelve false (Cancelar, o falló), la fila vuelve a su lugar. En Caballos es «Quitar de mi lista» (360, 4.2), así que el
// ícono se puede cambiar.
class AppSwipeDelete extends StatelessWidget {
  const AppSwipeDelete({
    super.key,
    required this.id,
    required this.confirm,
    required this.child,
    this.onDeleted,
    this.icon = Icons.delete_outline_rounded,
    this.label,
  });

  final String id;
  final Future<bool> Function() confirm;
  final VoidCallback? onDeleted;
  final Widget child;
  final IconData icon;
  // El nombre de la acción junto al ícono («Quitar de mi lista»).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirm(),
      onDismissed: (_) => onDeleted?.call(),
      background: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: ColoredBox(
          color: colors.error,
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpace.l),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (label != null) ...[
                    Text(label!, style: AppText.chip.copyWith(color: colors.onError)),
                    const SizedBox(width: AppSpace.s),
                  ],
                  Icon(icon, color: colors.onError, size: AppSize.iconXl),
                ],
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}
