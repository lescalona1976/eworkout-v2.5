import 'package:flutter/material.dart';

import '../tokens.dart';

// La caja de las barras de abajo (navegación v3, Luis 8-Dic: «las tres barras de abajo son una sola pieza»): la de pestañas, las
// herramientas del cronómetro y Anterior / Siguiente del carrusel. Mismo fondo, mismas esquinas de arriba, la misma sombra y el
// borde de abajo pegado (`AppInsets.bottomBar`, Luis 8-Dic). Solo cambia lo que llevan dentro.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  // El margen de adentro; abajo se le suma la reserva del teléfono.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.navBar)),
        border: Border(
          top: BorderSide(color: colors.line, width: AppSize.hairline),
        ),
        boxShadow: const [BoxShadow(color: AppPalette.barShadow, blurRadius: 14, offset: Offset(0, -4))],
      ),
      child: Padding(
        padding: padding.copyWith(bottom: padding.bottom + AppInsets.bottomBar(context)),
        child: child,
      ),
    );
  }
}
