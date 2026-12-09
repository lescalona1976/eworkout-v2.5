import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/router.dart';
import '../../app/shell/app_menu_drawer.dart';
import '../../app/shell/placeholder_screen.dart';
import '../../design/tokens.dart';
import '../../design/track_tokens.dart';
import '../../design/widgets/app_menu_bar.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_pick_chip.dart';
import '../../design/widgets/app_swatch.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../help/help_models.dart';
import '../help/help_viewer.dart';
import '../horses/horse_labels.dart';
import '../horses/horse_models.dart';
import '../horses/horses_providers.dart';
import '../horses/widgets/horse_widgets.dart';
import '../more/chronometer_preferences.dart';
import '../workouts/widgets/workout_sheets.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workouts_providers.dart';
import 'chrono_format.dart';
import 'chronometer_controller.dart';
import 'track/horse_coat.dart';
import 'track/track_model.dart';
import 'track/track_view.dart';
import 'widgets/chrono_sheets.dart';
import 'widgets/gesture_strip.dart';
import 'widgets/laps_table.dart';

// Provisional: el cronómetro a pantalla completa, fuera de la barra de abajo. Si el cronómetro vive aquí o en la primera
// pestaña sigue abierto (maqueta de la entrega 2, pregunta 2); se construye con su tramo.
class ChronometerScreen extends StatelessWidget {
  const ChronometerScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(title: AppLocalizations.of(context).chronometerTitle);
}

// La primera pestaña: el cronómetro (fase 1, paso 2; doc 01, 9-Dic; maqueta del cronómetro, entregas 1 y 2). Arriba, la
// cabecera v3 (☰, logo y título, ayuda); abajo, las herramientas en la caja de las pestañas («⇇ Trabajos», Cámara, Nota,
// Comentario y Ajustes). En medio, la pantalla de eAuction 2.0 con las reglas de la 2.3.1:
// - los botones de arriba (superficie y color del trazado), la pista con el caballo, la salida, el reloj con sus quintos,
//   la tabla B y la franja de las manitos;
// - los gestos en toda la pantalla: tocar arranca o marca el lapso; deslizar arriba marca el último y detiene; deslizar
//   abajo guarda lo detenido. Antes de arrancar, tocar la pista mueve la salida;
// - mientras corre se apagan ☰, «Trabajos», Ajustes, Comentario y los botones de arriba (doc 01, 9-Dic, punto 4).
// La superficie y el color se eligen para este trabajo y ya no cambian la preferencia (la 2.3.1 sí la cambiaba: N10).
// Guardar (paso 3): en el teléfono, un trabajo por caballo con la misma sesión, y sube solo. Si se tomaron menos lapsos de
// los que pide la salida, antes se confirma la distancia. Después queda limpio, con los mismos caballos, superficie, color y
// salida, y el aviso «Trabajo guardado» con «Ver». Salir y retomar llegan en el paso 4.
/// El reloj del cronómetro: en la app, un `Stopwatch`; las pruebas lo cambian por uno falso.
final chronoClockProvider = Provider<ChronoClock Function()>((ref) => StopwatchClock.new);

class ChronometerHomeScreen extends ConsumerStatefulWidget {
  const ChronometerHomeScreen({super.key});

  @override
  ConsumerState<ChronometerHomeScreen> createState() => _ChronometerHomeScreenState();
}

class _ChronometerHomeScreenState extends ConsumerState<ChronometerHomeScreen> with SingleTickerProviderStateMixin {
  // Los umbrales del deslizamiento, los de la 2.3.1 (CP:1269-1271): arriba más rápido que 300, abajo que 200.
  static const _swipeUpVelocity = -300.0;
  static const _swipeDownVelocity = 200.0;

  late ChronometerController _chrono = _newChrono(TrackStart.initial);
  // Mientras corre, se repinta en cada cuadro: el reloj y el caballo que avanza por el furlong.
  late final Ticker _ticker = createTicker((_) => setState(() {}));
  late WorkoutSurface _surface;
  late int _raceColor;
  // Los caballos del trabajo, en el orden en que se marcaron: el primero pinta el caballo de la pista.
  List<String> _horses = const [];
  bool _saving = false;

  ChronometerPreferences get _prefs => ref.read(chronometerPreferencesProvider);

  @override
  void initState() {
    super.initState();
    final prefs = _prefs;
    _surface = prefs.workoutSurface;
    _raceColor = prefs.workoutColor;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _chrono
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  ChronometerController _newChrono(TrackStart start) =>
      ChronometerController(start: start, clock: ref.read(chronoClockProvider)())..addListener(_changed);

  // Un gesto: lo hace el controlador, y aquí arranca o para el repintado.
  void _act(ChronometerEvent? Function() action) {
    final event = action();
    switch (event) {
      case ChronometerEvent.started:
        unawaited(_ticker.start());
      case ChronometerEvent.stopped:
        _ticker.stop();
      case ChronometerEvent.finished:
        _ticker.stop();
        unawaited(_save());
      case ChronometerEvent.lap || null:
        break;
    }
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < _swipeUpVelocity) _act(() => _chrono.swipeUp(autosave: _prefs.isSaveOnStop));
    if (velocity > _swipeDownVelocity) _act(_chrono.swipeDown);
  }

