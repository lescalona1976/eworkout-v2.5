import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';
import '../../../design/tokens.dart';
import '../../../design/track_tokens.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../l10n/app_localizations.dart';
import '../../live/live_widgets.dart';
import '../../workouts/workout_models.dart';
import '../chrono_format.dart';
import '../chronometer_controller.dart';
import '../track/horse_coat.dart';
import '../track/track_model.dart';
import '../track/track_view.dart';
import '../widgets/gesture_strip.dart';
import 'chrono_camera.dart';
import 'zoom_levels.dart';

// La cámara del cronómetro (fase 5; maqueta del cronómetro, entrega 2, cuadros 4 y 5; doc 01, 9-Dic, maqueta 2, punto 6), la
// vista de eAuction 2.0 (`camera_view.dart`) con las piezas de la 2.5:
// - cubre la pantalla: en horizontal, completa y sin barras del sistema; en vertical, bajo la cabecera y sin la barra de abajo;
// - encima, chico para que se vea el trabajo: el logo, el reloj con el caballo y la salida, la pista con la ruta, los lapsos,
//   el zoom y la franja chica de manitos (las de la 2.3.1) con Comenzar, Lapso y Detener, la que toca resaltada;
// - los gestos del cronómetro siguen sobre la imagen: tocar arranca o marca el lapso; deslizar detiene o guarda. Con dos dedos
//   se hace zoom (pellizco), y eso nunca cuenta como deslizar;
// - al pasar la app a segundo plano se suelta la cámara, y al volver se abre otra vez.

class ChronoCameraView extends ConsumerStatefulWidget {
  const ChronoCameraView({
    super.key,
    required this.chrono,
    required this.caption,
    required this.coat,
    required this.surface,
    required this.raceColor,
    required this.autosave,
    required this.onTap,
    required this.onSwipe,
    required this.onPhoto,
    required this.onClose,
    required this.onProblem,
    this.recording = false,
    this.savingVideo = false,
    this.recordStart,
    this.audio = false,
    this.onRecord,
    this.onStopRecord,
    this.onToggleAudio,
    this.onBackground,
    this.recordTip,
    this.onRecordTipDone,
    this.live = false,
    this.liveViewers = 0,
    this.onLive,
  });

  final ChronometerController chrono;

  /// Bajo el reloj: el caballo y la salida («Luna Tormenta · 5F»).
  final String caption;
  final HorseCoat coat;
  final TrackSurface surface;
  final Color raceColor;
  final bool autosave;

  final VoidCallback onTap;

  /// La velocidad vertical al soltar un dedo (negativa: hacia arriba).
  final void Function(double velocity) onSwipe;

  /// La foto tomada: la ruta del archivo temporal, o vacía si falló.
  final Future<void> Function(String path) onPhoto;
  final VoidCallback onClose;

  /// No se pudo abrir: la pantalla avisa y cierra la cámara.
  final void Function(ChronoCameraProblem problem) onProblem;

  /// La grabación de la pantalla. Mientras graba se oculta la botonera (quedan detener y cerrar); el zoom sigue a la vista
  /// (Luis, 9-Dic), además del pellizco.
  final bool recording;

  /// Cerrando y guardando el video: la ruedita sobre la imagen.
  final bool savingVideo;
  final DateTime? recordStart;

  /// El sonido del video (apagado por defecto, como la 2.3.1).
  final bool audio;
  final VoidCallback? onRecord;
  final VoidCallback? onStopRecord;
  final VoidCallback? onToggleAudio;

  /// La app pasó a segundo plano: se guarda lo grabado hasta ahí.
  final VoidCallback? onBackground;

  /// La ayuda «grabar antes de la salida» (doc 01, 9-Dic): la vez que sale (1 a 3), o nula si no sale. Se va sola.
  final int? recordTip;

  /// «Entendido»: no vuelve a salir.
  final VoidCallback? onRecordTipDone;

  /// En vivo (fase 7, maqueta del 12-Dic, cuadro 8): la marca arriba y el mismo botón, también grabando.
  final bool live;
  final int liveViewers;
  final VoidCallback? onLive;

  @override
  ConsumerState<ChronoCameraView> createState() => _ChronoCameraViewState();
}

