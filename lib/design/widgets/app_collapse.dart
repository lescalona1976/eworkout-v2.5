import 'package:flutter/material.dart';

import '../tokens.dart';

// Muestra u oculta su contenido plegándolo hacia abajo, con animación: el `AppCollapse` de eAuction 2.0, con la duración en los
// tokens. Lo usa «Más datos» del formulario del caballo (peso y alzada, cerrado al abrir; 360, 4.4).
class AppCollapse extends StatelessWidget {
  const AppCollapse({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedAlign(
      duration: AppDuration.collapse,
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      heightFactor: visible ? 1 : 0,
      // Plegado, no se recorre con el lector de pantalla ni recibe toques.
      child: IgnorePointer(
        ignoring: !visible,
        child: ExcludeSemantics(excluding: !visible, child: child),
      ),
    ),
  );
}
