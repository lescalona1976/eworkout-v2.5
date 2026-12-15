import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/shell/app_menu_drawer.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_text_fit.dart';
import '../../../design/widgets/app_bottom_bar.dart';
import '../../../design/widgets/app_menu_bar.dart';
import '../../../design/widgets/app_async_view.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_card_tabs.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_pill_chip.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';
import '../../horses/horse_labels.dart';
import '../../horses/widgets/horse_widgets.dart';
import '../workout_labels.dart';
import '../workout_models.dart';
import '../workouts_providers.dart';
import '../widgets/workout_data_tab.dart';
import '../widgets/workout_gallery_tab.dart';
import '../widgets/workout_sheets.dart';
import '../widgets/workout_work_tab.dart';

// Trabajos (maqueta 2.1; navegación v3): el carrusel, un trabajo por página, del más nuevo al más viejo; el más nuevo lleva el
// número más alto («128 de 128»). Arriba, los filtros; en cada página, el caballo, la fecha y compartir, y las pestañas Trabajo,
// Galería y Datos (las de eAuction 2.0). Abajo, Anterior · N de M · Siguiente. Se abre filtrado por un caballo desde su ficha
// (`idHorse`) o en un trabajo dado (`initialId`, la sesión, un aviso).
//
// La cabecera lleva Atrás mientras llega el ☰ de la navegación v3 (paso 3 del plan); el resto ya es el de la maqueta.
class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({super.key, this.idHorse, this.initialId});

  final String? idHorse;
  final String? initialId;

  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> {
  final _pages = PageController();
  // El trabajo a la vista: al cambiar la lista (llega uno nuevo, se borra otro), la página lo sigue por su id.
  String? _currentId;
  final _seen = <String>{};

  @override
  void initState() {
    super.initState();
    _currentId = widget.initialId;
    // Al abrir Trabajos se piden los cambios de los demás, como en la 2.3.1 (`SyncController.pullOnOpen`).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(syncControllerProvider.notifier).pullOnOpen();
    });
    if (widget.idHorse != null) {
      Future.microtask(() => ref.read(workoutFilterProvider.notifier).set(WorkoutFilter(idHorses: {widget.idHorse!})));
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) =>
      _pages.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic);

  // «Nuevo» se limpia al ver el trabajo, como la ficha del caballo.
  void _markSeen(WorkoutItem item) {
    if (!item.isNew || item.blocked || !_seen.add(item.id)) return;
    Future.microtask(() => ref.read(workoutsActionsProvider).markSeen(item.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final workouts = ref.watch(filteredWorkoutsProvider);
    final filter = ref.watch(workoutFilterProvider);
    final list = workouts.value ?? const <WorkoutItem>[];
    var index = _currentId == null ? 0 : list.indexWhere((item) => item.id == _currentId);
    if (index < 0) index = 0;
    // También en el primer cuadro: si la lista ya estaba lista, el PageView todavía no existe y nace en la página 0 (abrir un
    // trabajo viejo por un enlace o un aviso).
    if (list.isNotEmpty && (!_pages.hasClients || _pages.page?.round() != index)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pages.hasClients && _pages.page?.round() != index) _pages.jumpToPage(index);
      });
    }
    if (list.isNotEmpty) _markSeen(list[index]);

    return Scaffold(
      backgroundColor: colors.screen,
      // Navegación v3 (Luis, 8-Dic): ☰ en lugar de Volver; el gesto y el botón de atrás del sistema siguen volviendo.
      drawer: const AppMenuDrawer(current: AppMenuDestination.workouts),
      appBar: AppMenuBar(
        title: l10n.workoutsTitle,
        menuLabel: l10n.menuOpen,
        helpLabel: l10n.workoutsHelp,
        onHelp: () => openHelp(context, HelpTopic.workouts),
      ),
      // Abajo sin reserva: la barra de Anterior y Siguiente la maneja, con su color hasta el borde (Luis, 8-Dic).
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            _FilterBar(filter: filter, all: ref.watch(workoutsProvider).value ?? const []),
            Expanded(
              child: switch (workouts) {
                AsyncValue(hasValue: false) => const Center(child: AppSpinner()),
                _ when list.isEmpty && !filter.isEmpty => AppStateMessage(
                  icon: Icons.filter_list_off_rounded,
                  title: l10n.workoutsEmptyFiltered,
                  onRetry: () => ref.read(workoutFilterProvider.notifier).clear(),
                  actionLabel: l10n.workoutsClearFilters,
                  actionIcon: Icons.filter_alt_off_rounded,
                ),
                _ when list.isEmpty => AppStateMessage(
                  icon: Icons.timer_outlined,
                  title: l10n.workoutsEmpty,
                  body: l10n.workoutsEmptyBody,
                ),
                _ => PageView.builder(
                  controller: _pages,
                  itemCount: list.length,
                  onPageChanged: (page) => setState(() => _currentId = list[page].id),
                  itemBuilder: (context, page) => _WorkoutPage(
                    key: ValueKey(list[page].id),
                    item: list[page],
                    fromHorse: widget.idHorse,
                    all: ref.watch(workoutsProvider).value ?? const [],
                    onJump: (id) => setState(() => _currentId = id),
                  ),
                ),
              },
            ),
            if (list.isNotEmpty)
              _PagerBar(
                number: list.length - index,
                total: list.length,
                onPrevious: index < list.length - 1 ? () => _go(index + 1) : null,
                onNext: index > 0 ? () => _go(index - 1) : null,
                onChronometer: () => context.go(AppRoutes.home),
              ),
          ],
        ),
      ),
    );
  }
}

