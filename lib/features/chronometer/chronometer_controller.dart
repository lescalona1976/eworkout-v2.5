import 'package:flutter/foundation.dart';

import 'track/track_model.dart';

// El trabajo que se cronometra (fase 1; doc 01, 9-Dic; maqueta del cronómetro, entregas 1 y 2). Es el controlador de
// eAuction 2.0 (`chronometer_controller.dart`), con las reglas de la 2.3.1: salida 5F, tope de la raya y 3 más, y los
// furlongs que se esperan para confirmar la distancia. Es lógica pura, con el reloj inyectado, para probar cada paso con
// un reloj falso. La pantalla le pasa los gestos y lo dibuja.
//
// - Listo → corriendo → detenido → terminado. Detenido, tocar ya no reanuda (en la 2.3.1 sí, y revolvía los lapsos: D1).
// - La salida se cambia solo en «listo».
// - Al llenar los lapsos, termina solo, una sola vez.
// - Los tiempos van en milisegundos, como los guarda la 2.5, pero redondeados a la centésima, como los guardaba la 2.3.1.
// - Cada cambio deja una foto del trabajo ([ChronoSnapshot]) para retomarlo si el sistema cierra la app.

/// El reloj del trabajo. En la app, un `Stopwatch`; en las pruebas, uno falso.
abstract class ChronoClock {
  void start();
  void stop();
  Duration get elapsed;
}

/// El reloj de la app. [offset] es lo que ya llevaba un trabajo que se retoma.
class StopwatchClock implements ChronoClock {
  StopwatchClock({this.offset = Duration.zero});

  final Duration offset;
  final _stopwatch = Stopwatch();

  @override
  void start() => _stopwatch.start();

  @override
  void stop() => _stopwatch.stop();

  @override
  Duration get elapsed => offset + _stopwatch.elapsed;
}

enum ChronometerPhase {
  /// Antes de arrancar: se elige la salida.
  ready,

  /// El caballo corre: cada toque es un lapso.
  running,

  /// Detenido sin autoguardado: falta deslizar hacia abajo para guardar.
  stopped,

  /// Terminado: se pidió guardar. Ya no cambia.
  finished,
}

/// Lo que dispara un gesto o un botón de volumen, para que la pantalla suene o guarde.
enum ChronometerEvent { started, lap, stopped, finished }

/// Un lapso de la tabla.
class LapRow {
  const LapRow({required this.number, required this.splitMs, required this.totalMs, required this.mark});

  /// 1, 2, 3…
  final int number;

  /// El parcial y el acumulado, en milisegundos.
  final int splitMs;
  final int totalMs;

  /// La raya, +⅛ o +¼, para marcarlo. Null en los demás.
  final TrackPoleLabel? mark;
}

/// La tabla de lapsos de unos acumulados (en milisegundos), del más nuevo al más viejo, con la raya, +⅛ y +¼ marcados.
/// La usan el cronómetro y el carrusel (doc 01, 9-Dic: la tabla B en las dos pantallas).
List<LapRow> lapRowsOf(TrackStart start, List<int> totalsMs) {
  final wire = start.wireLaps;
  TrackPoleLabel? markOf(int number) => switch (number - wire) {
    0 when wire > 0 => const TrackPoleLabel.wire(),
    1 => const TrackPoleLabel.afterWire(1),
    2 => const TrackPoleLabel.afterWire(2),
    _ => null,
  };
  return [
    for (var i = totalsMs.length - 1; i >= 0; i--)
      LapRow(
        number: i + 1,
        splitMs: totalsMs[i] - (i > 0 ? totalsMs[i - 1] : 0),
        totalMs: totalsMs[i],
        mark: markOf(i + 1),
      ),
  ];
}

/// La foto del trabajo en curso, para retomarlo si el sistema cerró la app (doc 01, 9-Dic, punto 5). Se guarda en el
/// teléfono en cada cambio y se borra al guardar o descartar.
class ChronoSnapshot {
  const ChronoSnapshot({required this.start, required this.startedAt, required this.totalsMs, required this.stoppedMs});

  factory ChronoSnapshot.fromJson(Map<String, dynamic> json) => ChronoSnapshot(
    start: TrackStart.fromDistance(json['start'] as String?),
    startedAt: DateTime.parse(json['startedAt'] as String),
    totalsMs: [for (final total in json['totalsMs'] as List) (total as num).toInt()],
    stoppedMs: (json['stoppedMs'] as num?)?.toInt(),
  );

