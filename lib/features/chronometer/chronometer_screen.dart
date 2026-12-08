import 'package:flutter/material.dart';

import '../../app/shell/placeholder_screen.dart';
import '../../l10n/app_localizations.dart';

// Provisional: el cronómetro a pantalla completa, fuera de la barra de abajo. Si el cronómetro vive aquí o en la primera
// pestaña sigue abierto (maqueta de la entrega 2, pregunta 2); se construye con su tramo.
class ChronometerScreen extends StatelessWidget {
  const ChronometerScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(title: AppLocalizations.of(context).chronometerTitle);
}
