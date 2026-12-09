import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/shell/placeholder_screen.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../l10n/app_localizations.dart';

// Provisional: el cronómetro a pantalla completa, fuera de la barra de abajo. Si el cronómetro vive aquí o en la primera
// pestaña sigue abierto (maqueta de la entrega 2, pregunta 2); se construye con su tramo.
class ChronometerScreen extends StatelessWidget {
  const ChronometerScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(title: AppLocalizations.of(context).chronometerTitle);
}

// Provisional: la primera pestaña mientras llega el cronómetro. Lleva la entrada a Trabajos, que en la navegación v3 es la
// primera herramienta de abajo del cronómetro («⇇ Trabajos»).
class ChronometerHomeScreen extends StatelessWidget {
  const ChronometerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.screen,
      appBar: AppBar(title: Text(l10n.navChronometer)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: AppButton(
            label: l10n.workoutsOpen,
            icon: Icons.keyboard_double_arrow_left_rounded,
            expand: false,
            onPressed: () => context.push(AppRoutes.workouts),
          ),
        ),
      ),
    );
  }
}
