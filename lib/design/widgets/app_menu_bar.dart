import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_help_button.dart';
import 'app_logo.dart';
import 'app_menu_button.dart';

// La barra de arriba de las seis pantallas principales: el logo y el nombre de la pantalla a la izquierda, y la acción y la ayuda a
// la derecha (maqueta de la cabecera, entrega 2, Luis 13-Dic; centrado, el nombre se cortaba en Caballos y Calendario). El ☰ va
// primero y solo en Cronómetro y Trabajos, que no llevan la barra de abajo: abre el `drawer` del `Scaffold` que la lleva. El fondo
// de tarjeta y las esquinas de abajo redondeadas son los de las pestañas, como eAuction.
class AppMenuBar extends StatelessWidget implements PreferredSizeWidget {
  const AppMenuBar({
    super.key,
    required this.title,
    this.menuLabel,
    required this.helpLabel,
    required this.onHelp,
    this.menuEnabled = true,
    this.beforeMenu,
    this.action,
  });

  final String title;
  // Sin él, la pantalla no lleva ☰.
  final String? menuLabel;
  final String helpLabel;
  final VoidCallback onHelp;
  // Apagado con el trabajo corriendo (navegación v3).
  final bool menuEnabled;
  // Antes de abrir el menú: el cronómetro pregunta si guardar los lapsos (maqueta del cronómetro, cuadro 7). Si devuelve
  // false, el menú no se abre.
  final Future<bool> Function()? beforeMenu;
  // La acción de la pantalla, antes de la ayuda: «Agendar» en el Calendario (fase 6, entrega 2, cuadro 1).
  final Widget? action;

  Future<void> _openMenu(BuildContext context) async {
    final ask = beforeMenu;
    if (ask != null && !await ask()) return;
    if (context.mounted) Scaffold.of(context).openDrawer();
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final menuLabel = this.menuLabel;
    return AppBar(
      backgroundColor: colors.card,
      surfaceTintColor: colors.card,
      automaticallyImplyLeading: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.bar))),
      centerTitle: false,
      titleSpacing: AppSpace.s,
      leadingWidth: AppSize.control + AppSpace.l,
      leading: menuLabel == null
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpace.l),
              child: Center(
                child: Builder(
                  builder: (context) =>
                      AppMenuButton(semanticLabel: menuLabel, onPressed: menuEnabled ? () => _openMenu(context) : null),
                ),
              ),
            ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Sin el ☰, el logo empieza en el margen de la pantalla.
          if (menuLabel == null) const SizedBox(width: AppSpace.l - AppSpace.s),
          const AppHeaderLogo(),
          const SizedBox(width: AppSpace.s),
          Flexible(
            child: Semantics(
              header: true,
              // Con la letra grande del teléfono se achica lo justo: nunca se corta.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(title, maxLines: 1, style: AppText.barTitle.copyWith(color: colors.ink)),
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (action case final action?) ...[
          MediaQuery.withClampedTextScaling(maxScaleFactor: AppSize.barTextMaxScale, child: action),
          const SizedBox(width: AppSpace.s),
        ],
        AppHelpButton(semanticLabel: helpLabel, onPressed: onHelp),
        const SizedBox(width: AppSpace.l),
      ],
    );
  }
}
