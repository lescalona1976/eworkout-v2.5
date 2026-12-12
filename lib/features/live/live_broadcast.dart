import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/api_failure.dart';
import '../../core/files/file_uploads.dart';
import '../../core/files/files_api.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/session/session_controller.dart';
import '../../core/storage/preferences.dart';
import 'live_api.dart';

// Quien transmite (fase 7; 360_EN_VIVO_20261212). El cronómetro nunca espera a esto: avisa que algo cambió (`poke`) y sigue.
// - Va siempre la foto completa, con un número que crece: en cada cambio y cada 10 segundos. Un envío a la vez; si mientras tanto
//   cambió algo, sale uno más con lo último. Lo que se perdió lo repone el siguiente.
// - Las fotos y las notas de voz suben aparte, una por una y después de los lapsos. Al guardar, el trabajo las copia en el servidor.
// - Lo que hay que recordar (qué transmisión, su número, qué archivos subieron y los cierres que esperan la red) queda en el teléfono,
//   uno por cuenta: si el sistema cierra la app, al retomar sigue la misma.

@immutable
class LiveBroadcastState {
  const LiveBroadcastState({this.on = false, this.viewers = 0});

  static const off = LiveBroadcastState();

  final bool on;
  // Cuántos miran, según el último envío que llegó.
  final int viewers;
}

/// Lo que la pantalla cuenta a quien cronometra.
sealed class LiveEvent {
  const LiveEvent();
}

/// Ya está en vivo: a cuántos se avisó.
final class LiveStarted extends LiveEvent {
  const LiveStarted(this.notified);
  final int notified;
}

/// Se encendió sin red: sale sola al volver.
final class LiveOffline extends LiveEvent {
  const LiveOffline();
}

/// Nadie más tiene acceso a esos caballos: no se transmite.
final class LiveNoAudience extends LiveEvent {
  const LiveNoAudience();
}

/// Sin caballo no hay a quién transmitir.
final class LiveNoHorse extends LiveEvent {
  const LiveNoHorse();
}

/// El servidor no la acepta (perdió el acceso, o ya se cerró): se apagó.
final class LiveLost extends LiveEvent {
  const LiveLost();
}

class _Ending {
  const _Ending(this.id, this.reason, this.workouts, {this.last});

  final String id;
  final LiveEnd reason;
  final List<({String idHorse, String idWorkout})> workouts;
  // La última foto, si al cerrar todavía no había llegado: sale antes que el cierre. Sin ella, quien mira se queda sin el último lapso
  // (Luis, 12-Dic).
  final Map<String, Object?>? last;

  Map<String, Object?> get body => {
    'reason': reason.name,
    if (workouts.isNotEmpty)
      'workouts': [
        for (final item in workouts) {'idHorse': item.idHorse, 'idWorkout': item.idWorkout},
      ],
  };

  Map<String, Object?> toJson() => {'id': id, ...body, 'last': ?last};

  static _Ending? tryParse(Object? json) {
    if (json is! Map) return null;
    final reason = LiveEnd.parse(json['reason']);
    if (reason == null) return null;
    return _Ending('${json['id']}', reason, [
      for (final item in json['workouts'] as List? ?? const [])
        if (item is Map) (idHorse: '${item['idHorse']}', idWorkout: '${item['idWorkout']}'),
    ], last: (json['last'] as Map?)?.cast<String, Object?>());
  }
}

class LiveBroadcast extends Notifier<LiveBroadcastState> {
  /// Cada cuánto va la foto aunque nada cambie (09-EN_VIVO, 2.1).
  static const beat = Duration(seconds: 10);

  /// Tras un fallo de red, cuándo se intenta otra vez.
  static const retry = Duration(seconds: 3);

  /// Cuánto se espera un envío: con mala señal, mejor mandar lo último que seguir esperando lo viejo.
  static const patience = Duration(seconds: 10);

  /// Los cierres que no salieron se intentan otra vez.
  static const endRetry = Duration(seconds: 30);

  final _events = StreamController<LiveEvent>.broadcast();
  Stream<LiveEvent> get events => _events.stream;

  LiveFrame Function()? _source;
  String? _idUser;

  // Lo que se guarda en el teléfono.
  String? _current;
  int _seq = 0;
  // Las que ya se apagaron en este mismo trabajo: al guardar, también se cierran con él.
  List<String> _used = [];
  Map<String, LiveFileRef> _files = {};
  List<_Ending> _endings = [];