  final TrackStart start;

  /// La hora real del arranque: con ella el reloj sigue donde iba.
  final DateTime startedAt;
  final List<int> totalsMs;

  /// El reloj al detenerse, o null si seguía corriendo.
  final int? stoppedMs;

  bool get wasRunning => stoppedMs == null;

  Map<String, Object?> toJson() => {
    'start': start.distance,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'totalsMs': totalsMs,
    'stoppedMs': stoppedMs,
  };
}

class ChronometerController extends ChangeNotifier {
  ChronometerController({this._start = TrackStart.initial, ChronoClock? clock, DateTime Function()? now})
    : _clock = clock ?? StopwatchClock(),
      _now = now ?? DateTime.now;

  /// Retoma un trabajo que quedó a medias. Si seguía corriendo, el reloj sigue desde la hora real del arranque.
  factory ChronometerController.resume(ChronoSnapshot snapshot, {ChronoClock? clock, DateTime Function()? now}) {
    final read = now ?? DateTime.now;
    final running = snapshot.wasRunning;
    final controller = ChronometerController(
      start: snapshot.start,
      clock: clock ?? StopwatchClock(offset: running ? read().difference(snapshot.startedAt) : Duration.zero),
      now: read,
    );
    controller._startedAt = snapshot.startedAt;
    controller._totals.addAll(snapshot.totalsMs);
    if (running) {
      controller._clock.start();
      controller._phase = ChronometerPhase.running;
    } else {
      controller._final = snapshot.stoppedMs!;
      controller._phase = ChronometerPhase.stopped;
    }
    return controller;
  }

  /// Un trabajo que lleva más que esto ya no se retoma: el reloj no diría nada útil. Queda guardar lo tomado o
  /// descartarlo (doc 01, 9-Dic, punto 5).
  static const resumeWindow = Duration(minutes: 10);

  /// El primer lapso, antes de tener un parcial: un furlong al briseo, unos 12,5 s. Con él, el caballo sale corriendo
  /// desde el arranque y no espera quieto en la salida hasta el primer toque (eAuction, Luis, 13-Nov).
  static const firstLapEstimateMs = 12500;

  final ChronoClock _clock;
  final DateTime Function() _now;
  TrackStart _start;
  var _phase = ChronometerPhase.ready;
  final _totals = <int>[];
  int _final = 0;
  DateTime? _startedAt;

  TrackStart get start => _start;
  ChronometerPhase get phase => _phase;

  /// La hora real del arranque: la fecha del trabajo. Null antes de arrancar.
  DateTime? get startedAt => _startedAt;

  /// Los acumulados de los lapsos, en milisegundos, en orden.
  List<int> get totals => List.unmodifiable(_totals);
  int get laps => _totals.length;
  int get lapsMax => _start.lapsMax;
  bool get isFull => laps >= lapsMax;

  /// Antes de arrancar se puede cambiar la salida.
  bool get canChangeStart => _phase == ChronometerPhase.ready;

  /// El caballo corre solo mientras el trabajo está en marcha.
  bool get isRunning => _phase == ChronometerPhase.running;

  /// Hay tiempos que se perderían al salir.
  bool get hasUnsavedLaps => laps > 0 && _phase != ChronometerPhase.finished;

  /// Se tomaron menos lapsos que los que pide la salida: hay que confirmar la distancia (la 2.3.1, CP:3731).
  bool get needsDistance => laps > 0 && laps < _start.expectedFurlongs;

  /// El reloj, en milisegundos redondeados a la centésima: en vivo mientras corre; fijo al detenerse.
  int get elapsedMs => switch (_phase) {
    ChronometerPhase.ready => 0,
    ChronometerPhase.running => _read(),
    _ => _final,
  };

  /// Cuánto lleva del lapso siguiente (0 a 1), según el último parcial: para que el caballo avance suave por el furlong.
  /// Nunca llega al poste (0,95): encaja en él al marcar el lapso.
  double get progress {
    if (_phase != ChronometerPhase.running || isFull) return 0;
    return lapProgress(_totals, elapsedMs);
  }

