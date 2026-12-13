import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_text_fit.dart';

// Los dos botones de un pie: la secundaria a la izquierda y la acción a la derecha, a medias. Con la letra grande del teléfono no
// caben lado a lado sin achicar su texto: van uno sobre otro, a lo ancho, con la acción arriba, como `showAppDialog`.
class AppButtonPair extends StatelessWidget {
  const AppButtonPair({super.key, required this.secondary, required this.primary, this.gap = AppSpace.m});

  final Widget secondary;
  final Widget primary;
  final double gap;

  @override
  Widget build(BuildContext context) => hasLargeText(context)
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            primary,
            const SizedBox(height: AppSpace.s),
            secondary,
          ],
        )
      : Row(
          children: [
            Expanded(child: secondary),
            SizedBox(width: gap),
            Expanded(child: primary),
          ],
        );
}