class _ChronoCameraViewState extends ConsumerState<ChronoCameraView> with WidgetsBindingObserver {
  ChronoCamera? _camera;
  bool _ready = false;
  bool _opening = false;
  bool _shooting = false;
  ZoomLevels _levels = (precise: const [1.0], powerful: const []);
  bool _powerful = false;
  double _zoom = 1;

  // El contador «REC 0:42»: se repinta cada segundo mientras graba.
  Timer? _recTick;

  // El pellizco: el zoom al empezar y cuántos dedos hubo.
  double _pinchBase = 1;
  int _pointers = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncRecTick();
    unawaited(_open());
  }

  @override
  void didUpdateWidget(ChronoCameraView old) {
    super.didUpdateWidget(old);
    _syncRecTick();
  }

  void _syncRecTick() {
    if (widget.recording && _recTick == null) {
      _recTick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!widget.recording && _recTick != null) {
      _recTick!.cancel();
      _recTick = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recTick?.cancel();
    unawaited(_camera?.close());
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // En horizontal, pantalla completa sin las barras del sistema, como la 2.3.1.
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    unawaited(SystemChrome.setEnabledSystemUIMode(landscape ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Solo en segundo plano: los avisos del sistema (el de grabar la pantalla, los permisos) dejan la app «inactiva» un
    // momento, y soltar la cámara ahí la cerraba en plena grabación (eAuction).
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      widget.onBackground?.call();
      final camera = _camera;
      _camera = null;
      if (mounted) setState(() => _ready = false);
      unawaited(camera?.close());
    } else if (state == AppLifecycleState.resumed && _camera == null) {
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    final camera = ref.read(chronoCameraProvider)();
    try {
      await camera.open();
      if (!mounted) {
        await camera.close();
        return;
      }
      final levels = zoomLevels(min: camera.minZoom, max: camera.maxZoom);
      final zoom = _zoom.clamp(camera.minZoom, camera.maxZoom);
      await camera.setZoom(zoom);
      if (!mounted) {
        await camera.close();
        return;
      }
      setState(() {
        _camera = camera;
        _levels = levels;
        _zoom = zoom;
        _powerful = _powerful && levels.powerful.isNotEmpty && zoom > 3;
        _ready = true;
      });
    } on ChronoCameraException catch (error) {
      if (mounted) widget.onProblem(error.problem);
    } finally {
      _opening = false;
    }
  }

  Future<void> _setZoom(double level) async {
    final camera = _camera;
    if (camera == null) return;
    final next = level.clamp(camera.minZoom, camera.maxZoom);
    setState(() => _zoom = next);
    await camera.setZoom(next);
  }

  void _toggleMode() {
    final powerful = !_powerful;
    setState(() => _powerful = powerful);
    unawaited(_setZoom(powerful ? _levels.powerful.first : math.min(_zoom, _levels.precise.last)));
  }

  Future<void> _shoot() async {
    final camera = _camera;
    if (camera == null || _shooting) return;
    setState(() => _shooting = true);
    try {
      await widget.onPhoto(await camera.takePicture());
    } catch (error) {
      debugPrint('ChronoCameraView.shoot => $error');
      await widget.onPhoto('');
    } finally {
      if (mounted) setState(() => _shooting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final inset = MediaQuery.paddingOf(context);
    final left = inset.left + AppSpace.m;
    final right = inset.right + AppSpace.m;
    final top = inset.top + AppSpace.s;
    final bottom = inset.bottom + AppSpace.m;
    final chrono = widget.chrono;
    final camera = _camera;
    final l10n = AppLocalizations.of(context);

    return ColoredBox(
      color: CameraOverlayColors.background,
      child: Stack(
        children: [
          // La imagen y los gestos del cronómetro, con el pellizco.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap,
              onScaleStart: (details) {
                _pointers = details.pointerCount;
                _pinchBase = _zoom;
              },
              onScaleUpdate: (details) {
                _pointers = math.max(_pointers, details.pointerCount);
                if (details.pointerCount >= 2) unawaited(_setZoom(_pinchBase * details.scale));
              },
              onScaleEnd: (details) {
                // Con un solo dedo es deslizar; si hubo dos, fue zoom.
                final velocity = details.velocity.pixelsPerSecond;
                if (_pointers < 2 && velocity.dy.abs() > velocity.dx.abs()) widget.onSwipe(velocity.dy);
                _pointers = 0;
              },
              child: _ready && camera != null
                  ? camera.preview()
                  : const Center(
                      child: AppSpinner(size: AppSpinnerSize.large, color: CameraOverlayColors.ink),
                    ),
            ),
          ),
          Positioned(
            left: left,
            top: top,
            child: Row(
              children: [
                const _Logo(),
                if (widget.live) ...[
                  const SizedBox(width: AppSpace.s),
                  LiveCameraTag(viewers: widget.liveViewers, compact: !landscape),
                ],
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: landscape ? top : top + AppSpace.xl + AppSpace.s,
            child: Center(
              child: _Clock(chrono: chrono, caption: widget.caption),
            ),
          ),
          // La pista con la ruta y, debajo, los lapsos.
          Positioned(
            right: landscape ? right + CameraOverlaySize.buttons : right,
            top: landscape ? top : null,
            bottom: landscape ? null : bottom + CameraOverlaySize.portraitTrackLift,
            width: landscape ? CameraOverlaySize.trackLandscape : CameraOverlaySize.trackPortrait,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Scrim(
                  padding: const EdgeInsets.all(AppSpace.xs),
                  child: TrackView(
                    start: chrono.start,
                    laps: chrono.laps,
                    progress: chrono.progress,
                    running: chrono.isRunning,
                    coat: widget.coat,
                    surface: widget.surface,
                    raceColor: widget.raceColor,
                    onStartTap: chrono.canChangeStart ? chrono.nextStart : null,
                  ),
                ),
                if (chrono.rows.isNotEmpty) ...[const SizedBox(height: AppSpace.xs), _Laps(chrono: chrono)],
              ],
            ),
          ),
          // Los botones: a la izquierda en vertical, a la derecha en horizontal.
          Positioned(
            left: landscape ? null : left,
            right: landscape ? right : null,
            top: landscape ? 0 : top + CameraOverlaySize.buttonsTop,
            bottom: landscape ? 0 : null,
            child: Center(
              child: widget.recording
                  // Grabando: detener y, siempre visible, cerrar (eAuction): cerrar detiene la grabación, guarda el video hasta
                  // ahí y cierra la cámara; el cronómetro sigue.
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _RoundButton(
                          semanticLabel: l10n.chronoRecordStop,
                          color: CameraOverlayColors.record,
                          onPressed: widget.onStopRecord,
                          child: const Icon(Icons.stop_rounded, color: CameraOverlayColors.ink),
                        ),
                        const SizedBox(height: AppSpace.s),
                        _LiveRoundButton(on: widget.live, viewers: widget.liveViewers, onPressed: widget.onLive),
                        const SizedBox(height: AppSpace.s),
                        _RoundButton(
                          semanticLabel: l10n.chronoCameraClose,
                          onPressed: widget.onClose,
                          child: const Icon(Icons.close_rounded, color: CameraOverlayColors.ink),
                        ),
                      ],
                    )
                  : _Buttons(
                      shooting: _shooting,
                      ready: _ready && !widget.savingVideo,
                      audio: widget.audio,
                      onRecord: widget.onRecord,
                      onToggleAudio: widget.onToggleAudio,
                      onPhoto: _shoot,
                      onClose: widget.onClose,
                      live: _LiveRoundButton(
                        on: widget.live,
                        viewers: widget.liveViewers,
                        onPressed: widget.onLive,
                      ),
                    ),
            ),
          ),
          if (widget.recording && widget.recordStart != null)
            Positioned(
              right: landscape ? right + CameraOverlaySize.buttons + CameraOverlaySize.recLandscapeGap : right,
              top: top,
              child: _RecCounter(since: widget.recordStart!),
            ),
          // El zoom: abajo a la izquierda en horizontal; en vertical, su propia fila sobre la franja de gestos. También grabando
          // (Luis, 9-Dic: pellizcar es incómodo): sale en el video, chico. El pellizco funciona siempre.
          if (_ready)
            Positioned(
              left: left,
              right: landscape ? null : right,
              bottom: landscape ? bottom : bottom + CameraOverlaySize.zoomLift,
              child: Align(
                alignment: landscape ? Alignment.bottomLeft : Alignment.bottomCenter,
                child: _Zoom(
                  levels: _powerful ? _levels.powerful : _levels.precise,
                  value: _zoom,
                  powerful: _powerful,
                  canSwitch: _levels.powerful.isNotEmpty,
                  onPick: _setZoom,
                  onSwitch: _toggleMode,
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom,
            child: Center(
              child: _Gestures(chrono: chrono, autosave: widget.autosave),
            ),
          ),
          if (widget.recordTip case final shown?)
            Positioned(
              left: landscape ? null : left + CameraOverlaySize.buttons,
              right: landscape ? right + CameraOverlaySize.buttons : right,
              top: landscape ? null : top + CameraOverlaySize.tipTop,
              bottom: landscape ? bottom + CameraOverlaySize.zoomLift : null,
              width: landscape ? CameraOverlaySize.tipWidth : null,
              child: _RecordTip(key: ValueKey(shown), shown: shown, onDone: widget.onRecordTipDone),
            ),
          if (widget.savingVideo)
            Positioned.fill(
              child: Center(
                child: _Scrim(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.l, vertical: AppSpace.m),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppSpinner(color: CameraOverlayColors.ink),
                      const SizedBox(width: AppSpace.s),
                      Text(
                        l10n.chronoVideoSaving,
                        style: ChronoText.cameraNote.copyWith(color: CameraOverlayColors.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// La ayuda chica «Para no perder la salida»: no tapa el reloj ni la pista, no detiene nada y se va sola (la rayita
// cuenta el tiempo). Tocarla no marca lapso.
class _RecordTip extends StatelessWidget {
  const _RecordTip({super.key, required this.shown, this.onDone});

  final int shown;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final ink = ChronoText.cameraNote.copyWith(color: CameraOverlayColors.pillInk);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: CameraOverlayColors.pill,
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.m, AppSpace.s, AppSpace.m, AppSpace.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: CameraOverlaySize.tipIcon,
                    height: CameraOverlaySize.tipIcon,
                    decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: CameraOverlaySize.statusIcon,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.chronoRecordTipTitle, style: ink.copyWith(fontWeight: FontWeight.w700)),
                        Text(l10n.chronoRecordTipBody, style: ink),
                        const SizedBox(height: AppSpace.xs),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: onDone,
                              icon: const Icon(Icons.check_rounded),
                              label: Text(l10n.chronoRecordTipOk),
                            ),
                            const SizedBox(width: AppSpace.s),
                            Text(
                              l10n.chronoRecordTipCount(shown, AppPreferences.cameraRecordTipTimes),
                              style: ink.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // El tiempo que le queda.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: 0),
              duration: AppDuration.toastLong,
              builder: (context, value, _) => Container(
                height: CameraOverlaySize.tipBar,
                color: scheme.surfaceContainerHighest,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: value,
                  child: ColoredBox(color: scheme.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Scrim extends StatelessWidget {
  const _Scrim({required this.child, this.padding = CameraOverlaySize.scrimPadding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: CameraOverlayColors.scrim, borderRadius: BorderRadius.circular(AppRadius.field)),
    child: Padding(padding: padding, child: child),
  );
}

/// El logo, siempre visible: sale en el video (la 2.3.1 lo ponía arriba a la izquierda).
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => _Scrim(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/brand/logo_blue.png',
          height: CameraOverlaySize.logo,
          color: CameraOverlayColors.ink,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: AppSpace.xs),
        Text('EQUITIME', style: ChronoText.cameraLogo.copyWith(color: CameraOverlayColors.ink)),
      ],
    ),
  );
}

class _Clock extends StatelessWidget {
  const _Clock({required this.chrono, required this.caption});

  final ChronometerController chrono;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Scrim(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(clockText(chrono.elapsedMs), style: ChronoText.cameraClock.copyWith(color: CameraOverlayColors.ink)),
          const SizedBox(height: CameraOverlaySize.tightGap),
          Text(
            l10n.chronoCameraCaption(caption, trackStartText(l10n, chrono.start)),
            style: ChronoText.cameraNote.copyWith(color: CameraOverlayColors.ink),
          ),
        ],
      ),
    );
  }
}

/// Todos los lapsos, del más nuevo al más viejo, en columnas alineadas, con la marca de la raya, +⅛ y +¼ (eAuction).
class _Laps extends StatelessWidget {
  const _Laps({required this.chrono});

  final ChronometerController chrono;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ink = ChronoText.cameraLaps.copyWith(color: CameraOverlayColors.ink);
    final dim = ChronoText.cameraGesture.copyWith(color: CameraOverlayColors.inkDim);
    Widget cell(String text, double width, TextStyle style, {TextAlign align = TextAlign.right}) => SizedBox(
      width: width,
      child: Text(text, textAlign: align, maxLines: 1, style: style),
    );
    String mark(TrackPoleLabel? label) => switch (label) {
      TrackPoleWire() => l10n.chronoTrackWire,
      TrackPoleAfterWire(:final eighths) => eighths == 1 ? '+⅛' : '+¼',
      _ => '',
    };
    return _Scrim(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              cell(l10n.lapsHeaderLap, CameraOverlaySize.lapColumn, dim, align: TextAlign.left),
              cell(l10n.lapsHeaderPartial, CameraOverlaySize.timeColumn, dim),
              cell(l10n.lapsHeaderTotal, CameraOverlaySize.totalColumn, dim),
            ],
          ),
          for (final row in chrono.rows)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                cell('${row.number} ${mark(row.mark)}', CameraOverlaySize.lapColumn, ink, align: TextAlign.left),
                cell(formatLapTime(row.splitMs), CameraOverlaySize.timeColumn, ink),
                cell(formatLapTime(row.totalMs), CameraOverlaySize.totalColumn, ink),
              ],
            ),
        ],
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({
    required this.shooting,
    required this.ready,
    required this.audio,
    required this.onPhoto,
    required this.onClose,
    required this.live,
    this.onRecord,
    this.onToggleAudio,
  });

  final Widget live;
  final bool shooting;
  final bool ready;
  final bool audio;
  final VoidCallback onPhoto;
  final VoidCallback onClose;
  final VoidCallback? onRecord;
  final VoidCallback? onToggleAudio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onRecord != null) ...[
          _RoundButton(
            semanticLabel: l10n.chronoRecord,
            color: CameraOverlayColors.record,
            onPressed: ready ? onRecord : null,
            child: const Icon(Icons.fiber_manual_record_rounded, color: CameraOverlayColors.ink),
          ),
          const SizedBox(height: AppSpace.s),
        ],
        _RoundButton(
          semanticLabel: l10n.chronoCameraPhoto,
          onPressed: ready && !shooting ? onPhoto : null,
          child: shooting
              ? const AppSpinner(color: CameraOverlayColors.ink)
              : const Icon(Icons.photo_camera_outlined, color: CameraOverlayColors.ink),
        ),
        if (onToggleAudio != null) ...[
          const SizedBox(height: AppSpace.s),
          _RoundButton(
            semanticLabel: audio ? l10n.chronoRecordAudioOn : l10n.chronoRecordAudioOff,
            onPressed: onToggleAudio,
            child: Icon(audio ? Icons.mic_rounded : Icons.mic_off_rounded, color: CameraOverlayColors.ink),
          ),
        ],
        const SizedBox(height: AppSpace.s),
        live,
        const SizedBox(height: AppSpace.s),
        _RoundButton(
          semanticLabel: l10n.chronoCameraClose,
          onPressed: onClose,
          child: const Icon(Icons.close_rounded, color: CameraOverlayColors.ink),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.semanticLabel, required this.child, this.onPressed, this.color});

  final String semanticLabel;
  final Widget child;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    child: Material(
      color: color ?? CameraOverlayColors.scrim,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox.square(
          dimension: CameraOverlaySize.button,
          child: Center(child: child),
        ),
      ),
    ),
  );
}