  // Los botones de arriba se usan antes de arrancar y detenido, hasta guardar.
  bool get _canPick => _chrono.phase == ChronometerPhase.ready || _chrono.phase == ChronometerPhase.stopped;

  Future<void> _pickSurface() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showWorkoutOptionSheet(
      context,
      title: l10n.chronoPickSurfaceTitle,
      icon: Icons.landscape_outlined,
      options: [for (final surface in WorkoutSurface.values) (surface.code, _surfaceName(l10n, surface))],
      current: _surface.code,
    );
    if (picked != null && mounted) setState(() => _surface = WorkoutSurface.parse(picked));
  }

  Future<void> _pickColor() async {
    final picked = await showWorkoutColorSheet(context, current: _raceColor);
    if (picked != null && mounted) setState(() => _raceColor = picked);
  }

  Future<void> _pickHorses() async {
    final picked = await showChronoHorsesSheet(context, selected: _horses);
    if (picked != null && mounted) setState(() => _horses = picked);
  }

  // Guarda lo terminado: confirma la distancia si hace falta, crea un trabajo por caballo (o uno sin caballo) y deja el
  // cronómetro limpio. El guardado es local: no falla por falta de red; la cola lo sube.
  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    try {
      final chrono = _chrono;
      final start = chrono.start;
      final startedAt = chrono.startedAt;
      if (startedAt == null || chrono.laps == 0) return;
      int? actual;
      if (chrono.needsDistance) {
        actual = await showChronoDistanceSheet(context, laps: chrono.laps, expected: start.expectedFurlongs);
        if (!mounted) return;
      }
      // Solo los que sigo pudiendo cronometrar: si a uno lo borraron o me quitaron el acceso mientras corría, no se le guarda.
      final allowed = {
        for (final horse in ref.read(horsesProvider).value ?? const <HorseItem>[])
          if (horse.level.canTrain) horse.id,
      };
      final horses = [
        for (final id in _horses)
          if (allowed.contains(id)) id,
      ];
      final ids = await ref
          .read(workoutsActionsProvider)
          .createTimed(
            startedAt: startedAt,
            lapTotalsMs: chrono.totals,
            horses: horses,
            fields: {
              'surface': _surface.code,
              'distance': start.distance,
              'workoutType': 'Breezing',
              'trackCondition': 'good',
              'customColor': '$_raceColor',
              'isCalendar': 0,
              if (horses.length > 1) 'sessionId': const Uuid().v4(),
              'actualDistanceFurlongs': ?actual,
            },
          );
      if (!mounted) return;
      setState(() {
        _chrono.removeListener(_changed);
        _chrono.dispose();
        _chrono = _newChrono(start);
      });
      final l10n = AppLocalizations.of(context);
      showAppToast(
        context,
        l10n.chronoWorkoutSaved(ids.length),
        actionLabel: l10n.chronoView,
        onAction: () => context.push(AppRoutes.workoutsOf(id: ids.first)),
      );
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final prefs = ref.watch(chronometerPreferencesProvider);
    final chrono = _chrono;
    final running = chrono.isRunning;
    final allHorses = ref.watch(horsesProvider).value ?? const <HorseItem>[];
    final picked = [for (final id in _horses) ?allHorses.where((horse) => horse.id == id).firstOrNull];
    final first = picked.firstOrNull;
    void soon() => showAppToast(context, l10n.chronometerToolSoon, icon: Icons.info_outline_rounded);
    final tools = <(AppNavItem, VoidCallback)>[
      (
        AppNavItem(
          icon: Icons.keyboard_double_arrow_left_rounded,
          label: l10n.workoutsOpen,
          emphasized: true,
          enabled: !running,
        ),
        () => context.push(AppRoutes.workouts),
      ),
      (AppNavItem(icon: Icons.photo_camera_outlined, label: l10n.chronometerToolCamera), soon),
      (AppNavItem(icon: Icons.mic_none_rounded, label: l10n.chronometerToolNote), soon),
      (
        AppNavItem(icon: Icons.chat_bubble_outline_rounded, label: l10n.chronometerToolComment, enabled: !running),
        soon,
      ),
      (
        AppNavItem(icon: Icons.settings_outlined, label: l10n.chronometerToolSettings, enabled: !running),
        () => context.push(AppRoutes.chronometerSettings),
      ),
    ];
    return Scaffold(
      backgroundColor: colors.screen,
      drawer: const AppMenuDrawer(current: AppMenuDestination.chronometer),
      // Corriendo, el menú no se abre deslizando desde el borde: ese gesto sería un lapso perdido.
      drawerEnableOpenDragGesture: !running,
      appBar: AppMenuBar(
        title: l10n.navChronometer,
        menuLabel: l10n.menuOpen,
        helpLabel: l10n.help,
        onHelp: () => openHelp(context, HelpTopic.chronometer),
        menuEnabled: !running,
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _act(chrono.tap),
        onVerticalDragEnd: _onVerticalDragEnd,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, AppSpace.s),
              // Los 8 lapsos se ven sin desplazar (eAuction, Luis, 13-Nov): la pista toma a lo sumo el 30 % del alto, y el
              // reloj con la tabla se encoge en proporción si en un teléfono chico no cabe.
              child: LayoutBuilder(
                builder: (context, constraints) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpace.s,
                      runSpacing: AppSpace.xs,
                      children: [
                        AppPickChip(
                          leading: first == null
                              ? Image.asset(AppNavIcons.horse, width: AppSize.iconM, height: AppSize.iconM)
                              : HorseAvatar(item: first, size: AppSize.iconM),
                          label: first == null
                              ? l10n.workoutNoHorse
                              : [horseName(l10n, first.name), if (picked.length > 1) '+${picked.length - 1}'].join(' '),
                          onTap: _canPick ? _pickHorses : null,
                        ),
                        AppPickChip(
                          leading: Icon(Icons.landscape_outlined, size: AppSize.iconM, color: colors.primary),
                          label: _surfaceName(l10n, _surface),
                          onTap: _canPick ? _pickSurface : null,
                        ),
                        AppPickChip(
                          leading: AppSwatch(color: AppChronometerPalette.fromArgb(_raceColor), size: AppSize.iconM),
                          label: l10n.chronoTraceLabel,
                          onTap: _canPick ? _pickColor : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.30),
                      child: TrackView(
                        start: chrono.start,
                        laps: chrono.laps,
                        progress: chrono.progress,
                        running: running,
                        coat: HorseCoat.fromCoat(first?.coat ?? prefs.unassignedHorseColor),
                        surface: trackSurface(_surface.code),
                        raceColor: AppChronometerPalette.fromArgb(_raceColor),
                        onStartTap: chrono.canChangeStart ? chrono.nextStart : null,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    _StartLine(chrono: chrono),
                    const SizedBox(height: AppSpace.s),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Clock(chrono: chrono),
                              const SizedBox(height: AppSpace.s),
                              LapsTable(rows: chrono.rows, prefs: prefs, highlightNewest: running),
                            ],
                          ),
                        ),
                      ),
                    ),
                    GestureStrip(phase: chrono.phase, isFull: chrono.isFull, autosave: prefs.isSaveOnStop),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppNavBar(items: [for (final (item, _) in tools) item], onTap: (index) => tools[index].$2()),
    );
  }
}