  /// La misma cuenta para quien mira en vivo (fase 7), con los acumulados y el reloj que le llegan.
  static double lapProgress(List<int> totalsMs, int elapsedMs) {
    final since = totalsMs.isEmpty ? 0 : totalsMs.last;
    final previous = switch (totalsMs.length) {
      0 => firstLapEstimateMs,
      1 => totalsMs.first,
      final laps => totalsMs.last - totalsMs[laps - 2],
    };
    if (previous <= 0) return 0;
    return ((elapsedMs - since) / previous).clamp(0.0, 0.95);
  }

  /// Los lapsos, del más nuevo al más viejo.
  List<LapRow> get rows => lapRowsOf(_start, _totals);

  /// La foto para retomar: null antes de arrancar y después de terminar.
  ChronoSnapshot? get snapshot => switch (_phase) {
    ChronometerPhase.running || ChronometerPhase.stopped => ChronoSnapshot(
      start: _start,
      startedAt: _startedAt!,
      totalsMs: List.unmodifiable(_totals),
      stoppedMs: _phase == ChronometerPhase.stopped ? _final : null,
    ),
    _ => null,
  };

  /// Toca la pista antes de arrancar: la salida siguiente (5F → 4F → … → raya → Gate B → Gate A → 6F).
  void nextStart() {
    if (!canChangeStart) return;
    _start = _start.next;
    notifyListeners();
  }

  /// La salida elegida desde fuera (un trabajo programado). Solo antes de arrancar.
  set start(TrackStart value) {
    if (!canChangeStart || value == _start) return;
    _start = value;
    notifyListeners();
  }

  /// Un toque en la pantalla o subir el volumen: arranca o marca el lapso. Detenido no hace nada.
  ChronometerEvent? tap() => switch (_phase) {
    ChronometerPhase.ready => _begin(),
    ChronometerPhase.running => _lap(),
    _ => null,
  };

  /// Deslizar hacia arriba: el último toque del trabajo. Marca el lapso en ese instante y detiene (la 2.3.1,
  /// `stopWithLap`). Con autoguardado, o si ese lapso completa el tope, termina de una vez.
  ChronometerEvent? swipeUp({required bool autosave}) {
    if (_phase != ChronometerPhase.running) return null;
    _record();
    _halt();
    if (autosave || isFull) return _finish();
    notifyListeners();
    return ChronometerEvent.stopped;
  }

  /// Deslizar hacia abajo: guarda lo detenido.
  ChronometerEvent? swipeDown() => _phase == ChronometerPhase.stopped ? _finish() : null;

  /// Bajar el volumen, como la 2.3.1 (CP:743-762): corriendo, detiene (y guarda con autoguardado); detenido, guarda.
  ChronometerEvent? volumeDown({required bool autosave}) => switch (_phase) {
    ChronometerPhase.running => swipeUp(autosave: autosave),
    ChronometerPhase.stopped => _finish(),
    _ => null,
  };

  /// Guardar desde la hoja de salir: corriendo, marca el último lapso y detiene; luego termina.
  ChronometerEvent? finishNow() {
    if (_phase == ChronometerPhase.running) {
      _record();
      _halt();
    }
    return _phase == ChronometerPhase.stopped ? _finish() : null;
  }

  // El reloj de ahora, redondeado a la centésima.
  int _read() => _clock.elapsed.inMilliseconds ~/ 10 * 10;

  ChronometerEvent _begin() {
    _startedAt = _now();
    _clock.start();
    _phase = ChronometerPhase.running;
    notifyListeners();
    return ChronometerEvent.started;
  }

  ChronometerEvent? _lap() {
    if (!_record()) return null;
    if (isFull) {
      // Con los lapsos completos, termina y guarda solo, una sola vez.
      _halt();
      return _finish();
    }
    notifyListeners();
    return ChronometerEvent.lap;
  }

  // Anota el lapso de este instante. Dos toques en la misma centésima no son dos lapsos: los acumulados crecen siempre.
  bool _record() {
    if (isFull) return false;
    final now = _read();
    if (now <= 0 || (_totals.isNotEmpty && now <= _totals.last)) return false;
    _totals.add(now);
    return true;
  }

  void _halt() {
    _clock.stop();
    _final = _totals.isEmpty ? _read() : _totals.last;
    _phase = ChronometerPhase.stopped;
  }

  ChronometerEvent _finish() {
    _phase = ChronometerPhase.finished;
    notifyListeners();
    return ChronometerEvent.finished;
  }
}
