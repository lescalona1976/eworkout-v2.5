import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_help_button.dart';
import 'app_logo.dart';
import 'app_menu_button.dart';

// La barra de arriba de las seis pantallas principales (navegación v3, Luis 8-Dic; en todas, 13-Dic): ☰ a la izquierda, el logo y el nombre de la
// pantalla al centro y la ayuda a la derecha. Es la de las pestañas (fondo de tarjeta y esquinas de abajo redondeadas, como
// eAuction), con el ☰ en lugar de Volver. El ☰ abre el `drawer` del `Scaffold` que la lleva.
class AppMenuBar extends StatelessWidget implements PreferredSizeWidget {
  const AppMenuBar({
    super.key,
    required this.title,
    required this.menuLabel,
    required this.helpLabel,
    required this.onHelp,
    this.menuEnabled = true,
    this.beforeMenu,
    this.action,
  });

  final String title;
  final String menuLabel;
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
    return AppBar(
      backgroundColor: colors.card,
      surfaceTintColor: colors.card,
      automaticallyImplyLeading: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.bar))),
      centerTitle: true,
      leadingWidth: AppSize.control + AppSpace.l + AppSpace.xs,
      leading: Padding(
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
          const AppHeaderLogo(),
          const SizedBox(width: AppSpace.s),
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppText.barTitle.copyWith(color: colors.ink),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (action case final action?) ...[action, const SizedBox(width: AppSpace.s)],
        AppHelpButton(semanticLabel: helpLabel, onPressed: onHelp),
        const SizedBox(width: AppSpace.l),
      ],
    );
  }
}
