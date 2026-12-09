import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/profile_photo.dart';
import '../../core/session/session_controller.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_avatar.dart';
import '../../design/widgets/app_logo.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../l10n/app_localizations.dart';
import '../router.dart';

// Los destinos del menú lateral, en el orden de la maqueta de navegación v3 (cuadro 4).
enum AppMenuDestination { chronometer, workouts, horses, trends, calendar, more }

// El menú lateral del cronómetro y de Trabajos (navegación v3, Luis 8-Dic): el logo y la pantalla actual, tu perfil y los
// destinos, con el actual marcado «Aquí». «Notificaciones» y el número de avisos llegan con su tramo.
class AppMenuDrawer extends ConsumerWidget {
  const AppMenuDrawer({super.key, required this.current});

  final AppMenuDestination current;

  static String _label(AppLocalizations l10n, AppMenuDestination destination) => switch (destination) {
    AppMenuDestination.chronometer => l10n.navChronometer,
    AppMenuDestination.workouts => l10n.workoutsTitle,
    AppMenuDestination.horses => l10n.navHorses,
    AppMenuDestination.trends => l10n.navTrends,
    AppMenuDestination.calendar => l10n.navCalendar,
    AppMenuDestination.more => l10n.navMore,
  };

  // Trabajos va encima de lo que haya (es la pantalla del carrusel, fuera de las pestañas); los demás son pestañas.
  static void _open(BuildContext context, AppMenuDestination destination) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    switch (destination) {
      case AppMenuDestination.chronometer:
        router.go(AppRoutes.home);
      case AppMenuDestination.workouts:
        router.push(AppRoutes.workouts);
      case AppMenuDestination.horses:
        router.go(AppRoutes.horses);
      case AppMenuDestination.trends:
        router.go(AppRoutes.trends);
      case AppMenuDestination.calendar:
        router.go(AppRoutes.calendar);
      case AppMenuDestination.more:
        router.go(AppRoutes.more);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final user = ref.watch(sessionProvider).user;
    return Drawer(
      width: AppSize.drawerWidth,
      backgroundColor: colors.screen,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(AppRadius.drawer)),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.m),
          children: [
            Row(
              children: [
                const AppHeaderLogo(),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.menuBrand, style: AppText.title.copyWith(color: colors.ink)),
                      Text(_label(l10n, current), style: AppText.small.copyWith(color: colors.muted)),
                    ],
                  ),
                ),
                SizedBox.square(
                  dimension: AppSize.control,
                  child: IconButton.outlined(
                    tooltip: l10n.close,
                    padding: EdgeInsets.zero,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.card,
                      foregroundColor: colors.ink,
                      side: BorderSide(color: colors.line, width: AppSize.borderWidth),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.buttonCompact)),
                    ),
                    icon: const Icon(Icons.close_rounded, size: AppSize.iconXl),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.m),
            _Group(
              children: [
                _Row(
                  leading: AppAvatar(
                    photoUrl: profilePhotoUrl(user?.profileMedia),
                    initials: initialsOf(user?.firstName, user?.lastName),
                    size: AppSize.control,
                  ),
                  title: '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim(),
                  subtitle: l10n.menuViewProfile,
                  trailing: Icon(Icons.chevron_right_rounded, color: colors.muted, size: AppSize.iconXl),
                  onTap: () {
                    final router = GoRouter.of(context);
                    Navigator.of(context).pop();
                    router.go(AppRoutes.moreProfile);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s),
            _Group(
              children: [
                for (final destination in AppMenuDestination.values)
                  _Row(
                    selected: destination == current,
                    leading: _DestinationIcon(destination),
                    title: _label(l10n, destination),
                    trailing: destination == current
                        ? Text(l10n.menuHere, style: AppText.navLabel.copyWith(color: colors.primary))
                        : null,
                    onTap: destination == current
                        ? () => Navigator.of(context).pop()
                        : () => _open(context, destination),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// El ícono de un destino en su recuadro: los de Karelis para las pestañas; Trabajos, el reloj con flecha de la maqueta.
class _DestinationIcon extends StatelessWidget {
  const _DestinationIcon(this.destination);

  final AppMenuDestination destination;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = switch (destination) {
      AppMenuDestination.chronometer => AppNavIcons.chronometer,
      AppMenuDestination.horses => AppNavIcons.horse,
      AppMenuDestination.trends => AppNavIcons.trends,
      AppMenuDestination.calendar => AppNavIcons.calendar,
      AppMenuDestination.more => AppNavIcons.more,
      AppMenuDestination.workouts => null,
    };
    return Container(
      width: AppSize.drawerRowIcon,
      height: AppSize.drawerRowIcon,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.surfaceMid, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: image == null
          ? Icon(Icons.history_rounded, color: colors.primary, size: AppSize.iconSmall)
          : AppKarelisIcon(image, size: AppSize.drawerKarelis),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        side: BorderSide(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Divider(height: AppSpace.hair, thickness: AppSpace.hair, color: colors.surfaceMid),
            child,
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.leading,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.selected = false,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? colors.primaryContainer : colors.card,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.ms, vertical: AppSpace.s),
            child: Row(
              children: [
                leading,
                const SizedBox(width: AppSpace.ms),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.label.copyWith(color: colors.ink)),
                      if (subtitle != null) Text(subtitle, style: AppText.small.copyWith(color: colors.muted)),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