// «Filtros» y lo que está puesto, cada uno con su ✕ (cuadro 11).
class _FilterBar extends ConsumerWidget {
  const _FilterBar({required this.filter, required this.all});

  final WorkoutFilter filter;
  final List<WorkoutItem> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(workoutFilterProvider.notifier);
    String nameOf(String id) => horseName(
      l10n,
      all.where((item) => item.workout.idHorse == id).map((item) => item.horseName).firstOrNull ?? '',
    );
    final chips = <(String, WorkoutFilter)>[
      for (final id in filter.idHorses) (nameOf(id), filter.copyWith(idHorses: {...filter.idHorses}..remove(id))),
      if (filter.horseless) (l10n.workoutNoHorse, filter.copyWith(horseless: false)),
      if (filter.surface != null) (filter.surface!, filter.copyWith(surface: null)),
      if (filter.band != null)
        (
          switch (filter.band!) {
            DistanceBand.short => l10n.filterShort,
            DistanceBand.middle => l10n.filterMiddle,
            DistanceBand.gates => l10n.filterGates,
          },
          filter.copyWith(band: null),
        ),
      if (filter.window != DateWindow.always)
        (
          l10n.filterDays(switch (filter.window) {
            DateWindow.days7 => 7,
            DateWindow.days30 => 30,
            _ => 90,
          }),
          filter.copyWith(window: DateWindow.always),
        ),
    ];
    // De 38, la altura del botón: con 48 el botón se estiraba y quitaba espacio a los lapsos (Luis, 8-Dic).
    return SizedBox(
      height: AppSize.control,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
        children: [
          AppPillChip(
            icon: Icons.filter_list_rounded,
            label: l10n.workoutsFilters,
            active: !filter.isEmpty,
            onTap: () => showWorkoutFilterSheet(context),
          ),
          for (final (label, without) in chips) ...[
            const SizedBox(width: AppSpace.s),
            AppPillChip(icon: Icons.close_rounded, label: label, active: true, onTap: () => controller.set(without)),
          ],
        ],
      ),
    );
  }
}

class _WorkoutPage extends ConsumerWidget {
  const _WorkoutPage({super.key, required this.item, required this.all, required this.onJump, this.fromHorse});

