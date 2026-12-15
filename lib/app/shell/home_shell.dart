import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/sync/sync_controller.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../features/notifications/notifications_providers.dart';
import '../../l10n/app_localizations.dart';

// Las cinco pestañas de la 2.3.1 (doc 01, 7-Dic), con los íconos de Karelis. Cada una conserva su estado al ir y volver. En el
// cronómetro no se ve la barra (navegación v3, Luis 8-Dic): allí van sus herramientas y se llega a las demás por el ☰.
abstract final class HomeTab {
  static const chronometer = 0;
  static const horses = 1;
  static const trends = 2;
  static const calendar = 3;
  static const more = 4;
}

// Más lleva el número de notificaciones sin leer (tramo 3c), que se recuenta al volver la app al frente, como eAuction.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late final _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(unreadNotificationsProvider));

  StatefulNavigationShell get shell => widget.shell;
  late int _tab = widget.shell.currentIndex;

  @override
  void initState() {
    super.initState();
    // Se crea al empezar: `late` solo lo haría al primer uso.
    _lifecycle;
  }

  // Al entrar a Caballos o Calendario, por la barra, el ☰ o un enlace, se piden los cambios de los demás (la 2.3.1). Después del
  // cuadro: la vuelta cambia el estado de la sincronía y no se puede durante la construcción.
  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final tab = shell.currentIndex;
    if (tab == _tab) return;
    _tab = tab;
    if (tab == HomeTab.horses || tab == HomeTab.calendar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(syncControllerProvider.notifier).pullOnOpen();
      });
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  // Tocar la pestaña en la que ya se está la devuelve a su inicio, como en eAuction.
  void _go(int tab) => shell.goBranch(tab, initialLocation: tab == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unread = ref.watch(unreadNotificationsProvider).value;
    return Scaffold(
      backgroundColor: context.colors.screen,
      body: shell,
      bottomNavigationBar: shell.currentIndex == HomeTab.chronometer
          ? null
          : AppNavBar(
              selectedIndex: shell.currentIndex,
              onTap: _go,
              items: [
                AppNavItem(image: AppNavIcons.chronometer, label: l10n.navChronometer),
                AppNavItem(image: AppNavIcons.horse, label: l10n.navHorses),
                AppNavItem(image: AppNavIcons.trends, label: l10n.navTrends),
                AppNavItem(image: AppNavIcons.calendar, label: l10n.navCalendar),
                AppNavItem(image: AppNavIcons.more, label: l10n.navMore, notice: unreadBadgeText(unread)),
              ],
            ),
    );
  }
}