/// «EN VIVO» entre los botones de la cámara: rojo y con aro cuando transmite.
class _LiveRoundButton extends StatelessWidget {
  const _LiveRoundButton({required this.on, required this.viewers, required this.onPressed});

  final bool on;
  final int viewers;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: on ? Border.all(color: CameraOverlayColors.outline, width: AppSize.focusBorderWidth) : null,
      ),
      child: _RoundButton(
        semanticLabel: on ? l10n.liveWithWatching(viewers) : l10n.liveButtonOff,
        color: on ? AppPalette.live : null,
        onPressed: onPressed,
        child: const Icon(liveIcon, color: CameraOverlayColors.ink),
      ),
    );
  }
}

class _Zoom extends StatelessWidget {
  const _Zoom({
    required this.levels,
    required this.value,
    required this.powerful,
    required this.canSwitch,
    required this.onPick,
    required this.onSwitch,
  });

  final List<double> levels;
  final double value;
  final bool powerful;
  final bool canSwitch;
  final void Function(double level) onPick;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // La pastilla activa es la más cercana al zoom de ahora (también tras un pellizco).
    final nearest = levels.reduce((a, b) => (a - value).abs() <= (b - value).abs() ? a : b);
    return _Scrim(
      padding: const EdgeInsets.all(AppSpace.xs),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final level in levels)
              _Pill(label: zoomLabel(level), selected: level == nearest, onTap: () => onPick(level)),
            if (canSwitch) ...[
              const SizedBox(width: AppSpace.xs),
              _Pill(
                label: powerful ? l10n.chronoZoomPrecise : l10n.chronoZoomPowerful,
                outlined: true,
                onTap: onSwitch,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap, this.selected = false, this.outlined = false});

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool outlined;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: CameraOverlaySize.pillHeight, minWidth: CameraOverlaySize.pillWidth),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
      decoration: BoxDecoration(
        color: selected ? CameraOverlayColors.pill : null,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: outlined ? Border.all(color: CameraOverlayColors.outline) : null,
      ),
      child: Text(
        label,
        style: ChronoText.cameraZoom.copyWith(color: selected ? CameraOverlayColors.pillInk : CameraOverlayColors.ink),
      ),
    ),
  );
}

