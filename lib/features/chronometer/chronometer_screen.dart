import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:volume_keys/volume_keys.dart';

import '../../app/router.dart';
import '../../app/shell/app_menu_drawer.dart';
import '../../app/shell/placeholder_screen.dart';
import '../../core/files/file_uploads.dart';
import '../../core/files/photo_library.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/platform/app_settings.dart';
import '../../core/session/session_controller.dart';
import '../../core/storage/preferences.dart';
import '../../design/tokens.dart';
import '../../design/track_tokens.dart';
import '../../design/widgets/app_menu_bar.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_button.dart';
import '../workouts/workout_files.dart';
import '../../design/widgets/app_pick_chip.dart';
import '../../design/widgets/app_record.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_swatch.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../audio/voice_recorder.dart';
import '../help/help_models.dart';
import '../help/help_viewer.dart';
import '../horses/horse_labels.dart';
import '../horses/horse_models.dart';
import '../horses/horses_providers.dart';
import '../horses/widgets/horse_widgets.dart';
import '../live/live_api.dart';
import '../live/live_broadcast.dart';
import '../live/live_now.dart';
import '../live/live_widgets.dart';
import '../more/chronometer_preferences.dart';
import '../workouts/widgets/workout_sheets.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workouts_api.dart';
import '../workouts/workouts_providers.dart';
import 'camera/camera_view.dart';
import 'camera/chrono_camera.dart';
import 'camera/screen_recorder.dart';
import 'chrono_format.dart';
import 'chrono_request.dart';
import 'chrono_services.dart';
import 'chrono_weather.dart';
import 'chronometer_controller.dart';
import 'track/horse_coat.dart';
import 'track/track_model.dart';
import 'track/track_view.dart';
import 'widgets/chrono_layout.dart';
import 'widgets/chrono_note_sheets.dart';
import 'widgets/chrono_scheduled.dart';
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
// Fase 2, el clima (maqueta del clima, entrega 1; doc 01, 9-Dic): un renglón bajo los botones de arriba (`chrono_weather.dart`).
// - listo y a la vista, se busca, y otra vez pasados 10 minutos. La primera vez, antes, la hoja previa de la ubicación;
// - al arrancar, el trabajo se queda con el clima de ese momento. Si no lo había, se reintenta hasta guardar (cada 30 s y al
//   volver la red) y el primero que llega es el del trabajo. Todos los caballos llevan el mismo, y el borrador lo conserva.
// Fase 4, la nota de voz y el comentario (maqueta 2, cuadros 2, 3, 6, 7 y 8): esperan con el cronómetro, con su insignia, y van
// a cada trabajo de la sesión al guardar (las notas por la cola de archivos, como «durante»). Sin el reloj corriendo, la nota
// se graba en su hoja; corriendo, sin hoja: el botón pasa a «Detener nota» y una franja roja muestra el tiempo; al detener el
// trabajo termina sola. El comentario no se abre corriendo. El borrador los guarda aunque el reloj no haya arrancado, y
// descartar el trabajo los descarta.
// Fase 5, la cámara (maqueta 2, cuadros 4 y 5; doc 01, 9-Dic, maqueta 2, punto 6), la de eAuction 2.0 (`camera/`): en
// vertical, bajo la cabecera y sin la barra de abajo; en horizontal, a pantalla completa. Arrancar con la cámara abierta empieza
// a grabar la pantalla, y detener el trabajo detiene la grabación; el cronómetro nunca espera al video. Las fotos y los videos
// esperan con el cronómetro, como las notas, y van públicos a cada trabajo de la sesión al guardar (la 2.3.1, inventario 02).
// La cámara se cierra al dejar de verse la pestaña; el botón atrás la cierra antes que nada.
// Fase 7, en vivo (maqueta del 12-Dic, cuadros 4 a 8; `live/live_broadcast.dart`): el botón junto al clima y en la cámara. Cada cambio
// avisa a la transmisión, que saca su foto y la manda; el cronómetro nunca la espera. Guardar la apaga sola; descartar borra sus fotos
// y notas; retomar sigue la misma.
/// El reloj del cronómetro: en la app, un `Stopwatch` que empieza en [offset] (lo que ya llevaba un trabajo que se
/// retoma); las pruebas lo cambian por uno falso.
final chronoClockProvider = Provider<ChronoClock Function(Duration offset)>(
  (ref) =>
      (offset) => StopwatchClock(offset: offset),
);

enum _ExitChoice { save, discard }

enum _ResumeChoice { resume, save, discard }

