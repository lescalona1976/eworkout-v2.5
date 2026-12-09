import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/shell/app_menu_drawer.dart';
import '../../app/shell/placeholder_screen.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_menu_bar.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../help/help_sheet.dart';

// Provisional: el cronómetro a pantalla completa, fuera de la barra de abajo. Si el cronómetro vive aquí o en la primera
// pestaña sigue abierto (maqueta de la entrega 2, pregunta 2); se construye con su tramo.
class ChronometerScreen extends StatelessWidget {
  const ChronometerScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(title: AppLocalizations.of(context).chronometerTitle);
}

// La primera pestaña con la navegación v3 (maqueta v3, cuadro 3): sin la barra de pestañas; arriba, ☰, el logo con
// «Cronómetro» y la ayuda; abajo, las herramientas en la misma caja que las pestañas. «⇇ Trabajos» abre el más reciente y
// Ajustes, las preferencias del cronómetro. Cámara, Nota y Comentario llegan con el cronómetro, como su cuerpo.
class ChronometerHomeScreen extends StatelessWidget {
  const ChronometerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    void soon() => showAppToast(context, l10n.chronometerToolSoon, icon: Icons.info_outline_rounded);
    final tools = <(AppNavItem, VoidCallback)>[
      (
        AppNavItem(icon: Icons.keyboard_double_arrow_left_rounded, label: l10n.workoutsOpen, emphasized: true),
        () => context.push(AppRoutes.workouts),
      ),
      (AppNavItem(icon: Icons.photo_camera_outlined, label: l10n.chronometerToolCamera), soon),
      (AppNavItem(icon: Icons.mic_none_rounded, label: l10n.chronometerToolNote), soon),
      (AppNavItem(icon: Icons.chat_bubble_outline_rounded, label: l10n.chronometerToolComment), soon),
      (
        AppNavItem(icon: Icons.settings_outlined, label: l10n.chronometerToolSettings),
        () => context.push(AppRoutes.chronometerSettings),
      ),
    ];
    return Scaffold(
      backgroundColor: colors.screen,
      drawer: const AppMenuDrawer(current: AppMenuDestination.chronometer),
      appBar: AppMenuBar(
        title: l10n.navChronometer,
        menuLabel: l10n.menuOpen,
        helpLabel: l10n.help,
        onHelp: () => showHelpSheet(context, l10n.helpChronometer),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Icon(Icons.timer_outlined, size: AppSize.emptyIcon, color: colors.muted),
        ),
      ),
      bottomNavigationBar: AppNavBar(items: [for (final (item, _) in tools) item], onTap: (index) => tools[index].$2()),
    );
  }
}