  final WorkoutItem item;
  // El caballo de cuya ficha se llegó (solo la ficha abre el carrusel con caballo): tocarlo vuelve a ella.
  final String? fromHorse;
  final List<WorkoutItem> all;
  final ValueChanged<String> onJump;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final sessionId = item.workout.sessionId;
    final session = sessionId == null
        ? const <WorkoutItem>[]
        : all.where((other) => other.workout.sessionId == sessionId).toList();
    final name = item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName);
    final showPending = item.quarantined || (item.pending && ref.watch(connectivityProvider).isDown);
    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (context) {
          final tabs = DefaultTabController.of(context);
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, AppSpace.xl),
            children: [
              Row(
                children: [
                  // Tocar el caballo lleva a su ficha, como la 2.3.1 (`workout_carousel_page.dart:1957-2063`; Luis, 9-Dic).
                  _HorseLink(
                    item: item,
                    fromHorse: fromHorse,
                    child: WorkoutHorseAvatar(item: item),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HorseLink(
                          item: item,
                          fromHorse: fromHorse,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: AppWordText(name, style: AppText.title.copyWith(color: colors.ink)),
                              ),
                              if (_HorseLink.opens(item))
                                Icon(Icons.chevron_right_rounded, size: AppSize.iconXl, color: colors.muted),
                            ],
                          ),
                        ),
                        Text(
                          workoutWhen(context, item.date, utcOffset: item.workout.utcOffset),
                          style: AppText.small.copyWith(color: colors.muted),
                        ),
                        if (session.length > 1 || showPending || item.received != null) ...[
                          const SizedBox(height: AppSpace.xs),
                          Wrap(
                            spacing: AppSpace.xs,
                            runSpacing: AppSpace.xs,
                            children: [
                              // Me lo compartieron por enlace: la píldora azul con quién (reglas del 8-Dic; maqueta del 14-Dic).
                              if (item.received case final received?)
                                HorseTag(
                                  icon: Icons.ios_share_rounded,
                                  label: received.sharedBy.isEmpty
                                      ? l10n.workoutReceivedPillNoName
                                      : l10n.workoutReceivedPill(received.sharedBy),
                                  background: colors.sharedContainer,
                                  ink: colors.onSharedContainer,
                                ),
                              if (session.length > 1)
                                GestureDetector(
                                  onTap: () async {
                                    final id = await showSessionSheet(context, item, session);
                                    if (id != null && id != item.id) onJump(id);
                                  },
                                  child: HorseTag(
                                    icon: Icons.groups_outlined,
                                    label: l10n.workoutSession(session.length),
                                    background: colors.primaryContainer,
                                    ink: colors.onPrimaryContainer,
                                  ),
                                ),
                              if (showPending)
                                HorseTag(
                                  icon: item.quarantined ? Icons.error_outline_rounded : Icons.cloud_upload_outlined,
                                  label: l10n.workoutPendingBadge,
                                  background: item.quarantined ? colors.errorContainer : colors.surfaceHigh,
                                  ink: item.quarantined ? colors.error : colors.ink,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (item.canAssign)
                    AppButton(
                      label: l10n.workoutAssign,
                      icon: Icons.link_rounded,
                      size: AppButtonSize.compact,
                      expand: false,
                      onPressed: () => showAssignHorseSheet(context, item),
                    )
                  else if (item.received != null)
                    AppIconButton(
                      icon: Icons.more_horiz_rounded,
                      semanticLabel: l10n.workoutReceivedMenu,
                      onPressed: () => showReceivedWorkoutMenu(context, ref, item),
                    )
                  else if (item.canShare)
                    AppIconButton(
                      icon: Icons.share_outlined,
                      semanticLabel: l10n.workoutShare,
                      onPressed: () => showWorkoutShareSheet(context, item),
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.m),
              AppCardTabs(
                labels: [l10n.workoutTabWork, l10n.workoutTabGallery(item.media.length), l10n.workoutTabData],
                // Las mismas pestañas con ícono de la ficha del caballo (Luis, 9-Dic).
                icons: const [
                  AppKarelisIcon(AppNavIcons.chronometer, size: AppSize.tabIcon),
                  Icon(Icons.photo_library_outlined, size: AppSize.tabIcon),
                  Icon(Icons.fact_check_outlined, size: AppSize.tabIcon),
                ],
              ),
              const SizedBox(height: AppSpace.m),
              // El bloqueado: solo lectura total (cuadro 13).
              if (item.blocked && item.blockedSince != null) ...[
                AppMessage(text: l10n.workoutBlockedSince(shortDate(context, item.blockedSince!))),
                const SizedBox(height: AppSpace.m),
              ],
              ListenableBuilder(
                listenable: tabs,
                builder: (context, _) => switch (tabs.index) {
                  0 => WorkoutWorkTab(item: item),
                  1 => WorkoutGalleryTab(item: item),
                  _ => WorkoutDataTab(item: item, onDeleted: () {}),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// La barra de abajo del carrusel (navegación v3): ‹ Anterior · N de M · Siguiente ›. Anterior va al más viejo. En el más
// reciente, Siguiente cede su lugar a «Cronómetro ⇉» (maqueta v3, cuadro 6). Va en `AppBottomBar`, la caja de las otras barras
// de abajo, pero en una sola fila, compacta (Luis, 8-Dic).
// El caballo de la cabecera, que abre su ficha. Sin caballo, o bloqueado en él, no abre nada: igual que la lista de Caballos
// (`horse_card.dart`) y la 2.3.1. Si el carrusel se abrió desde la ficha de ese caballo, vuelve a ella (atrás).
class _HorseLink extends StatelessWidget {
  const _HorseLink({required this.item, required this.fromHorse, required this.child});

  final WorkoutItem item;
  final String? fromHorse;
  final Widget child;

  static bool opens(WorkoutItem item) => !item.horseless && item.access != null && !item.blocked;

  @override
  Widget build(BuildContext context) {
    if (!opens(item)) return child;
    final id = item.workout.idHorse!;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).workoutOpenHorse(item.horseName),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        onTap: () {
          if (fromHorse == id && context.canPop()) {
            context.pop();
          } else {
            // `go`, no `push`: el carrusel vive fuera de las pestañas y la ficha dentro; apilarla arma dos veces el navegador
            // de las pestañas. Es como llega a la ficha recibir un enlace (`share_receive_screen.dart`).
            context.go(AppRoutes.horseDetail(id));
          }
        },
        child: child,
      ),
    );
  }
}

class _PagerBar extends StatelessWidget {
  const _PagerBar({
    required this.number,
    required this.total,
    required this.onChronometer,
    this.onPrevious,
    this.onNext,
  });

  final int number;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onChronometer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    // En una sola fila, el texto al lado del botón: la barra baja de unos 72 a 46 y los lapsos caben (Luis, 8-Dic).
    Widget label(String text, VoidCallback? onTap) =>
        Text(text, style: AppText.label.copyWith(color: onTap == null ? colors.muted : colors.ink));
    Widget side(IconData icon, String text, VoidCallback? onTap, {required bool leading}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!leading) ...[label(text, onTap), const SizedBox(width: AppSpace.xs)],
        AppIconButton(icon: icon, semanticLabel: text, onPressed: onTap),
        if (leading) ...[const SizedBox(width: AppSpace.xs), label(text, onTap)],
      ],
    );
    // Con la letra grande del teléfono, los textos crecen hasta donde caben los tres: sin tope, la barra tapaba el trabajo.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppSize.pagerTextMaxScale,
      child: AppBottomBar(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.l, vertical: AppSpace.xs),
        child: Row(
          children: [
            side(Icons.chevron_left_rounded, l10n.pagerPrevious, onPrevious, leading: true),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.pagerCount(number, total),
                  maxLines: 1,
                  style: AppText.link.copyWith(color: colors.primary),
                ),
              ),
            ),
            if (onNext == null)
              side(Icons.keyboard_double_arrow_right_rounded, l10n.navChronometer, onChronometer, leading: false)
            else
              side(Icons.chevron_right_rounded, l10n.pagerNext, onNext, leading: false),
          ],
        ),
      ),
    );
  }
}
