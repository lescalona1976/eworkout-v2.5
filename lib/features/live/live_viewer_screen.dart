import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/api/api_failure.dart';
import '../../core/sync/sync_controller.dart';
import '../../design/tokens.dart';
import '../../design/track_tokens.dart';
import '../../design/widgets/app_async_view.dart';
import '../../design/widgets/app_bar_back_button.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_help_button.dart';
import '../../design/widgets/app_initials_circle.dart';
import '../../design/widgets/app_logo.dart';
import '../../design/widgets/app_message.dart';
import '../../design/widgets/app_network_image.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../chronometer/chrono_format.dart';
import '../chronometer/chrono_services.dart';
import '../chronometer/chrono_weather.dart';
import '../chronometer/chronometer_controller.dart';
import '../chronometer/track/horse_coat.dart';
import '../chronometer/track/track_model.dart';
import '../chronometer/track/track_view.dart';
import '../chronometer/widgets/fifths_text.dart';
import '../chronometer/widgets/laps_table.dart';
import '../help/help_models.dart';
import '../help/help_viewer.dart';
import '../horses/horse_labels.dart';
import '../horses/horse_models.dart';
import '../more/chronometer_preferences.dart';
import '../notifications/open_notification.dart';
import '../workouts/widgets/workout_media_viewer.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workout_models.dart';
import 'live_api.dart';
import 'live_clock.dart';
import 'live_now.dart';
import 'live_widgets.dart';

// El visor de una transmisión en vivo (fase 7; maqueta del 12-Dic, cuadros 10 a 14). Lo mismo que la 2.3.1 y en su orden: los
// caballos, sus padres, el clima, la pista, el reloj y los lapsos con su velocidad; abajo, el comentario si es visible, las notas de
// voz y todas las fotos, la más nueva primero.
// - pregunta cada 2 segundos mientras la app está abierta; entre una respuesta y otra, el reloj sigue solo (`LiveClock`);
// - suena según las preferencias de quien mira, con la primera llamada al entrar; la pantalla no se apaga;
// - al minuto sin señal de la pista lo dice y conserva lo último; al volver, se pone al día;
// - al guardarse, abre el trabajo en el carrusel. Si ya había terminado al entrar, lo abre de una vez.
class LiveViewerScreen extends ConsumerStatefulWidget {
  const LiveViewerScreen({super.key, required this.idLive});

  final String idLive;

  static const every = Duration(seconds: 2);

  /// Terminada pero todavía con algo por llegar (el trabajo, o la señal que vuelve).
  static const everyEnded = Duration(seconds: 6);

  /// Sin señal de la pista desde hace esto, se avisa (09-EN_VIVO, 2.3).
  static const signalLostMs = 60000;

  @override
  ConsumerState<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends ConsumerState<LiveViewerScreen> with SingleTickerProviderStateMixin {
  final _clock = LiveClock();
  // Solo la pista y los relojes se repintan en cada cuadro.
  final _frame = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker((_) => _frame.value++);

  final _scroll = ScrollController();
  final _viewportKey = GlobalKey();
  final _clockKey = GlobalKey();
  final _notesKey = GlobalKey();
  final _compact = ValueNotifier<bool>(false);

  late final ProviderSubscription<ChronoSounds> _soundsHold = ref.listenManual(chronoSoundsProvider, (_, _) {});
  ChronoSounds get _sounds => _soundsHold.read();
  late final ScreenAwake _awake = ref.read(screenAwakeProvider);
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onStateChange: _onAppState);

  LiveWatch? _data;
  // Desde cuándo no hay señal de la pista, para decir la hora sin que cambie en cada respuesta.
  DateTime? _signalLostAt;
  bool _gone = false;
  bool _opening = false;
  bool _foreground = true;
  bool _asking = false;
  Timer? _next;
  // Los archivos ya abiertos: pierden la marca «NUEVA».
  final _opened = <String>{};

