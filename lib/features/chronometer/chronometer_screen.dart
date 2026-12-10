import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/router.dart';
import '../../app/shell/app_menu_drawer.dart';
import '../../app/shell/placeholder_screen.dart';
import '../../core/session/session_controller.dart';
import '../../core/storage/preferences.dart';
import '../../design/tokens.dart';
import '../../design/track_tokens.dart';
import '../../design/widgets/app_menu_bar.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_pick_chip.dart';
import '../../design/widgets/app_sheet.dart';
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
import 'chrono_services.dart';
import 'chronometer_controller.dart';
import 'track/horse_coat.dart';
import 'track/track_model.dart';
import 'track/track_view.dart';
import 'widgets/chrono_sheets.dart';
import 'widgets/fifths_text.dart';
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
// salida, y el aviso «Trabajo guardado» con «Ver».
// Paso 4 (maqueta del cronómetro, cuadros 7 y 8):
// - los sonidos de la 2.3.1 según las preferencias, como eAuction (`chrono_services.dart`);
// - la pantalla encendida mientras el cronómetro está a la vista, y siempre mientras corre;
// - con lapsos sin guardar, ☰, «Trabajos» y el botón atrás preguntan antes de salir: guardar y salir, salir sin guardar o
//   cancelar;
// - el trabajo a medias se guarda en el teléfono en cada lapso, uno por cuenta; si la app se cerró, al abrir se ofrece retomarlo (dentro de
//   10 minutos), guardar lo marcado o descartarlo.
/// El reloj del cronómetro: en la app, un `Stopwatch` que empieza en [offset] (lo que ya llevaba un trabajo que se
/// retoma); las pruebas lo cambian por uno falso.
final chronoClockProvider = Provider<ChronoClock Function(Duration offset)>(
  (ref) =>
      (offset) => StopwatchClock(offset: offset),
);

enum _ExitChoice { save, discard }

