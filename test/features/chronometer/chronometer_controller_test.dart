import 'package:eworkout/features/chronometer/chronometer_controller.dart';
import 'package:eworkout/features/chronometer/track/track_model.dart';
import 'package:flutter_test/flutter_test.dart';

// El cronómetro sin pantalla (fase 1; doc 01, 9-Dic): las reglas de la 2.3.1 sobre el controlador de eAuction 2.0.
class FakeClock implements ChronoClock {
  FakeClock([this._elapsed = Duration.zero]);

  var _running = false;
  Duration _elapsed;

  /// Avanza el reloj, en milisegundos; solo cuenta si está corriendo.
  void advance(int ms) {
    if (_running) _elapsed += Duration(milliseconds: ms);
  }

  @override
  void start() => _running = true;

  @override
  void stop() => _running = false;

  @override
  Duration get elapsed => _elapsed;
}

void main() {
  group('la salida y el tope, como la 2.3.1', () {
    test('abre en 5F, con 8 lapsos', () {
      final chrono = ChronometerController(clock: FakeClock());
      expect(chrono.start, TrackStart.f5);
      expect(chrono.lapsMax, 8);
    });

    test('tocar la pista recorre el ciclo de la 2.3.1 (toggleStartIn)', () {
      final chrono = ChronometerController(clock: FakeClock());
      final seen = <TrackStart>[];
      for (var i = 0; i < 9; i++) {
        chrono.nextStart();
        seen.add(chrono.start);
      }
      expect(seen, [
        TrackStart.f4,
        TrackStart.f3,
        TrackStart.f2,
        TrackStart.f1,
        TrackStart.wire,
        TrackStart.gateB,
        TrackStart.gateA,
        TrackStart.f6,
        TrackStart.f5,
      ]);
    });

    test('el tope es 8 − startIn: la raya y 3 más, sin pasar de 8 (canAddLap)', () {
      expect(
        {for (final start in TrackStart.values) start: start.lapsMax},
        {
          TrackStart.wire: 3,
          TrackStart.gateB: 8,
          TrackStart.gateA: 8,
          TrackStart.f6: 8,
          TrackStart.f5: 8,
          TrackStart.f4: 7,
          TrackStart.f3: 6,
          TrackStart.f2: 5,
          TrackStart.f1: 4,
        },
      );
    });

    test('los furlongs que se esperan son los de getStartIn', () {
      expect(
        {for (final start in TrackStart.values) start: start.expectedFurlongs},
        {
          TrackStart.wire: 2,
          TrackStart.gateB: 2,
          TrackStart.gateA: 2,
          TrackStart.f6: 6,
          TrackStart.f5: 5,
          TrackStart.f4: 4,
          TrackStart.f3: 3,
          TrackStart.f2: 2,
          TrackStart.f1: 1,
        },
      );
    });

    test('la distancia guardada es el texto de la 2.3.1', () {
      expect(TrackStart.f5.distance, '05 Furlongs');
      expect(TrackStart.wire.distance, '02 Furlongs Plus');
      expect(TrackStart.fromDistance('Gate A'), TrackStart.gateA);
    });
  });

  group('el trabajo', () {
    late FakeClock clock;
    late ChronometerController chrono;
    final startedAt = DateTime.utc(2026, 12, 9, 12, 42);

    setUp(() {
      clock = FakeClock();
      chrono = ChronometerController(clock: clock, now: () => startedAt);
    });

    test('tocar arranca, anota la hora y luego marca lapsos', () {
      expect(chrono.tap(), ChronometerEvent.started);
      expect(chrono.startedAt, startedAt);
      expect(chrono.canChangeStart, isFalse);
      clock.advance(12404);
      expect(chrono.tap(), ChronometerEvent.lap);
      clock.advance(12100);
      chrono.tap();
      // Redondeado a la centésima, como guardaba la 2.3.1.
      expect(chrono.totals, [12400, 24500]);
      expect(chrono.elapsedMs, 24500);
    });

    test('dos toques en la misma centésima son un solo lapso', () {
      chrono.tap();
      clock.advance(12400);
      chrono.tap();
      clock.advance(5);
      expect(chrono.tap(), isNull);
      expect(chrono.laps, 1);
    });

    test('la salida no cambia después de arrancar', () {
      chrono.tap();
      chrono.nextStart();
      chrono.start = TrackStart.f1;
      expect(chrono.start, TrackStart.f5);
    });

    test('deslizar arriba marca el último lapso y detiene; detenido, tocar no reanuda (D1)', () {
      chrono.tap();
      clock.advance(12400);
      chrono.tap();
      clock.advance(12100);
      expect(chrono.swipeUp(autosave: false), ChronometerEvent.stopped);
      expect(chrono.phase, ChronometerPhase.stopped);
      expect(chrono.totals, [12400, 24500]);
      clock.advance(3000);
      expect(chrono.tap(), isNull);
      expect(chrono.elapsedMs, 24500);
      expect(chrono.hasUnsavedLaps, isTrue);
      expect(chrono.swipeDown(), ChronometerEvent.finished);
      expect(chrono.hasUnsavedLaps, isFalse);
    });

    test('con autoguardado, deslizar arriba termina de una vez', () {
      chrono.tap();
      clock.advance(12400);
      expect(chrono.swipeUp(autosave: true), ChronometerEvent.finished);
      expect(chrono.totals, [12400]);
    });

    test('al completar el tope termina solo, una sola vez', () {
      chrono.start = TrackStart.wire;
      chrono.tap();
      ChronometerEvent? last;
      for (var i = 0; i < 3; i++) {
        clock.advance(12000);
        last = chrono.tap();
      }
      expect(last, ChronometerEvent.finished);
      expect(chrono.laps, 3);
      clock.advance(12000);
      expect(chrono.tap(), isNull);
      expect(chrono.swipeDown(), isNull);
    });

    test('bajar el volumen: sin autoguardado detiene y luego guarda (la 2.3.1)', () {
      chrono.tap();
      clock.advance(12400);
      expect(chrono.volumeDown(autosave: false), ChronometerEvent.stopped);
      expect(chrono.volumeDown(autosave: false), ChronometerEvent.finished);
    });

    test('guardar desde la hoja de salir, corriendo o detenido', () {
      chrono.tap();
      clock.advance(12400);
      expect(chrono.finishNow(), ChronometerEvent.finished);
      expect(chrono.totals, [12400]);
      final ready = ChronometerController(clock: FakeClock());
      expect(ready.finishNow(), isNull);
    });

    test('pide confirmar la distancia si faltan lapsos para la salida', () {
      chrono.tap();
      for (var i = 0; i < 3; i++) {
        clock.advance(12000);
        chrono.tap();
      }
      expect(chrono.needsDistance, isTrue);
      clock.advance(12000);
      chrono.tap();
      clock.advance(12000);
      chrono.swipeUp(autosave: false);
      expect(chrono.laps, 5);
      expect(chrono.needsDistance, isFalse);
    });
  });

  group('el caballo avanza por el furlong', () {
    test('el primer lapso se estima en 12,5 s; luego, según el parcial anterior; nunca pasa del 95 %', () {
      final clock = FakeClock();
      final chrono = ChronometerController(clock: clock)..tap();
      clock.advance(6250);
      expect(chrono.progress, closeTo(0.5, 0.001));
      clock.advance(6250);
      expect(chrono.progress, 0.95);
      chrono.tap();
      clock.advance(3125);
      expect(chrono.progress, closeTo(0.25, 0.001));
      chrono.swipeUp(autosave: false);
      expect(chrono.progress, 0);
    });

    test('antes de arrancar no avanza', () {
      expect(ChronometerController(clock: FakeClock()).progress, 0);
    });
  });

  group('la tabla', () {
    test('del más nuevo al más viejo, con la raya, +⅛ y +¼ desde 5F', () {
      final rows = lapRowsOf(TrackStart.f5, [12400, 24500, 36700, 48600, 61200, 73300, 85500]);
      expect([for (final row in rows) row.number], [7, 6, 5, 4, 3, 2, 1]);
      expect(rows[2].mark, const TrackPoleLabel.wire());
      expect(rows[1].mark, const TrackPoleLabel.afterWire(1));
      expect(rows[0].mark, const TrackPoleLabel.afterWire(2));
      expect(rows[3].mark, isNull);
      expect(rows.last.splitMs, 12400);
      expect(rows[2].splitMs, 12600);
      expect(rows[2].totalMs, 61200);
    });

    test('desde la raya no hay marca de raya: el primero es +⅛', () {
      final rows = lapRowsOf(TrackStart.wire, [12000, 24000]);
      expect(rows.last.mark, const TrackPoleLabel.afterWire(1));
      expect(rows.first.mark, const TrackPoleLabel.afterWire(2));
    });
  });

  group('retomar', () {
    final startedAt = DateTime.utc(2026, 12, 9, 12, 42);

    test('sin arrancar o terminado no hay foto', () {
      final clock = FakeClock();
      final chrono = ChronometerController(clock: clock, now: () => startedAt);
      expect(chrono.snapshot, isNull);
      chrono.tap();
      clock.advance(12400);
      chrono.swipeUp(autosave: true);
      expect(chrono.snapshot, isNull);
    });

    test('corriendo: el reloj sigue desde la hora real del arranque', () {
      final clock = FakeClock();
      final chrono = ChronometerController(clock: clock, now: () => startedAt)..tap();
      clock.advance(12400);
      chrono.tap();
      final saved = ChronoSnapshot.fromJson(chrono.snapshot!.toJson());
      expect(saved.wasRunning, isTrue);
      expect(saved.totalsMs, [12400]);
      expect(saved.start, TrackStart.f5);

      final later = startedAt.add(const Duration(seconds: 40));
      final resumed = ChronometerController.resume(saved, now: () => later);
      expect(resumed.phase, ChronometerPhase.running);
      expect(resumed.startedAt, startedAt);
      expect(resumed.elapsedMs, greaterThanOrEqualTo(40000));
      expect(resumed.tap(), ChronometerEvent.lap);
      expect(resumed.laps, 2);
    });

    test('detenido: vuelve detenido, con su tiempo, listo para guardar', () {
      final clock = FakeClock();
      final chrono = ChronometerController(clock: clock, now: () => startedAt)..tap();
      clock.advance(12400);
      chrono.swipeUp(autosave: false);
      final saved = ChronoSnapshot.fromJson(chrono.snapshot!.toJson());
      expect(saved.wasRunning, isFalse);
      final resumed = ChronometerController.resume(saved, clock: FakeClock());
      expect(resumed.phase, ChronometerPhase.stopped);
      expect(resumed.elapsedMs, 12400);
      expect(resumed.swipeDown(), ChronometerEvent.finished);
    });
  });
}