String _surfaceName(AppLocalizations l10n, WorkoutSurface surface) => switch (surface) {
  WorkoutSurface.dirt => l10n.surfaceDirt,
  WorkoutSurface.turf => l10n.surfaceTurf,
  WorkoutSurface.artificial => l10n.surfaceArtificial,
};

/// La salida y lo que falta para la raya: «Salida: 5F · 5 lapsos hasta la raya», y a la derecha «hasta 8 lapsos». Antes de
/// arrancar, debajo, cómo moverla.
class _StartLine extends StatelessWidget {
  const _StartLine({required this.chrono});

  final ChronometerController chrono;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final start = chrono.start;
    final where = start == TrackStart.wire ? '' : ' · ${l10n.chronoLapsToWire(start.wireLaps)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${l10n.chronoStartLabel}: '),
                    TextSpan(
                      text: trackStartText(l10n, start),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: where),
                  ],
                ),
                style: AppText.small.copyWith(color: colors.ink),
              ),
            ),
            Text(l10n.chronoLapsMax(start.lapsMax), style: AppText.label.copyWith(color: colors.muted)),
          ],
        ),
        if (chrono.canChangeStart) Text(l10n.chronoStartHint, style: AppText.label.copyWith(color: colors.muted)),
      ],
    );
  }
}

/// El reloj en centésimas, debajo en quintos, y el estado.
class _Clock extends StatelessWidget {
  const _Clock({required this.chrono});

  final ChronometerController chrono;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final elapsed = chrono.elapsedMs;
    final status = switch (chrono.phase) {
      ChronometerPhase.ready => null,
      ChronometerPhase.running => l10n.chronoLapOf((chrono.laps + 1).clamp(1, chrono.lapsMax), chrono.lapsMax),
      ChronometerPhase.stopped => l10n.chronoStoppedAt(clockText(elapsed)),
      ChronometerPhase.finished => l10n.chronoFinishedIn(clockText(elapsed)),
    };
    final fifths = fifthsText(elapsed);
    final split = fifths.indexOf(' ');
    return Column(
      children: [
        Text(clockText(elapsed), style: ChronoText.clock.copyWith(color: colors.ink)),
        // «1:16 2⁄5»: la fracción va aparte, con la función `frac` de la fuente.
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: split < 0 ? fifths : fifths.substring(0, split + 1)),
              if (split >= 0) TextSpan(text: fifths.substring(split + 1), style: ChronoText.fifthsFraction),
            ],
          ),
          style: ChronoText.fifths.copyWith(color: colors.muted),
        ),
        if (status != null) Text(status, style: AppText.label.copyWith(color: colors.primary)),
      ],
    );
  }
}