enum _ResumeChoice { resume, save, discard }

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
  // El guardado en curso: la hoja de salir lo espera antes de seguir.
  Future<void>? _saveRun;

  // Los sonidos viven mientras la pantalla está montada: se escuchan para que el provider no se descarte (eAuction).
  late final ProviderSubscription<ChronoSounds> _soundsHold = ref.listenManual(chronoSoundsProvider, (_, _) {});
  ChronoSounds get _sounds => _soundsHold.read();
  late final ScreenAwake _awake = ref.read(screenAwakeProvider);
  late final AppPreferences _store = ref.read(preferencesProvider);
  // Si la pestaña del cronómetro está a la vista: debajo de otra pestaña o de otra pantalla, los relojes se apagan.
  ValueListenable<TickerModeData>? _visible;
  bool _awakeOn = false;

  ChronometerPreferences get _prefs => ref.read(chronometerPreferencesProvider);

  @override
  void initState() {
    super.initState();
    final prefs = _prefs;
    _surface = prefs.workoutSurface;
    _raceColor = prefs.workoutColor;
    _soundsHold;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_offerResume());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.getValuesNotifier(context);
    if (!identical(visible, _visible)) {
      _visible?.removeListener(_syncAwake);
      _visible = visible..addListener(_syncAwake);
    }
    _syncAwake();
  }

  @override
  void dispose() {
    _visible?.removeListener(_syncAwake);
    _ticker.dispose();
    _sounds.silence();
    _soundsHold.close();
    if (_awakeOn) unawaited(_awake.disable());
    _chrono
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  ChronometerController _newChrono(TrackStart start) =>
      ChronometerController(start: start, clock: ref.read(chronoClockProvider)(Duration.zero))..addListener(_changed);

  // Cambia el cronómetro por otro (limpio después de guardar, o el retomado).
  void _replaceChrono(ChronometerController next) {
    setState(() {
      _chrono
        ..removeListener(_changed)
        ..dispose();
      _chrono = next..addListener(_changed);
    });
  }

  // La pantalla encendida con el cronómetro a la vista o corriendo.
  void _syncAwake() {
    final wanted = (_visible?.value.enabled ?? true) || _chrono.isRunning;
    if (wanted == _awakeOn) return;
    _awakeOn = wanted;
    unawaited(wanted ? _awake.enable() : _awake.disable());
  }

  // Un gesto: lo hace el controlador, y aquí suena, arranca o para el repintado y se guarda el borrador. Todo lapso nuevo
  // pita, también el último (el de deslizar arriba o el que completa el tope).
  void _act(ChronometerEvent? Function() action) {
    final before = _chrono.laps;
    final event = action();
    if (event == null) return;
    final prefs = _prefs;
    if (_chrono.laps > before) _sounds.lap(prefs, more: _chrono.isRunning && !_chrono.isFull);
    switch (event) {
      case ChronometerEvent.started:
        _sounds.started(prefs);
        unawaited(_ticker.start());
      case ChronometerEvent.stopped:
        _sounds.silence();
        _ticker.stop();
      case ChronometerEvent.finished:
        _sounds.silence();
        _ticker.stop();
      case ChronometerEvent.lap:
        break;
    }
    _persist();
    _syncAwake();
    if (event == ChronometerEvent.finished) _saveRun = _save();
  }

  // El borrador para retomar: la foto del reloj y lo elegido. Terminado y aún sin guardar (la hoja de la distancia), queda
  // como detenido con todos sus lapsos. Solo se borra al guardar o descartar.
  void _persist() {
    final chrono = _chrono;
    final startedAt = chrono.startedAt;
    final snapshot =
        chrono.snapshot ??
        (chrono.phase == ChronometerPhase.finished && startedAt != null && chrono.laps > 0
            ? ChronoSnapshot(
                start: chrono.start,
                startedAt: startedAt,
                totalsMs: chrono.totals,
                stoppedMs: chrono.totals.last,
              )
            : null);
    if (snapshot == null) return;
    final draft = ChronoDraft(
      snapshot: snapshot,
      horses: _horses,
      surface: _surface,
      raceColor: _raceColor,
      owner: _owner,
    );
    unawaited(_store.setChronoDraftJson(_owner, draft.encode()));
  }

  // La cuenta que cronometra: cada una tiene su borrador.
  String? get _owner => ref.read(sessionProvider).user?.id;

  Future<void> _clearDraft() => _store.setChronoDraftJson(_owner, null);

  // Lo marcado se pierde: el cronómetro queda limpio, con la misma salida.
  Future<void> _discard() async {
    _sounds.silence();
    _ticker.stop();
    _replaceChrono(_newChrono(_chrono.start));
    _syncAwake();
    await _clearDraft();
    if (mounted) showAppToast(context, AppLocalizations.of(context).chronoResumeDiscarded);
  }

  // «Luna Tormenta +1» o «Sin caballo», como el botón de arriba.
  String _horsesLabel(AppLocalizations l10n, List<String> ids, List<HorseItem> all) {
    final picked = [for (final id in ids) ?all.where((horse) => horse.id == id).firstOrNull];
    final first = picked.firstOrNull;
    if (first == null) return l10n.workoutNoHorse;
    return [horseName(l10n, first.name), if (picked.length > 1) '+${picked.length - 1}'].join(' ');
  }

  // Antes de salir con lapsos sin guardar, o corriendo (maqueta, cuadro 7): guardar y salir, salir sin guardar o cancelar.
  // Devuelve true si se puede salir.
  Future<bool> _confirmExit() async {
    final chrono = _chrono;
    if (!chrono.hasUnsavedLaps && !chrono.isRunning) return true;
    final l10n = AppLocalizations.of(context);
    final all = ref.read(horsesProvider).value ?? const <HorseItem>[];
    final summary = [
      _horsesLabel(l10n, _horses, all),
      l10n.chronoLapsN(chrono.laps),
      clockText(chrono.elapsedMs),
    ].join(' · ');
    final choice = await showAppSheet<_ExitChoice>(
      context: context,
      builder: (sheet) => AppSheetBody(
        title: l10n.chronoExitTitle,
        message: summary,
        leading: const AppSheetIcon(Icons.save_outlined),
        children: [
          Text(l10n.chronoExitBody, style: AppText.body.copyWith(color: sheet.colors.ink)),
          const SizedBox(height: AppSpace.m),
          AppButton(
            label: l10n.chronoExitSave,
            icon: Icons.save_outlined,
            onPressed: () => Navigator.of(sheet).pop(_ExitChoice.save),
          ),
          const SizedBox(height: AppSpace.s),
          AppButton(
            label: l10n.chronoExitDiscard,
            icon: Icons.logout_rounded,
            variant: AppButtonVariant.dangerOutline,
            onPressed: () => Navigator.of(sheet).pop(_ExitChoice.discard),
          ),
          const SizedBox(height: AppSpace.s),
          AppButton(
            label: l10n.cancel,
            icon: Icons.close_rounded,
            variant: AppButtonVariant.outline,
            onPressed: () => Navigator.of(sheet).pop(),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return false;
    switch (choice) {
      case _ExitChoice.save:
        // Corriendo, marca el último lapso en este instante y detiene; luego guarda (con la distancia, si hace falta).
        _act(_chrono.finishNow);
        await _saveRun;
      case _ExitChoice.discard:
        await _discard();
    }
    return mounted;
  }

  // El botón atrás del teléfono: con lapsos sin guardar, pregunta; luego sale de la app como lo haría sin ellos.
  Future<void> _onBack() async {
    if (await _confirmExit()) await SystemNavigator.pop();
  }

  // Al abrir: si quedó un trabajo a medias de esta cuenta, se ofrece retomarlo (maqueta, cuadro 8). Pasados 10 minutos
  // solo se guarda lo marcado o se descarta; sin lapsos y pasado el plazo, no hay nada que ofrecer.
  Future<void> _offerResume() async {
    final draft = ChronoDraft.tryParse(_store.chronoDraftJson(_owner));
    if (draft == null || _chrono.phase != ChronometerPhase.ready) return;
    if (draft.owner != _owner) return;
    final snapshot = draft.snapshot;
    final laps = snapshot.totalsMs.length;
    final late = DateTime.now().difference(snapshot.startedAt) > ChronometerController.resumeWindow;
    if (late && laps == 0) {
      await _clearDraft();
      return;
    }
    List<HorseItem> all;
    try {
      all = await ref.read(horsesProvider.future);
    } on Object {
      all = const [];
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(snapshot.startedAt.toLocal()));
    final summary = [
      _horsesLabel(l10n, draft.horses, all),
      l10n.chronoResumeStartedAt(time),
      l10n.chronoLapsN(laps),
    ].join(' · ');
    final choice = await showAppSheet<_ResumeChoice>(
      context: context,
      isDismissible: false,
      builder: (sheet) => AppSheetBody(
        title: l10n.chronoResumeTitle,
        message: summary,
        leading: const AppSheetIcon(Icons.restore_rounded),
        children: [
          Text(
            late ? l10n.chronoResumeLate : l10n.chronoResumeBody,
            style: AppText.body.copyWith(color: sheet.colors.ink),
          ),
          const SizedBox(height: AppSpace.m),
          if (!late) ...[
            AppButton(
              label: l10n.chronoResume,
              icon: Icons.play_arrow_rounded,
              onPressed: () => Navigator.of(sheet).pop(_ResumeChoice.resume),
            ),
            const SizedBox(height: AppSpace.s),
          ],
          if (laps > 0) ...[
            AppButton(
              label: l10n.chronoResumeSave(laps),
              icon: Icons.save_outlined,
              variant: late ? AppButtonVariant.primary : AppButtonVariant.outline,
              onPressed: () => Navigator.of(sheet).pop(_ResumeChoice.save),
            ),
            const SizedBox(height: AppSpace.s),
          ],
          AppButton(
            label: l10n.chronoResumeDiscard,
            icon: Icons.delete_outline_rounded,
            variant: AppButtonVariant.dangerOutline,
            onPressed: () => Navigator.of(sheet).pop(_ResumeChoice.discard),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == _ResumeChoice.discard) {
      await _discard();
      return;
    }
    // Se retoma con lo elegido entonces: los caballos, la superficie y el color.
    setState(() {
      _horses = draft.horses;
      _surface = draft.surface;
      _raceColor = draft.raceColor;
    });
    final clock = ref.read(chronoClockProvider);
    if (choice == _ResumeChoice.resume) {
      final running = snapshot.wasRunning;
      _replaceChrono(
        ChronometerController.resume(
          snapshot,
          clock: clock(running ? DateTime.now().difference(snapshot.startedAt) : Duration.zero),
        ),
      );
      if (running) unawaited(_ticker.start());
      _syncAwake();
      return;
    }
    // Guardar lo marcado: se retoma detenido en el último lapso y se guarda como al deslizar hacia abajo.
    final stopped = ChronoSnapshot(
      start: snapshot.start,
      startedAt: snapshot.startedAt,
      totalsMs: snapshot.totalsMs,
      stoppedMs: snapshot.stoppedMs ?? snapshot.totalsMs.last,
    );
    _replaceChrono(ChronometerController.resume(stopped, clock: clock(Duration.zero)));
    _act(_chrono.swipeDown);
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
    if (picked != null && mounted) {
      setState(() => _surface = WorkoutSurface.parse(picked));
      _persist();
    }
  }

  Future<void> _pickColor() async {
    final picked = await showWorkoutColorSheet(context, current: _raceColor);
    if (picked != null && mounted) {
      setState(() => _raceColor = picked);
      _persist();
    }
  }

  Future<void> _pickHorses() async {
    final picked = await showChronoHorsesSheet(context, selected: _horses);
    if (picked != null && mounted) {
      setState(() => _horses = picked);
      _persist();
    }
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
      await _clearDraft();
      if (!mounted) return;
      _replaceChrono(_newChrono(start));
      _syncAwake();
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
        () async {
          if (await _confirmExit() && context.mounted) unawaited(context.push(AppRoutes.workouts));
        },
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
    final unsaved = chrono.hasUnsavedLaps || running;
    return PopScope(
      canPop: !unsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_onBack());
      },
      child: Scaffold(
        backgroundColor: colors.screen,
        drawer: const AppMenuDrawer(current: AppMenuDestination.chronometer),
        // Corriendo, el menú no se abre deslizando desde el borde: ese gesto sería un lapso perdido. Con lapsos sin guardar,
        // tampoco: se abre con ☰, que antes pregunta.
        drawerEnableOpenDragGesture: !unsaved,
        appBar: AppMenuBar(
          title: l10n.navChronometer,
          menuLabel: l10n.menuOpen,
          helpLabel: l10n.help,
          onHelp: () => openHelp(context, HelpTopic.chronometer),
          menuEnabled: !running,
          beforeMenu: _confirmExit,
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
                                : [
                                    horseName(l10n, first.name),
                                    if (picked.length > 1) '+${picked.length - 1}',
                                  ].join(' '),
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
        bottomNavigationBar: AppNavBar(
          items: [for (final (item, _) in tools) item],
          onTap: (index) => tools[index].$2(),
        ),
      ),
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
    return Column(
      children: [
        Text(clockText(elapsed), style: ChronoText.clock.copyWith(color: colors.ink)),
        // «1:16 2⁄5»: la fracción va aparte, con la función `frac` de la fuente.
        FifthsText(elapsed, style: ChronoText.fifths.copyWith(color: colors.muted)),
        if (status != null) Text(status, style: AppText.label.copyWith(color: colors.primary)),
      ],
    );
  }
}