enum _Recording { idle, starting, recording, saving }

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
  // El agendado que se cronometra (fase 6): caballo → id del agendado ('' sin caballo), y su fecha local para la franja. Al
  // guardar, cada caballo que sigue en la lista lo deja hecho; el que se quitó sigue agendado y el agregado es un trabajo nuevo.
  Map<String, String> _scheduled = const {};
  String? _scheduledAt;
  // El pedido de abrir con algo puesto (la ficha, el Calendario) se toma después de la hoja de retomar.
  bool _resumeDone = false;
  late final ProviderSubscription<ChronoRequest?> _requestHold = ref.listenManual(chronoRequestProvider, (_, next) {
    if (next != null) scheduleMicrotask(_takeRequest);
  });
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

  // El clima (fase 2). Se busca después de la hoja de retomar, para no encimar hojas.
  late final ChronoWeather _weather = ChronoWeather(ref.read(chronoLocationProvider), ref.read(workoutsApiProvider))
    ..addListener(_weatherChanged);
  // El clima del trabajo en curso: el del arranque, o el primero que llegó después. Null con el cronómetro listo.
  Map<String, Object?>? _workoutWeather;
  bool _weatherArmed = false;
  bool _askingLocation = false;
  Timer? _weatherTimer;
  late final ProviderSubscription<NetworkStatus> _networkHold = ref.listenManual(connectivityProvider, (
    previous,
    next,
  ) {
    if (NetworkStatus.recovered(previous, next)) scheduleMicrotask(_weatherTick);
  });
  // Al volver de los ajustes del teléfono (el permiso o la ubicación), se vuelve a mirar. `onResume` llega antes que
  // `onStateChange`: el primer plano se marca aquí para que el clima no lo vea todavía en segundo plano.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () {
      _foreground = true;
      _weatherTick(force: true);
    },
    onStateChange: _onAppState,
  );
  static const _weatherRetry = Duration(seconds: 30);

  // La transmisión en vivo (fase 7).
  late final LiveBroadcast _live = ref.read(liveBroadcastProvider.notifier);
  late final StreamSubscription<LiveEvent> _liveEvents = _live.events.listen(_onLiveEvent);

  // La nota y el comentario del trabajo (fase 4): rutas relativas en la espera del cronómetro.
  List<String> _notes = const [];
  ChronoComment? _comment;
  // La nota que se graba con el reloj corriendo, sin hoja (cuadro 8).
  ({VoiceRecorder recorder, String path})? _inlineNote;
  bool _noteStarting = false;
  // La nota que se está cerrando: guardar y grabar otra la esperan.
  Future<void>? _noteStopping;

  // La cámara (fase 5): las fotos y los videos esperan con el cronómetro, como las notas.
  List<({String path, String contentType, bool cellular})> _media = const [];
  bool _cameraOpen = false;
  _Recording _recording = _Recording.idle;
  late final ScreenRecorder _screenRecorder = ref.read(screenRecorderProvider);
  DateTime? _recordStart;
  bool _recordAudio = false;
  // El video que se está cerrando: guardar lo espera.
  Future<void>? _videoStopping;
  // La ayuda «grabar antes de la salida» que se ve ahora (la vez, de 1 a 3), y su reloj para irse sola.
  int? _recordTip;
  Timer? _recordTipTimer;

  // Los botones de volumen (fase 3; el plugin y la regla de eAuction 2.0): subir es tocar; bajar, deslizar. Escuchan solo con
  // la preferencia encendida, el trabajo sin terminar, la cámara cerrada (Luis, 10-Dic; en iOS, devolver el volumen corta la
  // grabación) y el cronómetro a la vista con la app en primer plano: la pestaña vive siempre y, sin esto, subir el volumen en
  // Caballos arrancaría un trabajo. Con una hoja encima, la pulsación no cuenta.
  //
  // El primer segundo tras empezar a escuchar no cuenta (eAuction, 14-Nov): en iOS el plugin mueve el volumen a su punto de
  // partida, y ese movimiento, si llega tarde, se leería como «subir» y arrancaría el trabajo.
  static const _volumeSettle = Duration(seconds: 1);
  final _volumeSince = Stopwatch();
  StreamSubscription<VolumeKey>? _volume;
  bool _foreground = true;
  late final ProviderSubscription<bool> _volumePrefHold = ref.listenManual(
    chronometerPreferencesProvider.select((prefs) => prefs.useVolumeButtons),
    (_, _) => _syncVolumeKeys(),
  );

  @override
  void initState() {
    super.initState();
    final prefs = _prefs;
    _surface = prefs.workoutSurface;
    _raceColor = prefs.workoutColor;
    _soundsHold;
    _networkHold;
    _lifecycle;
    _volumePrefHold;
    _requestHold;
    _live.attach(_liveFrame);
    _liveEvents;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _offerResume();
      if (!mounted) return;
      // Sin nada que retomar ni guardar, la transmisión que quedó abierta se cierra.
      if (_chrono.phase == ChronometerPhase.ready && !_saving) _live.release();
      _resumeDone = true;
      _takeRequest();
      _weatherArmed = true;
      _weatherTimer = Timer.periodic(_weatherRetry, (_) => _weatherTick());
      _weatherTick(force: true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.getValuesNotifier(context);
    if (!identical(visible, _visible)) {
      _visible?.removeListener(_onVisibility);
      _visible = visible..addListener(_onVisibility);
    }
    _syncAwake();
    _syncVolumeKeys();
    _syncOrientation();
  }

  // El aviso llega mientras se construye la pestaña: el clima se busca justo después, porque buscar repinta.
  void _onVisibility() {
    _syncAwake();
    _syncVolumeKeys();
    _syncOrientation();
    scheduleMicrotask(() => _weatherTick(force: true));
    // En otra pestaña o bajo otra pantalla, la cámara no sigue abierta.
    if (!_isVisible && _cameraOpen) scheduleMicrotask(() => unawaited(_closeCamera()));
  }

  @override
  void dispose() {
    // Una grabación a medias se detiene; la orientación vuelve a quedar libre.
    if (_recording == _Recording.recording) {
      unawaited(_screenRecorder.stop().then((_) {}, onError: (_) {}));
    }
    if (_recording == _Recording.recording || (_orientation?.isNotEmpty ?? false)) {
      unawaited(SystemChrome.setPreferredOrientations(const []));
    }
    // Una nota a medias se cierra para soltar el micrófono.
    if (_inlineNote case final note?) {
      unawaited(() async {
        try {
          await note.recorder.stop();
        } catch (_) {}
        await releaseRecorder(note.recorder);
      }());
    }
    _live.detach();
    unawaited(_liveEvents.cancel());
    _visible?.removeListener(_onVisibility);
    _weatherTimer?.cancel();
    _networkHold.close();
    _lifecycle.dispose();
    _volumePrefHold.close();
    _requestHold.close();
    unawaited(_volume?.cancel());
    _weather
      ..removeListener(_weatherChanged)
      ..dispose();
    _ticker.dispose();
    _recordTipTimer?.cancel();
    _sounds.silence();
    _soundsHold.close();
    if (_awakeOn) unawaited(_awake.disable());
    _chrono
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    ref.read(chronoPhaseProvider.notifier).set(_chrono.phase);
    _live.poke();
  }

  ChronometerController _newChrono(TrackStart start) =>
      ChronometerController(start: start, clock: ref.read(chronoClockProvider)(Duration.zero))..addListener(_changed);

  // Cambia el cronómetro por otro (limpio después de guardar, o el retomado).
  void _replaceChrono(ChronometerController next) {
    setState(() {
      _chrono
        ..removeListener(_changed)
        ..dispose();
      _chrono = next..addListener(_changed);
      _workoutWeather = null;
    });
    ref.read(chronoPhaseProvider.notifier).set(next.phase);
    _syncVolumeKeys();
  }

  void _onAppState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    // En segundo plano los relojes se detienen: al volver, quienes miran se ponen al día ya.
    if (_foreground) _live.poke();
    _syncVolumeKeys();
  }

  void _syncVolumeKeys() {
    final wanted =
        _prefs.useVolumeButtons &&
        _chrono.phase != ChronometerPhase.finished &&
        !_cameraOpen &&
        _isVisible &&
        _foreground;
    if (wanted && _volume == null) {
      _volumeSince
        ..reset()
        ..start();
      _volume = ref.read(volumePressesProvider)().listen(_onVolumeKey);
      debugPrint('Chronometer => volumen: escucha');
    } else if (!wanted && _volume != null) {
      unawaited(_volume!.cancel());
      _volume = null;
      debugPrint('Chronometer => volumen: deja de escuchar');
    }
    // Diagnóstico de la fase 3 (Luis, 10-Dic: en Android no arrancaba): por qué escucha o no.
    if (kDebugMode && wanted != _volumeWantedLogged) {
      _volumeWantedLogged = wanted;
      debugPrint(
        'Chronometer => volumen ${wanted ? 'sí' : 'no'} (preferencia ${_prefs.useVolumeButtons}, fase ${_chrono.phase.name}, '
        'cámara $_cameraOpen, a la vista $_isVisible, primer plano $_foreground)',
      );
    }
  }

  bool? _volumeWantedLogged;

  // Vertical sin la cámara (Luis, 10-Dic, opción A: en horizontal el cuerpo no cabe y desplazar chocaría con los gestos). Con la
  // cámara abierta gira libre (pantalla completa); grabando, la orientación la fija la grabación; en otra pestaña o bajo otra
  // pantalla, queda libre para el resto de la app.
  List<DeviceOrientation>? _orientation;

  void _syncOrientation() {
    if (_recording != _Recording.idle) return;
    final wanted = _isVisible && !_cameraOpen ? const [DeviceOrientation.portraitUp] : const <DeviceOrientation>[];
    if (listEquals(wanted, _orientation)) return;
    _orientation = wanted;
    unawaited(SystemChrome.setPreferredOrientations(wanted));
  }

  void _onVolumeKey(VolumeKey key) {
    if (!mounted) return;
    debugPrint('Chronometer => volumen ${key.name} (${_chrono.phase.name}, ${_volumeSince.elapsedMilliseconds} ms)');
    if (_volumeSince.elapsed < _volumeSettle) {
      debugPrint('Chronometer => volumen ${key.name} ignorado (${_volumeSince.elapsedMilliseconds} ms tras escuchar)');
      return;
    }
    if (!_onTop) return;
    _act(key == VolumeKey.up ? _chrono.tap : () => _chrono.volumeDown(autosave: _prefs.isSaveOnStop));
  }

  // Sin nada encima: ni una hoja ni otra pantalla, en ninguno de los navegadores (las hojas van en el de la raíz).
  bool get _onTop {
    var route = ModalRoute.of(context);
    var navigator = Navigator.maybeOf(context);
    while (true) {
      if (route != null && !route.isCurrent) return false;
      if (navigator == null) return true;
      route = ModalRoute.of(navigator.context);
      navigator = navigator.context.findAncestorStateOfType<NavigatorState>();
    }
  }

  bool get _isVisible => _visible?.value.enabled ?? true;

  // Decide si buscar el clima (cada 30 s, al verse, al volver la red o de los ajustes). Listo y a la vista: si está viejo o
  // nunca se tuvo; la primera vez, antes, la hoja previa. Con un trabajo en curso sin clima: siempre, hasta guardarlo.
  // Con la app en segundo plano, nunca: el sistema no da la ubicación y solo gastaría batería; al volver se busca (Luis,
  // 11-Dic, 360_UBICACION_CLIMA_20261211). Solo el reloj de 30 s y la vuelta de la red respetan el freno de la ubicación tras
  // un corte; verse, volver a la app y arrancar el trabajo lo intentan al momento ([force]).
  void _weatherTick({bool force = false}) {
    if (!mounted || !_weatherArmed || !_foreground || _weather.busy || _askingLocation) return;
    if (_chrono.phase == ChronometerPhase.ready) {
      if (!_isVisible) return;
      if (!_store.locationAsked) {
        unawaited(_askLocationOnce());
        return;
      }
      final problem = _weather.result?.problem;
      if (_weather.isStale || (problem != null && problem.canFix)) unawaited(_weather.refresh(force: force));
      return;
    }
    if (_workoutWeather == null) unawaited(_weather.refresh(force: force));
  }

  // La hoja previa (maqueta del clima, cuadro 1): una sola vez por teléfono, con el cronómetro listo y a la vista, nunca
  // corriendo. Si el permiso ya está dado, o no se puede pedir, no sale.
  Future<void> _askLocationOnce() async {
    _askingLocation = true;
    try {
      final access = await _weather.status();
      if (!mounted) return;
      final onTop = ModalRoute.of(context)?.isCurrent ?? true;
      if (access != LocationAccess.denied) {
        if (access == LocationAccess.granted) await _store.setLocationAsked();
        unawaited(_weather.refresh(force: true));
        return;
      }
      if (_chrono.phase != ChronometerPhase.ready || !_isVisible || !onTop) return;
      await _store.setLocationAsked();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final allow = await showAppSheet<bool>(
        context: context,
        builder: (sheet) => AppSheetBody(
          title: l10n.locationAskTitle,
          message: l10n.locationAskSubtitle,
          leading: const AppSheetIcon(Icons.place_outlined),
          children: [
            Text(l10n.locationAskBody, style: AppText.body.copyWith(color: sheet.colors.ink)),
            const SizedBox(height: AppSpace.m),
            AppButton(
              label: l10n.locationAskAllow,
              icon: Icons.place_outlined,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            const SizedBox(height: AppSpace.s),
            AppButton(
              label: l10n.locationAskLater,
              icon: Icons.close_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (allow ?? false) {
        await _weather.request();
      } else {
        await _weather.refresh(force: true);
      }
    } finally {
      _askingLocation = false;
    }
  }

  // Tocar el renglón sin clima: sin permiso, lo pide; negado para siempre o la ubicación apagada, abre los ajustes (al volver se
  // mira otra vez).
  Future<void> _fixWeather(WeatherProblem problem) async {
    if (problem == WeatherProblem.denied) {
      await _weather.request();
    } else {
      await ref.read(appSettingsProvider)();
    }
  }

  void _weatherChanged() {
    if (!mounted) return;
    final data = _weather.result?.data;
    if (_chrono.phase != ChronometerPhase.ready && _workoutWeather == null && data != null && !_weather.isStale) {
      _workoutWeather = data;
      _persist();
    }
    setState(() {});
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
        // El clima del arranque; si no lo hay o está viejo, se sigue buscando hasta guardar.
        _workoutWeather = _weather.isStale ? null : _weather.result?.data;
        if (_workoutWeather == null) _weatherTick(force: true);
        // Con la cámara abierta y sin grabar, arrancar el trabajo arranca la grabación (eAuction). El cronómetro ya corre:
        // nunca espera a la grabación ni al aviso del sistema.
        // Si no estaba grabando, al terminar el aviso del sistema sale la ayuda para grabar antes (doc 01, 9-Dic).
        if (_cameraOpen && _recording == _Recording.idle) unawaited(_startRecording().whenComplete(_offerRecordTip));
      case ChronometerEvent.stopped:
        _sounds.silence();
        _ticker.stop();
        if (_inlineNote != null) unawaited(_stopInlineNote());
        // Terminado el trabajo, la grabación se detiene y la cámara se cierra: vuelve el cronómetro, donde se guarda
        // deslizando hacia abajo o solo, si está encendido (Luis, 9-Dic).
        unawaited(_closeCamera());
      case ChronometerEvent.finished:
        _sounds.silence();
        _ticker.stop();
        if (_inlineNote != null) unawaited(_stopInlineNote());
        // Terminado el trabajo, la grabación se detiene y la cámara se cierra: vuelve el cronómetro, donde se guarda
        // deslizando hacia abajo o solo, si está encendido (Luis, 9-Dic).
        unawaited(_closeCamera());
      case ChronometerEvent.lap:
        break;
    }
    _persist();
    _syncAwake();
    _syncVolumeKeys();
    if (event == ChronometerEvent.finished) _saveRun = _save();
  }

  // El borrador para retomar: la foto del reloj y lo elegido. Terminado y aún sin guardar (la hoja de la distancia), queda
  // como detenido con todos sus lapsos. Solo se borra al guardar o descartar.
  void _persist() {
    // Todo cambio pasa por aquí: también avisa a la transmisión.
    _live.poke();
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
    // Sin reloj, el borrador solo hace falta para las notas, el comentario, las fotos y los videos.
    if (snapshot == null && _notes.isEmpty && _comment == null && _media.isEmpty) {
      if (chrono.phase == ChronometerPhase.ready) unawaited(_clearDraft());
      return;
    }
    final draft = ChronoDraft(
      snapshot: snapshot,
      horses: _horses,
      surface: _surface,
      raceColor: _raceColor,
      owner: _owner,
      weather: _workoutWeather,
      notes: _notes,
      comment: _comment,
      media: _media,
      scheduled: _scheduled,
      scheduledAt: _scheduledAt,
    );
    unawaited(_store.setChronoDraftJson(_owner, draft.encode()));
  }

  // Lo que ven quienes miran: la foto de este instante. Terminado y sin guardar todavía, para ellos está detenido.
  LiveFrame _liveFrame() {
    final chrono = _chrono;
    final comment = _comment;
    return LiveFrame(
      phase: switch (chrono.phase) {
        ChronometerPhase.ready => LivePhase.ready,
        ChronometerPhase.running => LivePhase.running,
        ChronometerPhase.stopped || ChronometerPhase.finished => LivePhase.stopped,
      },
      distance: chrono.start.distance,
      surface: _surface.code,
      customColor: '$_raceColor',
      elapsedMs: chrono.elapsedMs,
      lapsMs: chrono.totals,
      horses: [for (final id in _horses) (idHorse: id, idScheduled: _scheduled[id])],
      weather: chrono.phase == ChronometerPhase.ready ? _weather.result?.data : _workoutWeather,
      comment: comment?.text.trim() ?? '',
      commentVisible: comment?.visible ?? false,
      files: [
        for (final note in _notes) (path: note, contentType: 'audio/mp4'),
        // El video no va en vivo: llega al trabajo cuando termina de subir.
        for (final item in _media)
          if (item.contentType.startsWith('image/')) (path: item.path, contentType: item.contentType),
      ],
    );
  }

  // «EN VIVO»: encender es un toque; apagar pregunta (cuadro 7).
  Future<void> _onLive() async {
    if (_saving) return;
    final live = ref.read(liveBroadcastProvider);
    if (!live.on) {
      _live.turnOn();
      return;
    }
    final stop = await confirmStopLive(context, viewers: live.viewers, timing: _chrono.phase != ChronometerPhase.ready);
    if (stop && mounted) _live.turnOff();
  }

  // Corriendo, solo el aviso corto, y arriba: una hoja taparía los gestos y se perdería un lapso.
  Future<void> _onLiveEvent(LiveEvent event) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final running = _chrono.isRunning;
    void toast(String text, {IconData icon = liveIcon}) =>
        showAppToast(context, text, icon: icon, long: true, top: running && !_cameraOpen);
    switch (event) {
      case LiveStarted(:final notified):
        toast(l10n.liveStarted(notified));
      case LiveOffline():
        toast(l10n.liveOffline, icon: Icons.cloud_off_outlined);
      case LiveLost():
        toast(l10n.liveLost, icon: Icons.error_outline_rounded);
      case LiveNoAudience():
        if (running) {
          toast(l10n.liveNoAudienceTitle, icon: Icons.info_outline_rounded);
          return;
        }
        final all = ref.read(horsesProvider).value ?? const <HorseItem>[];
        await showLiveNoAudience(
          context,
          // Compartir es del Owner.
          shareable: all.where((horse) => _horses.contains(horse.id) && horse.level == AccessLevel.owner).firstOrNull,
        );
      case LiveNoHorse():
        if (!_canPick) {
          toast(l10n.liveNoHorseTitle, icon: Icons.info_outline_rounded);
          return;
        }
        if (await showLiveNoHorse(context) && mounted) await _pickHorses();
    }
  }

  // La cuenta que cronometra: cada una tiene su borrador.
  String? get _owner => ref.read(sessionProvider).user?.id;

  Future<void> _clearDraft() => _store.setChronoDraftJson(_owner, null);

  // Lo marcado se pierde, con sus notas y su comentario: el cronómetro queda limpio, con la misma salida.
  Future<void> _discard() async {
    _sounds.silence();
    _ticker.stop();
    await _cancelInlineNote();
    await _noteStopping;
    await _stopRecording();
    await _videoStopping;
    final files = [..._notes, for (final item in _media) item.path];
    _notes = const [];
    _comment = null;
    _media = const [];
    _live.discard();
    await ref.read(fileUploadsProvider).dropChronoFiles(files);
    if (!mounted) return;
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
    // Las notas y el comentario vuelven siempre, con lo elegido: nunca se pierden en silencio.
    setState(() {
      _notes = draft.notes;
      _comment = draft.comment;
      _media = draft.media;
      _horses = draft.horses;
      _surface = draft.surface;
      _raceColor = draft.raceColor;
      _scheduled = draft.scheduled;
      _scheduledAt = draft.scheduledAt;
    });
    final snapshot = draft.snapshot;
    if (snapshot == null) return;
    final laps = snapshot.totalsMs.length;
    final late = DateTime.now().difference(snapshot.startedAt) > ChronometerController.resumeWindow;
    if (late && laps == 0) {
      // No hay tiempos que ofrecer; si quedaron notas o comentario, el borrador sigue solo con ellos.
      _persist();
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
      if (draft.notes.isNotEmpty) l10n.chronoNotesN(draft.notes.length),
      if (draft.media.isNotEmpty) l10n.chronoMediaN(draft.media.length),
      if (draft.comment != null) l10n.chronoWithComment,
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
    final clock = ref.read(chronoClockProvider);
    if (choice == _ResumeChoice.resume) {
      final running = snapshot.wasRunning;
      _replaceChrono(
        ChronometerController.resume(
          snapshot,
          clock: clock(running ? DateTime.now().difference(snapshot.startedAt) : Duration.zero),
        ),
      );
      _workoutWeather = draft.weather;
      if (running) unawaited(_ticker.start());
      _syncAwake();
      _live.resume();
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
    _workoutWeather = draft.weather;
    _act(_chrono.swipeDown);
  }

  // «Nota» (cuadros 7 y 8): grabando, la detiene; con el reloj corriendo, graba sin hoja; si no, abre la hoja de grabar.
  Future<void> _onNoteTool() async {
    if (_inlineNote != null) {
      await _stopInlineNote();
      return;
    }
    // La anterior todavía se está guardando: la carpeta de grabar es una sola.
    await _noteStopping;
    if (!mounted) return;
    if (_chrono.isRunning) {
      await _startInlineNote();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final all = ref.read(horsesProvider).value ?? const <HorseItem>[];
    await showChronoNoteSheet(
      context,
      subtitle: _horsesLabel(l10n, _horses, all),
      onNote: (path, {required reachedLimit}) => unawaited(_keepNote(path, reachedLimit: reachedLimit)),
    );
  }

  Future<void> _startInlineNote() async {
    if (_noteStarting) return;
    _noteStarting = true;
    final l10n = AppLocalizations.of(context);
    final queue = ref.read(fileUploadsProvider);
    final recorder = ref.read(voiceRecorderProvider)();
    try {
      if (!await recorder.hasPermission()) {
        await releaseRecorder(recorder);
        if (mounted) {
          showAppToast(
            context,
            l10n.chronoNoteMicMissing,
            icon: Icons.mic_off_outlined,
            actionLabel: l10n.voiceOpenSettings,
            onAction: () => ref.read(appSettingsProvider)(),
          );
        }
        return;
      }
      final path = await queue.newRecordingPath();
      await recorder.start(path);
      if (!mounted) {
        await recorder.cancel();
        await releaseRecorder(recorder);
        return;
      }
      setState(() => _inlineNote = (recorder: recorder, path: path));
      // Si el trabajo se detuvo mientras arrancaba, la nota termina ya.
      if (!_chrono.isRunning) unawaited(_stopInlineNote());
    } catch (error) {
      debugPrint('chronometer.inlineNote => $error');
      await releaseRecorder(recorder);
      if (mounted) showAppToast(context, l10n.voiceStartFailed, icon: Icons.error_outline_rounded);
    } finally {
      _noteStarting = false;
    }
  }

  // Termina la nota sin hoja y la deja con el trabajo.
  Future<void> _stopInlineNote({bool reachedLimit = false}) {
    final note = _inlineNote;
    if (note == null) return _noteStopping ?? Future.value();
    setState(() => _inlineNote = null);
    return _noteStopping = () async {
      String? path;
      try {
        path = await note.recorder.stop();
      } catch (error) {
        debugPrint('chronometer.inlineNote.stop => $error');
      }
      await releaseRecorder(note.recorder);
      await _keepNote(path ?? note.path, reachedLimit: reachedLimit);
    }();
  }

  Future<void> _cancelInlineNote() async {
    final note = _inlineNote;
    if (note == null) return;
    setState(() => _inlineNote = null);
    try {
      await note.recorder.cancel();
    } catch (error) {
      debugPrint('chronometer.inlineNote.cancel => $error');
    }
    await releaseRecorder(note.recorder);
  }

  // Lo grabado pasa a la espera del cronómetro y cuenta en la insignia. Vacío o descartado, no entra.
  Future<void> _keepNote(String? path, {required bool reachedLimit}) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (path == null) {
      if (mounted) showAppToast(context, l10n.chronoNoteDiscarded, icon: Icons.delete_outline_rounded);
      return;
    }
    try {
      final file = File(path);
      if (!await file.exists() || await file.length() == 0) return;
      final held = await ref.read(fileUploadsProvider).holdChronoNote(path);
      if (!mounted) return;
      setState(() => _notes = [..._notes, held]);
      _persist();
      showAppToast(
        context,
        reachedLimit ? l10n.voiceLimitReached : l10n.chronoNoteKept,
        icon: Icons.check_circle_outline_rounded,
        long: reachedLimit,
      );
    } catch (error) {
      debugPrint('chronometer.keepNote => $error');
    }
  }

  // «Comentario» (cuadro 6): la hoja de la ficha; queda con el trabajo hasta guardar.
  Future<void> _onCommentTool() async {
    final l10n = AppLocalizations.of(context);
    final all = ref.read(horsesProvider).value ?? const <HorseItem>[];
    final choice = await showChronoCommentSheet(context, subtitle: _horsesLabel(l10n, _horses, all), current: _comment);
    if (choice == null || !mounted) return;
    setState(() => _comment = choice.comment);
    _persist();
    showAppToast(
      context,
      choice.comment == null ? l10n.chronoCommentRemoved : l10n.chronoCommentKept,
      icon: choice.comment == null ? Icons.delete_outline_rounded : Icons.check_circle_outline_rounded,
    );
  }

  void _onVerticalDragEnd(DragEndDetails details) => _onSwipe(details.primaryVelocity ?? 0);

  void _onSwipe(double velocity) {
    if (velocity < _swipeUpVelocity) _act(() => _chrono.swipeUp(autosave: _prefs.isSaveOnStop));
    if (velocity > _swipeDownVelocity) _act(_chrono.swipeDown);
  }

  // Abrir la cámara (cuadro 4). La primera vez, antes del aviso del sistema, la hoja dice para qué es (eAuction, como pide
  // Apple: un solo botón, Continuar).
  Future<void> _openCamera() async {
    if (!_store.cameraIntroShown) {
      final l10n = AppLocalizations.of(context);
      final go = await showAppSheet<bool>(
        context: context,
        builder: (sheet) => AppSheetBody(
          title: l10n.chronoCameraIntroTitle,
          message: l10n.chronoCameraIntroBody,
          leading: const AppSheetIcon(Icons.videocam_outlined),
          children: [
            AppButton(
              label: l10n.chronoCameraContinue,
              icon: Icons.arrow_forward_rounded,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
          ],
        ),
      );
      if (go != true || !mounted) return;
      await _store.setCameraIntroShown();
    }
    if (!mounted) return;
    // Android: el sonido de la app entra al video sin micrófono solo con el permiso del micrófono (lo exige el sistema; 360 del
    // audio del video, 9-Dic). Se pide aquí, antes de arrancar, y no en la salida. Si ya se dio (las notas), no pregunta.
    if (Platform.isAndroid) {
      final recorder = ref.read(voiceRecorderProvider)();
      try {
        await recorder.hasPermission();
      } catch (error) {
        debugPrint('ChronometerScreen.cameraAudioPermission => $error');
      } finally {
        await recorder.dispose();
      }
      if (!mounted) return;
    }
    setState(() => _cameraOpen = true);
    _syncVolumeKeys();
    _syncOrientation();
  }

  Future<void> _closeCamera() async {
    if (!_cameraOpen) return;
    await _stopRecording();
    if (!mounted) return;
    _hideRecordTip();
    setState(() => _cameraOpen = false);
    _syncVolumeKeys();
    _syncOrientation();
  }

  // La ayuda «Para no perder la salida» (maqueta de la cámara, entrega 2; doc 01, 9-Dic): al arrancar con la cámara abierta
  // sin estar grabando, 3 veces como mucho o hasta «Entendido». No detiene nada y se va sola.
  void _offerRecordTip() {
    if (!mounted || !_cameraOpen || !_store.cameraRecordTipDue) return;
    final shown = _store.cameraRecordTipShown + 1;
    unawaited(_store.setCameraRecordTipShown(shown));
    _recordTipTimer?.cancel();
    _recordTipTimer = Timer(AppDuration.toastLong, _hideRecordTip);
    setState(() => _recordTip = shown);
  }

  void _hideRecordTip() {
    _recordTipTimer?.cancel();
    _recordTipTimer = null;
    if (_recordTip == null) return;
    if (mounted) {
      setState(() => _recordTip = null);
    } else {
      _recordTip = null;
    }
  }

  void _dismissRecordTip() {
    unawaited(_store.dismissCameraRecordTip());
    _hideRecordTip();
  }

  // Grabar la pantalla: en la espera del cronómetro, en píxeles reales con el lado largo a lo sumo de 1920 (1080p), y con la
  // orientación fija mientras graba (el video no puede cambiar de forma a medias), como eAuction.
  Future<void> _startRecording() async {
    if (_recording != _Recording.idle) return;
    final l10n = AppLocalizations.of(context);
    final view = View.of(context);
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final physical = view.physicalSize;
    final scale = math.min(1.0, 1920 / math.max(physical.width, physical.height));
    int even(double value) => (value * scale).round() ~/ 2 * 2;
    debugPrint('ChronometerScreen => grabar: pide permiso');
    setState(() => _recording = _Recording.starting);
    _orientation = null;
    await SystemChrome.setPreferredOrientations(
      landscape
          ? const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
          : const [DeviceOrientation.portraitUp],
    );
    try {
      final folder = await ref.read(fileUploadsProvider).chronoDirectory();
      await _screenRecorder.start(
        folder: folder.path,
        name: '${DateTime.now().microsecondsSinceEpoch}_${math.Random().nextInt(1 << 32)}',
        audio: _recordAudio,
        width: even(physical.width),
        height: even(physical.height),
      );
      if (!mounted) return;
      debugPrint('ChronometerScreen => grabar: grabando');
      setState(() {
        _recording = _Recording.recording;
        _recordStart = DateTime.now();
      });
    } catch (error) {
      // Cualquier falla (también la carpeta) deja la grabación libre para intentarlo otra vez.
      debugPrint('ChronometerScreen.startRecording => $error');
      await SystemChrome.setPreferredOrientations(const []);
      if (!mounted) return;
      setState(() => _recording = _Recording.idle);
      _syncOrientation();
      final declined = error is ScreenRecordException && error.problem == ScreenRecordProblem.declined;
      showAppToast(
        context,
        declined ? l10n.chronoRecordDeclined : l10n.chronoRecordFailed,
        icon: Icons.error_outline_rounded,
      );
    }
  }

  // Detener y guardar el video: queda con el trabajo, como las notas.
  Future<void> _stopRecording() {
    if (_recording != _Recording.recording) return _videoStopping ?? Future.value();
    setState(() => _recording = _Recording.saving);
    return _videoStopping = () async {
      String? message;
      try {
        final path = await _screenRecorder.stop();
        final name = File(path).uri.pathSegments.last;
        final queue = ref.read(fileUploadsProvider);
        final folder = await queue.chronoDirectory();
        // El paquete graba donde se le pidió; si lo dejó en otra carpeta, se trae a la espera.
        final relative = File(path).parent.path == folder.path
            ? queue.chronoRelative(name)
            : await queue.holdChronoFile(path, extension: 'mp4', move: true);
        final held = File('${folder.path}/${relative.split('/').last}');
        // Una vez en las fotos del teléfono (maqueta del cronómetro, entrega 2; como eAuction).
        final copied = await ref.read(photoLibraryProvider).saveFile(held.path, video: true);
        // Grande y con datos móviles: se pregunta una vez, como eAuction (la 1.0, «Archivo grande»). Con Wi-Fi sube solo;
        // «Dejar sin subir» no lo pierde: espera al Wi-Fi.
        var cellular = false;
        final size = await held.length();
        // La preferencia de este teléfono (doc 01, 9-Dic) decide si se pregunta.
        if (size > bigFileBytes && !await ref.read(networkProbeProvider).onWifi() && mounted) {
          cellular = switch (ref.read(bigVideoUploadProvider)) {
            BigVideoUpload.ask => await confirmChronoBigUpload(context, size),
            BigVideoUpload.always => true,
            BigVideoUpload.wifiOnly => false,
          };
        }
        if (mounted) {
          setState(() => _media = [..._media, (path: relative, contentType: 'video/mp4', cellular: cellular)]);
          _persist();
          final l10n = AppLocalizations.of(context);
          message = copied ? l10n.chronoVideoKept : l10n.chronoPhoneCopyFailed;
        }
      } catch (error) {
        debugPrint('ChronometerScreen.stopRecording => $error');
        if (mounted) message = AppLocalizations.of(context).chronoVideoFailed;
      } finally {
        await SystemChrome.setPreferredOrientations(const []);
        if (mounted) {
          setState(() {
            _recording = _Recording.idle;
            _recordStart = null;
          });
          _syncOrientation();
          if (message case final text?) showAppToast(context, text);
        }
      }
    }();
  }

  // No se abrió: sin permiso, la hoja ofrece los ajustes del teléfono; si falló, se avisa.
  Future<void> _onCameraProblem(ChronoCameraProblem problem) async {
    await _closeCamera();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (problem == ChronoCameraProblem.unavailable) {
      showAppToast(context, l10n.chronoCameraUnavailable, icon: Icons.error_outline_rounded);
      return;
    }
    final open = await showAppSheet<bool>(
      context: context,
      builder: (sheet) => AppSheetBody(
        title: l10n.chronoCameraDeniedTitle,
        message: l10n.chronoCameraDeniedBody,
        leading: const AppSheetIcon(Icons.no_photography_outlined, destructive: true),
        children: [
          AppButton(
            label: l10n.chronoCameraOpenSettings,
            icon: Icons.settings_outlined,
            onPressed: () => Navigator.of(sheet).pop(true),
          ),
          const SizedBox(height: AppSpace.s),
          AppButton(
            label: l10n.cancel,
            icon: Icons.close_rounded,
            variant: AppButtonVariant.outline,
            onPressed: () => Navigator.of(sheet).pop(false),
          ),
        ],
      ),
    );
    if (open == true) await ref.read(appSettingsProvider)();
  }

  // La foto: queda con el trabajo, en JPEG o PNG según sus bytes.
  Future<void> _onPhoto(String path) async {
    final l10n = AppLocalizations.of(context);
    try {
      if (path.isEmpty) throw StateError('sin foto');
      final file = File(path);
      final head = await file.openRead(0, 16).fold<List<int>>([], (all, chunk) => all..addAll(chunk));
      final kind = sniffMedia(head);
      if (kind == null || !kind.contentType.startsWith('image/')) throw StateError('no es foto');
      // Una vez en las fotos del teléfono, antes de pasarla a la espera (como eAuction).
      final copied = await ref.read(photoLibraryProvider).saveFile(path, video: false);
      final relative = await ref.read(fileUploadsProvider).holdChronoFile(path, extension: kind.extension);
      if (!mounted) return;
      setState(() => _media = [..._media, (path: relative, contentType: kind.contentType, cellular: false)]);
      _persist();
      showAppToast(
        context,
        copied ? l10n.chronoPhotoKept : l10n.chronoPhoneCopyFailed,
        icon: copied ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
      );
    } catch (error) {
      debugPrint('ChronometerScreen.photo => $error');
      if (mounted) showAppToast(context, l10n.chronoPhotoFailed, icon: Icons.error_outline_rounded);
    }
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

  // Toma el pedido de abrir con algo puesto. Solo en reposo: con un trabajo en curso no se pisa nada, y se avisa.
  void _takeRequest() {
    if (!mounted || !_resumeDone) return;
    final request = ref.read(chronoRequestProvider.notifier).take();
    if (request == null) return;
    if (_chrono.phase != ChronometerPhase.ready || _cameraOpen) {
      showAppToast(context, AppLocalizations.of(context).chronoBusy);
      return;
    }
    if (request.scheduled case final entry?) {
      _loadScheduled(entry);
      return;
    }
    setState(() {
      _horses = request.horses;
      _scheduled = const {};
      _scheduledAt = null;
    });
    _persist();
  }

  // Carga un agendado (entrega 1, cuadro 5): sus caballos que puedo cronometrar, la distancia y, si es mío, su comentario.
  // El comentario de otro se queda en su trabajo: no se copia como mío.
  void _loadScheduled(CalendarEntry entry) {
    final items = entry.trainable;
    if (items.isEmpty || _chrono.phase != ChronometerPhase.ready) return;
    final first = items.first;
    final text = first.workout.comments.trim();
    setState(() {
      _horses = [for (final item in items) ?item.workout.idHorse];
      _scheduled = {for (final item in items) item.workout.idHorse ?? '': item.id};
      _scheduledAt = first.workout.date;
      if (first.mine && text.isNotEmpty) _comment = ChronoComment(text: text, visible: first.workout.isVisibleComments);
    });
    final start = TrackStart.fromDistance(first.workout.distance);
    if (start != _chrono.start) _replaceChrono(_newChrono(start));
    _persist();
    showAppToast(context, AppLocalizations.of(context).chronoScheduledBandHint);
  }

  // La ✕ del botón: queda un trabajo normal, con lo elegido.
  void _dropScheduled() {
    setState(() {
      _scheduled = const {};
      _scheduledAt = null;
    });
    _persist();
  }

  // Guarda lo terminado: confirma la distancia si hace falta, crea un trabajo por caballo (o uno sin caballo) y deja el
  // cronómetro limpio. El guardado es local: no falla por falta de red; la cola lo sube.
  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    try {
      // La nota y el video que se cerraban al detener entran en este trabajo.
      await _noteStopping;
      await _videoStopping;
      if (!mounted) return;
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
      // El comentario va dentro de cada trabajo nuevo, como el del dueño en la ficha (`comments` e `isVisibleComments`).
      final comment = _comment;
      final ids = await ref
          .read(workoutsActionsProvider)
          .createTimed(
            startedAt: startedAt,
            lapTotalsMs: chrono.totals,
            horses: horses,
            scheduled: _scheduled,
            fields: {
              'surface': _surface.code,
              'distance': start.distance,
              'workoutType': 'Breezing',
              'trackCondition': 'good',
              'customColor': '$_raceColor',
              'isCalendar': 0,
              if (horses.length > 1) 'sessionId': const Uuid().v4(),
              'actualDistanceFurlongs': ?actual,
              'weatherData': ?_workoutWeather,
              if (comment != null) ...{'comments': comment.text.trim(), 'isVisibleComments': comment.visible},
            },
          );
      // En vivo: lo que ya subió lo copia el servidor, y quienes miraban reciben el trabajo. Guardar la apaga, sin preguntar.
      final uploaded = _live.uploaded;
      _live.finish([for (final (index, id) in horses.indexed) (idHorse: id, idWorkout: ids[index])]);
      // Las notas, a cada trabajo de la sesión por la cola de archivos, que espera a que el trabajo exista en la nube.
      final notes = _notes;
      final idUser = _owner;
      final media = _media;
      if (idUser != null && (notes.isNotEmpty || media.isNotEmpty)) {
        final queue = ref.read(fileUploadsProvider);
        await queue.queueChronoNotes(idUser: idUser, idWorkouts: ids, notes: notes, live: uploaded);
        await queue.queueChronoMedia(idUser: idUser, idWorkouts: ids, media: media, live: uploaded);
        ref.read(fileUploadControllerProvider.notifier).kick();
      }
      _notes = const [];
      _comment = null;
      _media = const [];
      _scheduled = const {};
      _scheduledAt = null;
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
    // «Agendados de hoy» (entrega 2, cuadro 5): solo en reposo y sin un agendado cargado.
    final today = ref.watch(todayScheduledProvider);
    final live = ref.watch(liveBroadcastProvider);
    final resting = chrono.phase == ChronometerPhase.ready;
    // «En vivo ahora»: en reposo y sin transmitir yo.
    final watching = resting && !live.on;
    final lives = watching ? ref.watch(liveNowProvider).length : 0;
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
      (
        AppNavItem(icon: Icons.photo_camera_outlined, label: l10n.chronometerToolCamera, badge: _media.length),
        () => unawaited(_openCamera()),
      ),
      (
        AppNavItem(
          icon: _inlineNote == null ? Icons.mic_none_rounded : Icons.stop_rounded,
          label: _inlineNote == null ? l10n.chronometerToolNote : l10n.chronoNoteStop,
          badge: _notes.length,
          alert: _inlineNote != null,
        ),
        () => unawaited(_onNoteTool()),
      ),
      (
        AppNavItem(
          icon: Icons.chat_bubble_outline_rounded,
          label: l10n.chronometerToolComment,
          enabled: !running,
          badge: _comment == null ? 0 : 1,
        ),
        () => unawaited(_onCommentTool()),
      ),
      (
        AppNavItem(icon: Icons.settings_outlined, label: l10n.chronometerToolSettings, enabled: !running),
        () => context.push(AppRoutes.chronometerSettings),
      ),
    ];
    final unsaved = chrono.hasUnsavedLaps || running;
    final clockScale = (MediaQuery.textScalerOf(context).scale(AppText.body.fontSize!) / AppText.body.fontSize!).clamp(
      1.0,
      chrono.rows.isEmpty ? ChronoText.clockMaxScale : ChronoText.tableMaxScale,
    );
    final cameraFull = _cameraOpen && MediaQuery.orientationOf(context) == Orientation.landscape;
    return PopScope(
      // Con la cámara abierta, atrás la cierra; si no, pregunta si hay lapsos sin guardar.
      canPop: !unsaved && !_cameraOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_cameraOpen) {
          unawaited(_closeCamera());
          return;
        }
        unawaited(_onBack());
      },
      child: Scaffold(
        backgroundColor: colors.screen,
        drawer: const AppMenuDrawer(current: AppMenuDestination.chronometer),
        // Corriendo, el menú no se abre deslizando desde el borde: ese gesto sería un lapso perdido. Con lapsos sin guardar,
        // tampoco: se abre con ☰, que antes pregunta.
        drawerEnableOpenDragGesture: !unsaved,
        appBar: cameraFull
            ? null
            : AppMenuBar(
                title: l10n.navChronometer,
                menuLabel: l10n.menuOpen,
                helpLabel: l10n.help,
                onHelp: () => openHelp(context, HelpTopic.chronometer),
                menuEnabled: !running,
                beforeMenu: _confirmExit,
              ),
        // Todo se ve sin desplazar, así que la letra grande del teléfono va al reloj y los lapsos; lo demás se queda en su tamaño.
        // Antes crecían los textos de apoyo, le quitaban el lugar al reloj y al doble lo desaparecían (Luis, 13-Dic). La cámara,
        // igual: sus cuadros son fijos y salen en el video.
        body: MediaQuery.withNoTextScaling(
          child: _cameraOpen
              ? ChronoCameraView(
                  chrono: chrono,
                  caption: first == null ? l10n.workoutNoHorse : horseName(l10n, first.name),
                  coat: HorseCoat.fromCoat(first?.coat ?? prefs.unassignedHorseColor),
                  surface: trackSurface(_surface.code),
                  raceColor: AppChronometerPalette.fromArgb(_raceColor),
                  autosave: prefs.isSaveOnStop,
                  onTap: () => _act(chrono.tap),
                  onSwipe: _onSwipe,
                  onPhoto: _onPhoto,
                  onClose: () => unawaited(_closeCamera()),
                  onProblem: (problem) => unawaited(_onCameraProblem(problem)),
                  recording: _recording == _Recording.recording,
                  savingVideo: _recording == _Recording.saving,
                  recordStart: _recordStart,
                  audio: _recordAudio,
                  onRecord: _recording == _Recording.idle ? () => unawaited(_startRecording()) : null,
                  onStopRecord: () => unawaited(_stopRecording()),
                  onToggleAudio: () => setState(() => _recordAudio = !_recordAudio),
                  onBackground: () => unawaited(_stopRecording()),
                  recordTip: _recordTip,
                  onRecordTipDone: _dismissRecordTip,
                  live: live.on,
                  liveViewers: live.viewers,
                  onLive: () => unawaited(_onLive()),
                )
              // Sin la cámara va en vertical (opción A). Al cerrar la cámara en horizontal, o al volver de otra pestaña girada, el
              // teléfono tarda un instante en girar: mientras tanto, el fondo vacío y no la pantalla cortada (Luis, 10-Dic, iPhone).
              : MediaQuery.orientationOf(context) == Orientation.landscape
              ? const SizedBox.expand()
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _act(chrono.tap),
                  onVerticalDragEnd: _onVerticalDragEnd,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, AppSpace.s),
                        // Los 8 lapsos se ven sin desplazar (eAuction, Luis, 13-Nov). El reloj pide su lugar primero (maqueta del reloj,
                        // 13-Dic): si falta, cede la pista y después la tabla (`ChronoLayout`).
                        child: LayoutBuilder(
                          builder: (context, constraints) => CustomMultiChildLayout(
                            delegate: ChronoLayout(
                              tableHeight: resting ? 0 : LapsTable.heightOf(chrono.lapsMax) * clockScale,
                            ),
                            children: [
                              LayoutId(
                                id: ChronoSlot.top,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Wrap(
                                      spacing: AppSpace.s,
                                      runSpacing: AppSpace.xs,
                                      children: [
                                        AppPickChip(
                                          leading: first == null
                                              ? Image.asset(
                                                  AppNavIcons.horse,
                                                  width: AppSize.iconM,
                                                  height: AppSize.iconM,
                                                )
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
                                          leading: Icon(
                                            Icons.landscape_outlined,
                                            size: AppSize.iconM,
                                            color: colors.primary,
                                          ),
                                          label: _surfaceName(l10n, _surface),
                                          onTap: _canPick ? _pickSurface : null,
                                        ),
                                        AppPickChip(
                                          leading: AppSwatch(
                                            color: AppChronometerPalette.fromArgb(_raceColor),
                                            size: AppSize.iconM,
                                          ),
                                          label: l10n.chronoTraceLabel,
                                          onTap: _canPick ? _pickColor : null,
                                        ),
                                        if (_scheduledAt case final at?)
                                          ChronoScheduledChip(
                                            date: DateTime.tryParse(at),
                                            onDrop: _canPick ? _dropScheduled : null,
                                          )
                                        else if (resting && today.isNotEmpty)
                                          ChronoTodayChip(count: today.length, onPick: _loadScheduled),
                                        if (lives > 0) LiveNowChip(count: lives),
                                      ],
                                    ),
                                    if (watching) const LiveNowPoller(),
                                    const SizedBox(height: AppSpace.xs),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _WeatherRow(
                                            result: _weather.result,
                                            busy: _weather.busy,
                                            workout: chrono.phase == ChronometerPhase.ready ? null : _workoutWeather,
                                            onFix: _fixWeather,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpace.s),
                                        LiveButton(
                                          on: live.on,
                                          viewers: live.viewers,
                                          onPressed: () => unawaited(_onLive()),
                                        ),
                                      ],
                                    ),
                                    if (_inlineNote case final note?) ...[
                                      const SizedBox(height: AppSpace.xs),
                                      _NoteStrip(
                                        key: ValueKey(note.path),
                                        recorder: note.recorder,
                                        onLimit: () => unawaited(_stopInlineNote(reachedLimit: true)),
                                        onInterrupted: () => unawaited(_stopInlineNote()),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              LayoutId(
                                id: ChronoSlot.track,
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
                              LayoutId(
                                id: ChronoSlot.line,
                                child: _StartLine(chrono: chrono),
                              ),
                              LayoutId(
                                id: ChronoSlot.clock,
                                child: _Clock(chrono: chrono, scale: clockScale),
                              ),
                              LayoutId(
                                id: ChronoSlot.table,
                                child: chrono.rows.isEmpty
                                    ? LapsTable(rows: chrono.rows, prefs: prefs)
                                    // Se arma más angosta y se agranda entera con la letra grande del teléfono.
                                    : FittedBox(
                                        alignment: Alignment.topCenter,
                                        child: SizedBox(
                                          width: constraints.maxWidth / clockScale,
                                          child: LapsTable(rows: chrono.rows, prefs: prefs, highlightNewest: running),
                                        ),
                                      ),
                              ),
                              LayoutId(
                                id: ChronoSlot.strip,
                                child: GestureStrip(
                                  phase: chrono.phase,
                                  isFull: chrono.isFull,
                                  autosave: prefs.isSaveOnStop,
                                  volumeKeys: prefs.useVolumeButtons,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        // Con la cámara abierta, la barra de abajo se oculta, como el pie de la 2.3.1.
        bottomNavigationBar: _cameraOpen
            ? null
            : AppNavBar(items: [for (final (item, _) in tools) item], onTap: (index) => tools[index].$2()),
      ),
    );
  }
}

String _surfaceName(AppLocalizations l10n, WorkoutSurface surface) => switch (surface) {
  WorkoutSurface.dirt => l10n.surfaceDirt,
  WorkoutSurface.turf => l10n.surfaceTurf,
  WorkoutSurface.artificial => l10n.surfaceArtificial,
};

/// El renglón del clima (maqueta del clima, cuadros 2 a 4). Con un trabajo en curso, el suyo y la hora en que se tomó; listo,
/// el de ahora. Sin clima dice por qué; si se puede arreglar, tiene borde y se toca.
class _WeatherRow extends StatelessWidget {
  const _WeatherRow({required this.result, required this.busy, required this.workout, required this.onFix});

  final WeatherResult? result;
  // La ruedita solo mientras se busca: antes de la primera búsqueda (con la hoja de retomar abierta) queda quieta.
  final bool busy;
  final Map<String, Object?>? workout;
  final Future<void> Function(WeatherProblem problem) onFix;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final style = AppText.label.copyWith(color: colors.muted);
    final data = workout ?? result?.data;
    if (data != null) {
      final recordedAt = DateTime.tryParse('${data['recordedAt'] ?? ''}');
      return Row(
        children: [
          Icon(Icons.cloud_outlined, size: AppSize.iconM, color: colors.primary),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Text(
              weatherLine(l10n, data),
              // Junto al botón «EN VIVO» no siempre cabe en una línea: dos, y caben en su alto de 38.
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: colors.ink),
            ),
          ),
          if (workout != null && recordedAt != null) ...[
            const SizedBox(width: AppSpace.s),
            Text(workoutTime(context, recordedAt), style: style),
          ],
        ],
      );
    }
    final problem = result?.problem;
    if (problem == null) {
      return Row(
        children: [
          if (busy) const AppSpinner() else Icon(Icons.cloud_outlined, size: AppSize.iconM, color: colors.muted),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Text(l10n.chronoWeatherLoading, maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
          ),
        ],
      );
    }
    final text = switch (problem) {
      WeatherProblem.denied || WeatherProblem.deniedForever => l10n.chronoWeatherDenied,
      WeatherProblem.serviceOff => l10n.chronoWeatherServiceOff,
      WeatherProblem.offline => l10n.chronoWeatherOffline,
      WeatherProblem.unavailable => l10n.chronoWeatherUnavailable,
    };
    final row = Row(
      children: [
        Icon(Icons.cloud_off_outlined, size: AppSize.iconM, color: colors.muted),
        const SizedBox(width: AppSpace.s),
        Expanded(
          child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
        ),
        if (problem.canFix) Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.muted),
      ],
    );
    if (!problem.canFix) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => unawaited(onFix(problem)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xs),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.s),
          border: Border.all(color: colors.outline),
        ),
        child: row,
      ),
    );
  }
}

/// La franja roja de la nota que se graba con el reloj corriendo (maqueta 2, cuadros 2 y 8): el punto, «Grabando nota · 0:14»
/// y el nivel de la voz. Lleva su propio reloj; al tope de 10 minutos, o si el sistema corta (una llamada), avisa.
class _NoteStrip extends StatefulWidget {
  const _NoteStrip({super.key, required this.recorder, required this.onLimit, required this.onInterrupted});

  final VoiceRecorder recorder;
  final VoidCallback onLimit;
  final VoidCallback onInterrupted;

  @override
  State<_NoteStrip> createState() => _NoteStripState();
}

class _NoteStripState extends State<_NoteStrip> {
  static const _tick = Duration(milliseconds: 200);

  Duration _elapsed = Duration.zero;
  List<double> _levels = const [];
  Timer? _ticker;
  StreamSubscription<double>? _levelsSub;
  StreamSubscription<void>? _interruptionsSub;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(_tick, (timer) {
      if (!mounted) return;
      setState(() => _elapsed = _tick * timer.tick);
      if (_elapsed >= AppDuration.voiceNoteMax && !_done) {
        _done = true;
        widget.onLimit();
      }
    });
    _levelsSub = widget.recorder.levels().listen((level) {
      if (!mounted) return;
      final kept = _levels.length >= 8 ? _levels.sublist(_levels.length - 7) : _levels;
      setState(() => _levels = [...kept, level]);
    });
    _interruptionsSub = widget.recorder.interruptions().listen((_) {
      if (_done) return;
      _done = true;
      widget.onInterrupted();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(_levelsSub?.cancel());
    unawaited(_interruptionsSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final seconds = _elapsed.inSeconds;
    final time = '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.s),
      decoration: BoxDecoration(color: colors.errorContainer, borderRadius: BorderRadius.circular(AppRadius.field)),
      child: Row(
        children: [
          Container(
            width: AppSpace.s,
            height: AppSpace.s,
            decoration: BoxDecoration(color: colors.error, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Text(
              l10n.chronoNoteRecording(time),
              style: AppText.small.copyWith(color: colors.error, fontWeight: FontWeight.w700),
            ),
          ),
          AppLevelMeter(levels: _levels, bars: 8),
        ],
      ),
    );
  }
}

/// La salida y lo que falta para la raya: «Salida: 5F · 5 lapsos hasta la raya». Antes de arrancar, debajo, cómo moverla y «hasta 8
/// lapsos»; corriendo, eso ya lo dice «Lapso 4 de 8».
class _StartLine extends StatelessWidget {
  const _StartLine({required this.chrono});

  final ChronometerController chrono;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final hint = AppText.label.copyWith(color: colors.muted);
    final start = chrono.start;
    final where = start == TrackStart.wire ? '' : ' · ${l10n.chronoLapsToWire(start.wireLaps)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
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
        if (chrono.canChangeStart)
          Row(
            children: [
              Expanded(child: Text(l10n.chronoStartHint, style: hint)),
              Text(l10n.chronoLapsMax(start.lapsMax), style: hint),
            ],
          ),
      ],
    );
  }
}

/// El reloj en centésimas, con los quintos y el estado. En reposo, centrado; desde que arranca, a la izquierda con lo demás a su
/// derecha, para dejarle lugar a los lapsos (maqueta del reloj, 13-Dic). [scale] es la letra grande del teléfono.
class _Clock extends StatelessWidget {
  const _Clock({required this.chrono, required this.scale});

  final ChronometerController chrono;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final elapsed = chrono.elapsedMs;
    final scaler = TextScaler.linear(scale);
    final clock = Text(
      clockText(elapsed),
      textScaler: scaler,
      style: ChronoText.clock.copyWith(color: colors.ink),
    );
    // «1:16 2⁄5»: la fracción va aparte, con la función `frac` de la fuente.
    final fifths = FifthsText(elapsed, style: ChronoText.fifths.copyWith(color: colors.muted));
    final status = switch (chrono.phase) {
      ChronometerPhase.ready => null,
      ChronometerPhase.running => l10n.chronoLapOf((chrono.laps + 1).clamp(1, chrono.lapsMax), chrono.lapsMax),
      ChronometerPhase.stopped => l10n.chronoStopped,
      ChronometerPhase.finished => l10n.chronoFinished,
    };
    if (status == null) {
      return Center(
        heightFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(mainAxisSize: MainAxisSize.min, children: [clock, fifths]),
        ),
      );
    }
    return Row(
      children: [
        // Pasada una hora, o con la letra muy grande, se ajusta a su lugar en vez de cortarse.
        Expanded(
          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: clock),
        ),
        const SizedBox(width: AppSpace.m),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            fifths,
            Text(status, style: AppText.label.copyWith(color: colors.primary)),
          ],
        ),
      ],
    );
  }
}
