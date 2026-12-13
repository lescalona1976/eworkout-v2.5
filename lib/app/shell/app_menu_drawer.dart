import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/session_controller.dart';
import '../../core/session/session_models.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_avatar.dart';
import '../../design/widgets/app_logo.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_text_fit.dart';
import '../../features/photos/photo_actions.dart';
import '../../l10n/app_localizations.dart';
import '../config.dart';
import '../router.dart';

// Los destinos del menú lateral, en el orden de la maqueta de navegación v3 (cuadro 4).
enum AppMenuDestination { chronometer, workouts, horses, trends, calendar, more }

// El menú lateral de Cronómetro y Trabajos (navegación v3, Luis 8-Dic; confirmado el 13-Dic), con el dibujo de la propuesta A de la maqueta del
// menú (Luis, 9-Dic): una portada dorada con la marca completa y tu perfil; los destinos en dos grupos, cada uno con una línea que
// dice para qué sirve, y el actual en la pastilla crema; la versión al pie. «Notificaciones» y el número de avisos llegan con su
// tramo.
class AppMenuDrawer extends ConsumerWidget {
  const AppMenuDrawer({super.key, required this.current});

  final AppMenuDestination current;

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
    Widget row(AppMenuDestination destination) => _DestinationRow(
      destination: destination,
      selected: destination == current,
      onTap: destination == current ? () => Navigator.of(context).pop() : () => _open(context, destination),
    );
    return Drawer(
      width: AppSize.drawerWidth,
      backgroundColor: colors.screen,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(AppRadius.drawer)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Cover(
            user: ref.watch(sessionProvider).user,
            photoUrl: watchAvatar(ref, ref.watch(sessionProvider).user).url,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.ms, AppSpace.s, AppSpace.ms, AppSpace.s),
              children: [
                _SectionTitle(l10n.menuSectionTiming),
                row(AppMenuDestination.chronometer),
                row(AppMenuDestination.workouts),
                _SectionTitle(l10n.menuSectionStable),
                row(AppMenuDestination.horses),
                row(AppMenuDestination.trends),
                row(AppMenuDestination.calendar),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.sm),
                  child: Divider(height: AppSpace.hair, thickness: AppSpace.hair, color: colors.line),
                ),
                row(AppMenuDestination.more),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, AppSpace.l),
              child: Text(
                l10n.aboutVersion(AppConfig.versionLabel),
                style: AppText.label.copyWith(color: colors.muted, fontWeight: FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// La portada: el degradado crema, el logo con EQUITIME CHRONOMETER, Cerrar y tu perfil en su tarjeta.
class _Cover extends StatelessWidget {
  const _Cover({required this.user, required this.photoUrl});

  final AuthUser? user;
  // La que espera en el teléfono, si hay (la cola de archivos).
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final name = '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.surfaceLow],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, AppSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const AppHeaderLogo(
                    size: AppSize.drawerLogo,
                    glyph: AppSize.drawerLogoGlyph,
                    radius: AppRadius.field,
                  ),
                  const SizedBox(width: AppSpace.ms),
                  Expanded(
                    child: Semantics(
                      label: 'Equitime Chronometer',
                      excludeSemantics: true,
                      // La marca va en un renglón cada línea: si no cabe, se achica entera.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.menuBrand, style: AppText.brandWord.copyWith(color: colors.ink)),
                            Text(l10n.menuBrandLine, style: AppText.brandLine.copyWith(color: colors.primary)),
                          ],
                        ),
                      ),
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
              const SizedBox(height: AppSpace.ml),
              Material(
                color: colors.card,
                elevation: 1,
                shadowColor: AppPalette.shadow,
                borderRadius: BorderRadius.circular(AppRadius.tile),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    final router = GoRouter.of(context);
                    Navigator.of(context).pop();
                    router.go(AppRoutes.moreProfile);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.ms),
                    child: Row(
                      children: [
                        AppAvatar(
                          photoUrl: photoUrl,
                          initials: initialsOf(user?.firstName, user?.lastName),
                          size: AppSize.avatarCard,
                        ),
                        const SizedBox(width: AppSpace.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppWordText(
                                name,
                                maxLines: hasLargeText(context) ? 3 : 1,
                                style: AppText.button.copyWith(color: colors.ink),
                              ),
                              Row(
                                children: [
                                  Flexible(
                                    child: AppWordText(
                                      l10n.menuViewProfile,
                                      style: AppText.link.copyWith(color: colors.primary),
                                    ),
                                  ),
                                  Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.primary),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.m, AppSpace.ms, AppSpace.m, AppSpace.xs),
    child: Semantics(
      header: true,
      child: Text(text.toUpperCase(), style: AppText.overline.copyWith(color: context.colors.muted)),
    ),
  );
}

// Un destino: su ícono de Karelis sin cajita (Trabajos, el reloj con flecha de la maqueta), el nombre y para qué sirve. El actual
// va en la pastilla crema con un punto.
class _DestinationRow extends StatelessWidget {
  const _DestinationRow({required this.destination, required this.selected, required this.onTap});

  final AppMenuDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final (image, label, hint) = switch (destination) {
      AppMenuDestination.chronometer => (AppNavIcons.chronometer, l10n.navChronometer, l10n.menuHintChronometer),
      AppMenuDestination.workouts => (null, l10n.workoutsTitle, l10n.menuHintWorkouts),
      AppMenuDestination.horses => (AppNavIcons.horse, l10n.navHorses, l10n.menuHintHorses),
      AppMenuDestination.trends => (AppNavIcons.trends, l10n.navTrends, l10n.menuHintTrends),
      AppMenuDestination.calendar => (AppNavIcons.calendar, l10n.navCalendar, l10n.menuHintCalendar),
      AppMenuDestination.more => (AppNavIcons.more, l10n.navMore, l10n.menuHintMore),
    };
    final ink = selected ? colors.onPrimaryContainer : colors.ink;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.primaryContainer : colors.screen,
        borderRadius: BorderRadius.circular(AppRadius.drawerRow),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.drawerRow),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.sm),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: AppSize.drawerKarelis,
                    child: image == null
                        ? Icon(Icons.history_rounded, color: colors.primary, size: AppSize.iconXl)
                        : AppKarelisIcon(image, size: AppSize.drawerKarelis),
                  ),
                  const SizedBox(width: AppSpace.ml),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppWordText(
                          label,
                          style: AppText.button.copyWith(
                            color: ink,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                        AppWordText(
                          hint,
                          style: AppText.label.copyWith(
                            color: selected ? colors.onPrimaryContainer : colors.muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    Container(
                      width: AppSize.newDot,
                      height: AppSize.newDot,
                      decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