  bool _announced = false;
  bool _toldOffline = false;
  bool _dirty = false;
  // Lo último que cambió ya llegó al servidor.
  bool _delivered = false;
  bool _sending = false;
  bool _uploading = false;
  bool _closing = false;
  // El envío en camino: los cierres lo esperan, para que no llegue después y deje la transmisión abierta.
  Future<void>? _inFlight;
  // Cambia al guardar o descartar: lo que seguía subiendo ya no es de este trabajo.
  int _round = 0;
  // Los archivos que el servidor no aceptó, y los pedidos de subida a medias.
  final _rejected = <String>{};
  final _tickets = <String, String>{};
  Timer? _beat;
  Timer? _retry;
  Timer? _endTimer;

  LiveApi get _api => ref.read(liveApiProvider);
  AppPreferences get _store => ref.read(preferencesProvider);

  @override
  LiveBroadcastState build() {
    ref.listen<String?>(sessionProvider.select((session) => session.isSignedIn ? session.user?.id : null), (_, next) {
      if (next != _idUser) _load(next);
    });
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (!NetworkStatus.recovered(previous, next)) return;
      poke();
      unawaited(_sendEndings());
    });
    ref.onDispose(() {
      _stopTimers();
      _endTimer?.cancel();
      unawaited(_events.close());
    });
    final session = ref.read(sessionProvider);
    _read(session.isSignedIn ? session.user?.id : null);
    return LiveBroadcastState.off;
  }

  // ---------------------------------------------------------------------------------------------- Lo que se guarda

  void _load(String? idUser) {
    _stopTimers();
    _read(idUser);
    state = LiveBroadcastState.off;
  }

  void _read(String? idUser) {
    _idUser = idUser;
    _current = null;
    _seq = 0;
    _used = [];
    _files = {};
    _endings = [];
    _round++;
    _announced = false;
    if (idUser == null) return;
    try {
      final text = _store.liveJson(idUser);
      if (text == null) return;
      final json = jsonDecode(text) as Map<String, dynamic>;
      _current = json['id'] as String?;
      _seq = (json['seq'] as num?)?.toInt() ?? 0;
      _used = [for (final id in json['used'] as List? ?? const []) '$id'];
      _files = {
        for (final MapEntry(:key, :value) in (json['files'] as Map? ?? const {}).entries)
          if (value is Map) '$key': (idLive: '${value['idLive']}', key: '${value['key']}'),
      };
      _endings = [for (final item in json['ends'] as List? ?? const []) ?_Ending.tryParse(item)];
      if (_endings.isNotEmpty) scheduleMicrotask(() => unawaited(_sendEndings()));
    } on Object catch (error) {
      debugPrint('LiveBroadcast.read => $error');
    }
  }

  Future<void> _save() async {
    final idUser = _idUser;
    if (idUser == null) return;
    final empty = _current == null && _used.isEmpty && _files.isEmpty && _endings.isEmpty;
    await _store.setLiveJson(
      idUser,
      empty
          ? null
          : jsonEncode({
              'id': ?_current,
              'seq': _seq,
              if (_used.isNotEmpty) 'used': _used,
              if (_files.isNotEmpty)
                'files': {
                  for (final MapEntry(:key, :value) in _files.entries) key: {'idLive': value.idLive, 'key': value.key},
                },
              if (_endings.isNotEmpty) 'ends': [for (final item in _endings) item.toJson()],
            }),
    );
  }

  // ---------------------------------------------------------------------------------------------- El cronómetro

  /// El cronómetro da su foto cada vez que se la piden, mientras esté montado.
  void attach(LiveFrame Function() source) {
    _source = source;
    if (state.on) _startBeat();
  }

  void detach() {
    _source = null;
    _stopTimers();
  }

  /// Los archivos que ya subieron en vivo, para que el trabajo los copie en vez de subirlos otra vez.
  Map<String, LiveFileRef> get uploaded => Map.unmodifiable(_files);

  /// Enciende. Siempre empieza apagada: decide quien cronometra (Luis, 12-Dic).
  void turnOn() {
    if (state.on || _idUser == null) return;
    if (_source?.call().horses.isEmpty ?? true) {
      _events.add(const LiveNoHorse());
      return;
    }
    // Quedó una sin retomar: se cierra y esta es otra.
    if (_current != null) _shelve();
    _current = const Uuid().v4();
    _seq = 0;
    _announced = false;
    _toldOffline = false;
    _start();
  }

  /// Sigue la que quedó abierta cuando el sistema cerró la app.
  void resume() {
    if (state.on || _current == null) return;
    _announced = true;
    _start();
  }

  void _start() {
    state = const LiveBroadcastState(on: true);
    _startBeat();
  }

  void _startBeat() {
    _beat?.cancel();
    _beat = Timer.periodic(beat, (_) => poke());
    poke();
  }

  /// Apaga y el cronómetro sigue. Si después se guarda, quienes miraban reciben el trabajo.
  void turnOff() {
    if (_current == null) return;
    _shelve();
    _off();
    unawaited(_save());
    unawaited(_sendEndings());
  }

  /// Al abrir la app sin nada que retomar: la que quedó abierta se cierra.
  void release() {
    if (_current == null || state.on) return;
    if (_seq > 0) _endings.add(_Ending(_current!, LiveEnd.stopped, const []));
    _current = null;
    _used = [];
    unawaited(_save());
    unawaited(_sendEndings());
  }

  /// Se guardó: se apaga sola y les deja el trabajo a quienes miraban. Si nunca salió (sin red), no se crea nada.
  void finish(List<({String idHorse, String idWorkout})> workouts) => _finish(LiveEnd.saved, workouts);

  /// Se descartó: sus fotos y notas se borran.
  void discard() => _finish(LiveEnd.discarded, const []);

  void _finish(LiveEnd reason, List<({String idHorse, String idWorkout})> workouts) {
    final id = _current;
    // Descartado no hace falta: se borra.
    final last = reason == LiveEnd.saved ? _lastFrame() : null;
    _endings.addAll([
      for (final used in _used) _Ending(used, reason, workouts),
      if (id != null && _seq > 0) _Ending(id, reason, workouts, last: last),
    ]);
    _current = null;
    _used = [];
    _files = {};
    _rejected.clear();
    _tickets.clear();
    _round++;
    _off();
    unawaited(_save());
    unawaited(_sendEndings());
  }

  // La deja cerrada con lo suyo, por si después se guarda el trabajo.
  void _shelve() {
    final id = _current;
    final last = _lastFrame();
    _current = null;
    if (id == null || _seq == 0) return;
    _used = [..._used, id];
    _endings.add(_Ending(id, LiveEnd.stopped, const [], last: last));
  }

  // La foto de ahora, si lo último no ha llegado. Nada si la transmisión no llegó a existir: no se crea a destiempo.
  Map<String, Object?>? _lastFrame() {
    if (!state.on || !_announced || _delivered || _current == null) return null;
    final frame = _source?.call();
    return frame == null || frame.horses.isEmpty ? null : frame.toJson(++_seq);
  }

  void _off() {
    _stopTimers();
    _dirty = false;
    if (state.on) state = LiveBroadcastState.off;
  }

  void _stopTimers() {
    _beat?.cancel();
    _beat = null;
    _retry?.cancel();
    _retry = null;
  }

  // ---------------------------------------------------------------------------------------------- El envío

  /// Algo cambió: sale la foto de ahora. No espera nada.
  void poke() {
    if (!state.on) return;
    _dirty = true;
    _delivered = false;
    scheduleMicrotask(() => unawaited(_pump()));
  }

  Future<void> _pump() async {
    if (_sending) return;
    _sending = true;
    try {
      while (_dirty && ref.mounted && state.on && await _sendOnce()) {}
    } finally {
      _sending = false;
    }
  }

  // Devuelve false si hay que parar por ahora: sin red (el reloj de reintento sigue), apagada o sin cronómetro.
  Future<bool> _sendOnce() async {
    final id = _current;
    final frame = _source?.call();
    if (id == null || frame == null) return false;
    _dirty = false;
    if (frame.horses.isEmpty) {
      turnOff();
      _events.add(const LiveNoHorse());
      return false;
    }
    final seq = ++_seq;
    // El número se guarda antes de mandar: si la app se cierra, el siguiente siempre es mayor.
    await _save();
    if (!ref.mounted || _current != id) return true;
    try {
      final request = _api.put(id, frame.toJson(seq));
      _inFlight = request.then((_) {}, onError: (_) {});
      final sent = await request.timeout(patience);
      if (!ref.mounted || _current != id || !state.on) return true;
      _retry?.cancel();
      _delivered = !_dirty;
      state = LiveBroadcastState(on: true, viewers: sent.viewers);
      if (!_announced) {
        _announced = true;
        _events.add(LiveStarted(sent.notified));
      }
      unawaited(_sendFiles(id, frame.files));
      return true;
    } on Object catch (error) {
      if (!ref.mounted || _current != id || !state.on) return true;
      if (error is ApiFailure && _final(error)) {
        debugPrint('LiveBroadcast.send => ${error.status} ${error.code}');
        // Nunca llegó a existir: no hay nada que cerrar.
        if (!_announced) _seq = 0;
        _shelve();
        _off();
        unawaited(_save());
        unawaited(_sendEndings());
        _events.add(error.code == 'LIVE_NO_AUDIENCE' ? const LiveNoAudience() : const LiveLost());
        return false;
      }
      debugPrint('LiveBroadcast.send => sin llegar: $error');
      if (!_announced && !_toldOffline) {
        _toldOffline = true;
        _events.add(const LiveOffline());
      }
      _dirty = true;
      _retry?.cancel();
      _retry = Timer(retry, () => unawaited(_pump()));
      return false;
    }
  }

  // Un rechazo que no va a cambiar. Sin red, el servidor caído, la sesión por renovar o demasiados pedidos se intentan otra vez.
  static bool _final(ApiFailure failure) {
    final status = failure.status ?? 0;
    return status >= 400 && status < 500 && !const {401, 408, 426, 429}.contains(status);
  }

  // ---------------------------------------------------------------------------------------------- Las fotos y las notas

  Future<void> _sendFiles(String id, List<({String path, String contentType})> files) async {
    if (_uploading) return;
    _uploading = true;
    final round = _round;
    try {
      for (final file in files) {
        final slot = '$id|${file.path}';
        if (_files[file.path]?.idLive == id || _rejected.contains(slot)) continue;
        final held = await ref.read(fileUploadsProvider).heldFile(file.path);
        if (held == null) continue;
        try {
          final size = await held.length();
          final done = await ref
              .read(filesApiProvider)
              .upload(
                body: {'purpose': FilePurpose.live, 'idLive': id, 'contentType': file.contentType, 'size': size},
                size: size,
                open: held.openRead,
                saved: _tickets[slot],
                onRequest: (request) async => _tickets[slot] = request,
              );
          if (!ref.mounted || round != _round) return;
          _tickets.remove(slot);
          if (done['key'] case final String key) {
            _files = {..._files, file.path: (idLive: id, key: key)};
            await _save();
          }
        } on ApiFailure catch (failure) {
          debugPrint('LiveBroadcast.file => ${failure.status} ${failure.code}');
          // Sin red: se intenta otra vez con el próximo envío que llegue. Rechazado: irá al trabajo al guardar, como siempre.
          if (!_final(failure)) return;
          _rejected.add(slot);
        }
        if (!ref.mounted || round != _round || _current != id) return;
      }
    } on Object catch (error) {
      debugPrint('LiveBroadcast.files => $error');
    } finally {
      _uploading = false;
    }
  }

  // ---------------------------------------------------------------------------------------------- Los cierres

  // Repetirla no hace daño: el servidor ignora un número que ya recibió. Si la rechaza, se cierra igual; sin red, espera con su cierre.
  Future<void> _sendLast(String id, Map<String, Object?> frame) async {
    try {
      await _api.put(id, frame);
    } on ApiFailure catch (failure) {
      if (!_final(failure)) rethrow;
      debugPrint('LiveBroadcast.last => ${failure.status} ${failure.code}');
    }
  }

  Future<void> _sendEndings() async {
    if (_closing || _endings.isEmpty) return;
    _closing = true;
    _endTimer?.cancel();
    final idUser = _idUser;
    try {
      while (_endings.isNotEmpty && idUser == _idUser) {
        final ending = _endings.first;
        await _inFlight;
        if (!ref.mounted || idUser != _idUser) return;
        try {
          if (ending.last case final last?) await _sendLast(ending.id, last);
          if (!ref.mounted || idUser != _idUser) return;
          await _api.end(ending.id, ending.body);
        } on ApiFailure catch (failure) {
          if (!ref.mounted || idUser != _idUser) return;
          if (!_final(failure)) {
            _endTimer = Timer(endRetry, () => unawaited(_sendEndings()));
            return;
          }
          // Nunca llegó a existir, o ya estaba cerrada: no hay nada que hacer.
          debugPrint('LiveBroadcast.end => ${failure.status} ${failure.code}');
        }
        if (!ref.mounted || idUser != _idUser) return;
        _endings.remove(ending);
        await _save();
      }
    } finally {
      _closing = false;
    }
  }
}

final liveBroadcastProvider = NotifierProvider<LiveBroadcast, LiveBroadcastState>(LiveBroadcast.new);