  ChronometerPreferences get _prefs => ref.read(chronometerPreferencesProvider);

  @override
  void initState() {
    super.initState();
    _soundsHold;
    _lifecycle;
    _scroll.addListener(_onScroll);
    unawaited(_awake.enable());
    unawaited(_ask());
  }

  @override
  void dispose() {
    _next?.cancel();
    _lifecycle.dispose();
    _sounds.silence();
    _soundsHold.close();
    unawaited(_awake.disable());
    _ticker.dispose();
    _scroll.dispose();
    _frame.dispose();
    _compact.dispose();
    super.dispose();
  }

  void _onAppState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _next?.cancel();
    if (_foreground) {
      unawaited(_ask());
    } else {
      _sounds.silence();
    }
  }

  // ---------------------------------------------------------------------------------------------- Lo que llega

  Future<void> _ask() async {
    if (_asking || _gone || !mounted) return;
    _asking = true;
    try {
      final data = await ref.read(liveApiProvider).watch(widget.idLive);
      if (mounted) _receive(data);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      // Terminó hace mucho, o perdió el acceso: no hay nada que ver. Sin red, la franja de arriba ya lo dice y se sigue intentando.
      if (failure.status == 403 || failure.status == 404) {
        _sounds.silence();
        _ticker.stop();
        setState(() => _gone = true);
      }
    } on Object catch (error) {
      debugPrint('LiveViewer => $error');
    } finally {
      _asking = false;
      _schedule();
    }
  }

  void _schedule() {
    _next?.cancel();
    if (!mounted || !_foreground || _gone) return;
    final live = _data?.live;
    if (live != null && live.ended) {
      final done = live.endReason == LiveEnd.discarded || (live.horses.isNotEmpty && live.horses.every((h) => h.saved));
      if (done) return;
    }
    _next = Timer(
      live != null && live.ended ? LiveViewerScreen.everyEnded : LiveViewerScreen.every,
      () => unawaited(_ask()),
    );
  }

  void _receive(LiveWatch data) {
    final before = _data;
    final live = data.live;
    // Entró cuando ya estaba guardado: el trabajo, de una vez (cuadro 9).
    if (before == null && live.ended && live.horses.any((horse) => horse.saved)) {
      unawaited(_openWorkout(live, replace: true));
    }
    final lost = !live.ended && live.signalAgeMs >= LiveViewerScreen.signalLostMs;
    final running = !live.ended && !lost && live.phase == LivePhase.running;
    if (lost) {
      // El último lapso recibido; sin ninguno, el reloj de la última foto que llegó.
      final last = live.phase == LivePhase.running ? live.elapsedMs - live.signalAgeMs : live.elapsedMs;
      _clock.sync(live.lapsMs.isNotEmpty ? live.lapsMs.last : last.clamp(0, live.elapsedMs), running: false);
    } else {
      _clock.sync(live.elapsedMs, running: running);
    }
    _sound(before?.live, live, running: running);
    setState(() {
      _data = data;
      _signalLostAt = lost
          ? _signalLostAt ?? DateTime.now().subtract(Duration(milliseconds: live.signalAgeMs))
          : null;
    });
    if (running && !_ticker.isActive) unawaited(_ticker.start());
    if (!running && _ticker.isActive) _ticker.stop();
    _frame.value++;
    if (before != null) _announce(before.files, data);
  }

  // Los sonidos de la 2.3.1 (`chronometer_stream_provider.dart`), cada uno con su interruptor.
  void _sound(LiveView? before, LiveView now, {required bool running}) {
    if (before == null) {
      if (!now.ended) _sounds.firstCall(_prefs);
      return;
    }
    if (running && before.phase == LivePhase.ready) _sounds.started(_prefs);
    final start = TrackStart.fromDistance(now.distance);
    if (now.lapsMs.length > before.lapsMs.length) {
      _sounds.lap(_prefs, more: running && now.lapsMs.length < start.lapsMax);
    } else if (!running && before.phase == LivePhase.running && !before.ended) {
      _sounds.silence();
    }
  }

  // Llegó una foto o una nota: un aviso corto lleva a ella (cuadro 10).
  void _announce(List<WorkoutMedia> before, LiveWatch now) {
    final known = {for (final file in before) file.ref};
    final fresh = now.files.where((file) => !known.contains(file.ref)).lastOrNull;
    if (fresh == null) return;
    final l10n = AppLocalizations.of(context);
    final photo = fresh.kind == MediaKind.photo;
    final who = _who(l10n, now.live);
    showAppToast(
      context,
      photo ? l10n.liveNewPhoto(who) : l10n.liveNewNote(who),
      icon: photo ? Icons.photo_outlined : Icons.mic_none_rounded,
      long: true,
      actionLabel: l10n.liveSee,
      onAction: () => photo ? _openPhoto(fresh) : _showNotes(),
    );
  }

  String _who(AppLocalizations l10n, LiveView live) =>
      live.createdByName.isEmpty ? l10n.pushSomeone : live.createdByName;

  // ---------------------------------------------------------------------------------------------- Lo que se toca

  List<WorkoutMedia> _filesOf(MediaKind kind) => [
    for (final file in (_data?.files ?? const <WorkoutMedia>[]).reversed)
      if (file.kind == kind) file,
  ];

  void _openPhoto(WorkoutMedia file) {
    if (!mounted) return;
    setState(() => _opened.add(file.ref));
    unawaited(openWorkoutMedia(context, media: _filesOf(MediaKind.photo), file: file));
  }

  void _showNotes() {
    final target = _notesKey.currentContext;
    if (target != null) unawaited(Scrollable.ensureVisible(target, duration: AppDuration.page, alignment: 0.2));
  }

  // El trabajo baja con la sincronía; luego, el carrusel. Sin red se abre con lo que haya.
  Future<void> _openWorkout(LiveView live, {bool replace = false}) async {
    final horse = live.horses.where((horse) => horse.saved && horse.idWorkout != null).firstOrNull;
    if (horse == null || _opening) return;
    setState(() => _opening = true);
    try {
      await ref.read(syncControllerProvider.notifier).sync().timeout(noticeSyncWait);
    } on Object catch (error) {
      debugPrint('LiveViewer.openWorkout => sin sincronizar: $error');
    }
    if (!mounted) return;
    setState(() => _opening = false);
    unawaited(ref.read(liveNowProvider.notifier).refresh());
    final route = AppRoutes.workoutsOf(id: horse.idWorkout);
    if (replace) {
      context.pushReplacement(route);
    } else {
      unawaited(context.push(route));
    }
  }

  // El reloj chico aparece cuando el grande sale por arriba (cuadro 11).
  void _onScroll() {
    final clock = _clockKey.currentContext?.findRenderObject();
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (clock is! RenderBox || viewport is! RenderBox) return;
    _compact.value =
        clock.localToGlobal(Offset(0, clock.size.height)).dy < viewport.localToGlobal(Offset.zero).dy + AppSpace.l;
  }

  // ---------------------------------------------------------------------------------------------- Lo que se ve

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final data = _data;
    return Scaffold(
      backgroundColor: colors.screen,
      appBar: AppBar(
        backgroundColor: colors.card,
        surfaceTintColor: colors.card,
        automaticallyImplyLeading: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.bar)),
        ),
        centerTitle: true,
        leadingWidth: AppSize.control + AppSpace.l + AppSpace.xs,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpace.l),
          child: Center(child: AppBarBackButton(onPressed: _leave)),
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
                  l10n.liveTitle,
                  style: AppText.barTitle.copyWith(color: colors.ink),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        actions: [
          AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.chronometer)),
          const SizedBox(width: AppSpace.l),
        ],
      ),
      body: _gone
          ? AppStateMessage(
              icon: Icons.sensors_off_rounded,
              title: l10n.liveGoneTitle,
              onRetry: _leave,
              actionLabel: MaterialLocalizations.of(context).backButtonTooltip,
              actionIcon: Icons.arrow_back_rounded,
            )
          : data == null
          ? const Center(child: AppSpinner(size: AppSpinnerSize.large))
          : Stack(
              key: _viewportKey,
              children: [
                Positioned.fill(child: _content(context, data)),
                Positioned(left: 0, right: 0, top: 0, child: _compactBar(data.live)),
              ],
            ),
    );
  }

  // Desde un aviso con la app cerrada no hay pantalla debajo: entonces, el cronómetro.
  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.home);

  Widget _content(BuildContext context, LiveWatch data) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final prefs = ref.watch(chronometerPreferencesProvider);
    final live = data.live;
    final start = TrackStart.fromDistance(live.distance);
    final ready = live.phase == LivePhase.ready;
    final lostAt = _signalLostAt;
    final running = !live.ended && lostAt == null && live.phase == LivePhase.running;
    final photos = _filesOf(MediaKind.photo);
    final notes = _filesOf(MediaKind.audio);
    final color = workoutColor(live.customColor) ?? AppChronometerPalette.fromArgb(prefs.workoutColor);
    const gap = SizedBox(height: AppSpace.m);
    return SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.m,
        AppSpace.l,
        AppSpace.xl + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Horses(live: live),
              if (live.weather case final weather?) ...[
                const SizedBox(height: AppSpace.s),
                Row(
                  children: [
                    Icon(Icons.cloud_outlined, size: AppSize.iconM, color: colors.primary),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: Text(weatherLine(l10n, weather), style: AppText.label.copyWith(color: colors.ink)),
                    ),
                  ],
                ),
              ],
              if (lostAt != null) ...[
                const SizedBox(height: AppSpace.s),
                _SignalLost(text: l10n.liveNoSignal(workoutTime(context, lostAt), _who(l10n, live))),
              ],
              gap,
              ValueListenableBuilder(
                valueListenable: _frame,
                builder: (context, _, _) => TrackView(
                  start: start,
                  laps: live.lapsMs.length.clamp(0, start.lapsMax),
                  progress: running && live.lapsMs.length < start.lapsMax
                      ? ChronometerController.lapProgress(live.lapsMs, _clock.ms)
                      : 0,
                  running: running,
                  coat: HorseCoat.fromCoat(live.horses.firstOrNull?.coat ?? prefs.unassignedHorseColor),
                  surface: trackSurface(live.surface),
                  raceColor: color,
                ),
              ),
              if (ready) ...[
                const SizedBox(height: AppSpace.s),
                Text(
                  [
                    '${l10n.chronoStartLabel}: ${trackStartText(l10n, start)}',
                    if (start != TrackStart.wire) l10n.chronoLapsToWire(start.wireLaps),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: AppText.small.copyWith(color: colors.ink),
                ),
              ],
              const SizedBox(height: AppSpace.s),
              KeyedSubtree(
                key: _clockKey,
                child: ValueListenableBuilder(
                  valueListenable: _frame,
                  builder: (context, _, _) => Column(
                    children: [
                      Text(clockText(_clock.ms), style: ChronoText.clock.copyWith(color: colors.ink)),
                      FifthsText(_clock.ms, style: ChronoText.fifths.copyWith(color: colors.muted)),
                      Text(_status(l10n, live), style: AppText.label.copyWith(color: colors.primary)),
                    ],
                  ),
                ),
              ),
              if (live.lapsMs.isNotEmpty) ...[
                const SizedBox(height: AppSpace.s),
                LapsTable(rows: lapRowsOf(start, live.lapsMs), prefs: prefs, highlightNewest: running),
              ],
              if (live.ended) ...[gap, ..._ending(l10n, live)],
              if (live.comment.isNotEmpty) ...[
                gap,
                _Section(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: l10n.liveComment,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(live.comment, style: AppText.body.copyWith(color: colors.ink)),
                      Text(_who(l10n, live), style: AppText.label.copyWith(color: colors.muted)),
                    ],
                  ),
                ),
              ],
              if (notes.isNotEmpty) ...[
                gap,
                _Section(
                  key: _notesKey,
                  icon: Icons.mic_none_rounded,
                  title: l10n.liveNotes(notes.length),
                  child: WorkoutAudioList(
                    files: notes,
                    newestFirst: true,
                    onPlay: (file) => setState(() => _opened.add(file.ref)),
                    tagOf: (file) => Row(
                      children: [
                        if (_isNew(notes, file)) ...[const _NewTag(), const SizedBox(width: AppSpace.s)],
                        Text(
                          workoutTime(context, file.uploadedAt?.toLocal()),
                          style: AppText.label.copyWith(color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (photos.isNotEmpty) ...[
                gap,
                _Section(
                  icon: Icons.photo_outlined,
                  title: l10n.livePhotos(photos.length),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpace.s,
                    crossAxisSpacing: AppSpace.s,
                    childAspectRatio: 1.4,
                    children: [
                      for (final photo in photos)
                        _Photo(
                          file: photo,
                          time: workoutTime(context, photo.uploadedAt?.toLocal()),
                          isNew: _isNew(photos, photo),
                          onTap: () => _openPhoto(photo),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _isNew(List<WorkoutMedia> newestFirst, WorkoutMedia file) =>
      newestFirst.first.ref == file.ref && !_opened.contains(file.ref) && !(_data?.live.ended ?? false);

  String _status(AppLocalizations l10n, LiveView live) {
    final start = TrackStart.fromDistance(live.distance);
    if (live.ended && live.endReason == LiveEnd.saved) return l10n.workoutDistanceValue(distanceShort(live.distance));
    if (_signalLostAt != null || live.ended) return l10n.liveLastLap(live.lapsMs.length);
    return switch (live.phase) {
      LivePhase.ready => l10n.liveWaitingStart,
      LivePhase.running => l10n.chronoLapOf((live.lapsMs.length + 1).clamp(1, start.lapsMax), start.lapsMax),
      LivePhase.stopped => l10n.chronoStoppedAt(clockText(live.elapsedMs)),
    };
  }

  // Cómo terminó (cuadro 14). El servidor no sabe si hay un video por subir: se dice en condicional.
  List<Widget> _ending(AppLocalizations l10n, LiveView live) {
    final who = _who(l10n, live);
    if (live.endReason != LiveEnd.saved) {
      return [
        AppMessage(
          text: switch (live.endReason) {
            LiveEnd.discarded => l10n.liveDiscardedBody(who),
            LiveEnd.timeout => l10n.liveTimeoutBody,
            _ => l10n.liveStoppedBody(who),
          },
        ),
      ];
    }
    final saved = live.horses.any((horse) => horse.saved && horse.idWorkout != null);
    return [
      AppMessage(text: saved ? l10n.liveVideoLater : l10n.liveSavingWorkout(who)),
      const SizedBox(height: AppSpace.s),
      AppButton(
        label: l10n.liveOpenWorkout,
        icon: Icons.open_in_new_rounded,
        loading: !saved || _opening,
        onPressed: () => unawaited(_openWorkout(live)),
      ),
    ];
  }

  Widget _compactBar(LiveView live) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder(
      valueListenable: _compact,
      builder: (context, shown, child) => shown ? child! : const SizedBox.shrink(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.l, vertical: AppSpace.s),
        decoration: BoxDecoration(
          color: colors.card,
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: Row(
          children: [
            ValueListenableBuilder(
              valueListenable: _frame,
              builder: (context, _, _) => Text(
                clockText(_clock.ms),
                style: ChronoText.workoutTotal.copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(width: AppSpace.s),
            Expanded(
              child: Text(
                _status(l10n, live),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label.copyWith(color: colors.primary),
              ),
            ),
            LiveBadge(ended: live.ended),
          ],
        ),
      ),
    );
  }
}

/// Los caballos, los padres y el pelaje del primero, quién cronometra y la marca.
class _Horses extends StatelessWidget {
  const _Horses({required this.live});

  final LiveView live;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final first = live.horses.firstOrNull;
    final name = first == null ? l10n.horseUnnamed : horseName(l10n, first.name);
    final others = [for (final horse in live.horses.skip(1)) horseName(l10n, horse.name)];
    final parents = [first?.sire ?? '', first?.dame ?? ''].where((parent) => parent.trim().isNotEmpty).join(' / ');
    final details = [
      if (parents.isNotEmpty) parents,
      if (first != null && first.coat != UnassignedCoat.unassigned) coatLabel(l10n, first.coat),
    ].join(' · ');
    final small = AppText.small.copyWith(color: colors.muted);
    return Row(
      children: [
        AppInitialsCircle(
          initials: horseInitials(name),
          color: coatColor(first?.coat ?? UnassignedCoat.unassigned),
          size: AppSize.iconTile,
          photoUrl: first?.photoUrl ?? '',
        ),
        const SizedBox(width: AppSpace.ms),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: name),
                    if (others.isNotEmpty)
                      TextSpan(
                        text: ' + ${others.join(' + ')}',
                        style: TextStyle(color: colors.muted, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
                style: AppText.body.copyWith(color: colors.ink, fontWeight: FontWeight.w700),
              ),
              if (details.isNotEmpty) Text(details, style: small),
              if (live.createdByName.isNotEmpty) Text(l10n.liveTimedBy(live.createdByName), style: small),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.s),
        LiveBadge(ended: live.ended),
      ],
    );
  }
}

class _SignalLost extends StatelessWidget {
  const _SignalLost({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.s),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        child: Row(
          children: [
            Icon(Icons.wifi_off_rounded, size: AppSize.iconSmall, color: colors.onPrimaryContainer),
            const SizedBox(width: AppSpace.s),
            Expanded(
              child: Text(text, style: AppText.label.copyWith(color: colors.onPrimaryContainer)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({super.key, required this.icon, required this.title, required this.child});

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSize.iconL, color: colors.primary),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Text(title, style: AppText.label.copyWith(color: colors.ink)),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s),
          child,
        ],
      ),
    );
  }
}

class _NewTag extends StatelessWidget {
  const _NewTag();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.hair),
    decoration: BoxDecoration(color: AppPalette.live, borderRadius: BorderRadius.circular(AppRadius.xs)),
    child: Text(
      AppLocalizations.of(context).liveNewTag,
      style: AppText.counter.copyWith(color: AppPalette.white),
    ),
  );
}

class _Photo extends StatelessWidget {
  const _Photo({required this.file, required this.time, required this.isNew, required this.onTap});

  final WorkoutMedia file;
  final String time;
  final bool isNew;
  final VoidCallback onTap;

  // Decodificada al ancho de su cuadro, no la foto entera.
  static const _cacheWidth = 500;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: [l10n.galleryPhoto, time, if (isNew) l10n.liveNewTag].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: isNew ? Border.all(color: AppPalette.live, width: AppSize.focusBorderWidth) : null,
          ),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.field)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(file.url, cacheWidth: _cacheWidth),
              if (isNew) const Positioned(left: AppSpace.sm, top: AppSpace.sm, child: _NewTag()),
              Positioned(
                left: AppSpace.sm,
                bottom: AppSpace.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.hair),
                  decoration: BoxDecoration(
                    color: AppPalette.counterBackground,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(time, style: AppText.counter.copyWith(color: AppPalette.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