/// La franja chica de manitos (maqueta 2, cuadro 4): siempre Comenzar, Lapso y Detener (o Guardar), con la que toca resaltada
/// y las demás tenues. Las manitos son las de la 2.3.1, como en la franja de abajo.
class _Gestures extends StatelessWidget {
  const _Gestures({required this.chrono, required this.autosave});

  final ChronometerController chrono;
  final bool autosave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phase = chrono.phase;
    final stopped = phase == ChronometerPhase.stopped;
    final items = [
      (ChronoGesture.tap, l10n.chronoGestureStart, phase == ChronometerPhase.ready),
      (ChronoGesture.tap, l10n.chronoGestureLap, phase == ChronometerPhase.running && !chrono.isFull),
      stopped
          ? (ChronoGesture.swipeDown, l10n.chronoGestureSave, true)
          : (
              ChronoGesture.swipeUp,
              autosave ? l10n.chronoGestureSave : l10n.chronoGestureStop,
              phase == ChronometerPhase.running,
            ),
    ];
    return _Scrim(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, (gesture, label, on)) in items.indexed) ...[
            if (index > 0) const SizedBox(width: AppSpace.s),
            GestureIcon(
              gesture,
              size: CameraOverlaySize.gestureIcon,
              color: on ? CameraOverlayColors.ink : CameraOverlayColors.inkDim,
            ),
            const SizedBox(width: CameraOverlaySize.tightGap),
            Text(
              label,
              style: ChronoText.cameraGesture.copyWith(
                color: on ? CameraOverlayColors.ink : CameraOverlayColors.inkDim,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// «● REC 0:42» mientras graba (guía 2.5.14 del App Store: una indicación clara de que se graba).
class _RecCounter extends StatelessWidget {
  const _RecCounter({required this.since});

  final DateTime since;

  @override
  Widget build(BuildContext context) {
    final seconds = DateTime.now().difference(since).inSeconds;
    final text = 'REC ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return _Scrim(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: CameraOverlaySize.recDot, color: CameraOverlayColors.record),
          const SizedBox(width: AppSpace.xs),
          Text(text, style: ChronoText.cameraZoom.copyWith(color: CameraOverlayColors.ink)),
        ],
      ),
    );
  }
}
