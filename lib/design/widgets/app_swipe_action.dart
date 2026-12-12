import 'package:flutter/material.dart';

import '../tokens.dart';

// Deslizar una fila para una acción que no borra, el de eAuction 2.0 (`app_swipe_action.dart`): archivar un aviso de la bandeja,
// o recuperarlo (tramo 3c). El fondo suave y el ícono en el color principal, con su nombre. Lo que borra va con `AppSwipeDelete`,
// en rojo y con pregunta.
class AppSwipeAction extends StatelessWidget {
  const AppSwipeAction({
    super.key,
    required this.id,
    required this.icon,
    required this.label,
    required this.onSwiped,
    required this.child,
  });

  final String id;
  final IconData icon;
  // «Archivar» o «Recuperar»: se ve mientras se desliza (maqueta, cuadros 4 y 6).
  final String label;
  final VoidCallback onSwiped;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onSwiped(),
      background: ColoredBox(
        color: colors.primaryContainer,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpace.l),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppText.link.copyWith(color: colors.onPrimaryContainer)),
                const SizedBox(width: AppSpace.s),
                Icon(icon, color: colors.onPrimaryContainer, size: AppSize.iconXl),
              ],
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}
