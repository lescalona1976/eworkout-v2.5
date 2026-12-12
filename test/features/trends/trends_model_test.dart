import 'dart:convert';

import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/sync/outbox.dart';
import 'package:eworkout/features/trends/trends_model.dart';
import 'package:eworkout/features/workouts/workout_models.dart';
import 'package:flutter_test/flutter_test.dart';

// Las reglas de Tendencias (360_TENDENCIAS_20261212, secciones 2 a 5; decisiones de Luis, 12-Dic).
void main() {
  TrendWork work(
    List<double> seconds, {
    String id = 'w',
    String distance = '05 Furlongs',
    int? confirmed,
    String date = '2026-12-10T06:00:00',
    String surface = 'Dirt',
    List<int>? numbers,
  }) {
    var total = 0;
    final laps = [
      for (final (index, value) in seconds.indexed)
        {
          'lap': numbers?[index] ?? index + 1,
          'timeMs': (value * 1000).round(),
          'totalMs': total += (value * 1000).round(),
          'speedMph': null,
        },
    ];
    return TrendWork(
      WorkoutItem(
        workout: WorkoutRow(
          id: id,
          date: date,
          trainer: '',
          jockey: '',
          racecourse: '',
          surface: surface,
          distance: distance,
          workoutType: '',
          workoutTime: '',
          trackCondition: '',
          media: '[]',
          laps: jsonEncode(laps),
          customColor: '',
          isCalendar: false,
          comments: '',
          isVisibleComments: false,
          actualDistanceFurlongs: confirmed,
          createdBy: 'u1',
          createdByName: '',
          version: 1,
          dirtyFields: '[]',
          syncState: RowSync.synced,
        ),
        horse: null,
        access: null,
        mark: null,
        idUser: 'u1',
      ),
    );
  }

  const five = [13.0, 12.5, 12.25, 12.0, 11.75];

  test('primeros, últimos y después de la raya de un 5F con dos lapsos de más', () {
    final item = work([...five, 14, 15]);
    expect(item.counts, isTrue);
    expect(item.wireMs, 61500);
    expect([item.firstMs(1), item.firstMs(2)], [13000, 25500]);
    expect([item.lastMs(1), item.lastMs(2)], [11750, 23750]);
    expect([item.afterMs(1), item.afterMs(2)], [14000, 29000]);
  });

  test('en los gates la raya es el lapso 6', () {
    for (final gate in ['Gate A', 'Gate B']) {
      final item = work([...five, 11.5, 14], distance: gate);
      expect(item.wireMs, 73000);
      expect(item.lastMs(1), 11500);
      expect(item.afterMs(1), 14000);
      expect(item.afterMs(2), isNull);
    }
  });

  test('un solo lapso por debajo de 9 segundos deja fuera el trabajo completo; 9 justos cuenta', () {
    final item = work([13, 12, 8.99, 12, 12]);
    expect(item.counts, isFalse);
    expect([item.firstMs(1), item.wireMs, item.lastMs(1)], everyElement(isNull));
    expect(work([9, 9, 9, 9, 9]).counts, isTrue);
  });

  test('el que no llegó a la raya tiene primeros, pero no últimos ni tiempo por distancia', () {
    final item = work([13, 12, 12]);
    expect(item.firstMs(2), 25000);
    expect([item.wireMs, item.lastMs(1), item.afterMs(1)], everyElement(isNull));
  });

  test('la razón: el lapso no creíble, los lapsos que no coinciden o que no llegó a la raya', () {
    expect(work(five).issue, isNull);
    // Los de Essential Quality del 12-Dic: se muestra su tiempo hasta la raya, pero no cuenta.
    final low = work([10.23, 8.29, 18.27, 14.69], distance: '03 Furlongs');
    expect(low.issue, TrendIssue.lowLap);
    expect(low.lowLaps.map((lap) => lap.lap), [2]);
    expect([low.wireMs, low.shownWireMs], [null, 36790]);
    expect(work([12, 12], numbers: [1, 3], distance: '02 Furlongs').issue, TrendIssue.unmeasured);
    expect(work([12, 12], numbers: [1, 3], distance: '02 Furlongs').shownWireMs, isNull);
    final short = work([13, 12, 12]);
    expect(short.issue, TrendIssue.notReached);
    expect(short.counts, isTrue);
    expect(short.shownWireMs, isNull);
  });

  test('1F no tiene últimos 400, y la salida en la raya solo tiene primeros', () {
    expect(work([12], distance: '01 Furlongs').lastMs(2), isNull);
    final wire = work([13, 12], distance: '02 Furlongs Plus');
    expect(wire.distance.atWire, isTrue);
    expect(wire.firstMs(2), 25000);
    expect([wire.wireMs, wire.afterMs(1)], everyElement(isNull));
  });

  test('no cuenta si le falta un lapso o no se sabe la distancia', () {
    expect(work([12, 12], numbers: [1, 3]).counts, isFalse);
    expect(work([12, 12], distance: '').counts, isFalse);
  });

  test('la distancia confirmada manda si coincide con los lapsos; si no, no cuenta', () {
    final three = work([13, 12, 12], confirmed: 3);
    expect(three.distance.label, '3F');
    expect(three.wireMs, 37000);
    // Con 3 lapsos en 5F, o 3 en 1F, no se sabe qué mide cada lapso.
    expect(work([13, 12, 12], confirmed: 5).counts, isFalse);
    expect(work([13, 12, 12], confirmed: 1).counts, isFalse);
    // Confirmar la misma distancia de la salida no quita los lapsos de después de la raya.
    expect(work([...five, 14], confirmed: 5).afterMs(1), 14000);
  });

  test('el mejor por distancia usa el tiempo hasta la raya, no el total, y deja fuera los gates', () {
    final summary = TrendSummary([
      // Cortado en el primer lapso: en la 2.3.1 ganaba.
      work([12], id: 'cortado'),
      // El más rápido a la raya, aunque siguió: en la 2.3.1 perdía.
      work([...five, 14, 15], id: 'siguio'),
      work([13, 13, 13, 13, 13], id: 'justo'),
      work([13, 12, 12, 12, 12, 12], id: 'gate', distance: 'Gate A'),
      work([13, 12], id: 'dos', distance: '02 Furlongs'),
    ]);
    expect(summary.byDistance.map((best) => best.work.item.id), ['dos', 'siguio']);
    expect(summary.byDistance.last.ms, 61500);
    expect(summary.best.first200!.work.item.id, 'cortado');
    expect(summary.distances.map((entry) => (entry.distance.label, entry.count)), [
      ('2F', 1),
      ('5F', 3),
      ('Gate A', 1),
    ]);
  });

  test('las barras suman todos los trabajos, con lo desconocido al final', () {
    final summary = TrendSummary([
      work([0.3, 12]),
      work(five, surface: 'Turf'),
      work(five, surface: '', distance: ''),
    ]);
    expect(summary.ignored, 2);
    expect(summary.surfaces, [(value: 'Dirt', count: 1), (value: 'Turf', count: 1), (value: '', count: 1)]);
    expect(summary.distances.last.distance.known, isFalse);
    expect(summary.distances.fold(0, (total, entry) => total + entry.count), 3);
  });

  test('el periodo cuenta hacia atrás desde ahora; sin fecha solo entra en «Todo»', () {
    final now = DateTime(2026, 12, 12, 10);
    final works = [
      work(five, id: 'hoy', date: '2026-12-12T06:00:00'),
      work(five, id: 'justo', date: '2026-12-05T10:00:00'),
      work(five, id: 'antes', date: '2026-12-05T09:59:59'),
      work(five, id: 'sin', date: ''),
    ];
    List<String> ids(TrendPeriod period) => [for (final work in worksIn(works, period, now)) work.item.id];
    expect(ids(TrendPeriod.days7), ['hoy', 'justo']);
    expect(ids(TrendPeriod.days30), ['hoy', 'justo', 'antes']);
    expect(ids(TrendPeriod.all), hasLength(4));
    expect(TrendPeriod.parse(null), TrendPeriod.days90);
    expect(TrendPeriod.parse('year'), TrendPeriod.year);
  });

  group('la ficha', () {
    test('mira la distancia más trabajada, o la elegida si la hay; el promedio es de esa distancia', () {
      final works = [
        work([...five, 14], id: 'a', date: '2026-12-10T06:00:00'),
        work([13, 13, 13, 13, 13], id: 'b', date: '2026-12-04T06:00:00'),
        work([13, 12], id: 'c', distance: '02 Furlongs', date: '2026-11-28T06:00:00'),
        // De 5F, pero no cuenta: no entra en el promedio, aunque sale en la lista.
        work([0.2, 12, 12, 12, 12], id: 'd', date: '2026-11-28T07:00:00'),
      ];
      final five5 = HorseTrendSummary(works);
      expect(five5.distance, '5F');
      expect(five5.distances, [(label: '2F', count: 1), (label: '5F', count: 3)]);
      expect(five5.best!.work.item.id, 'a');
      expect(five5.averageMs, (61500 + 65000) ~/ 2);
      expect(five5.last.map((work) => work.item.id), ['a', 'b', 'd']);
      expect(five5.noneCounts, isFalse);
      // Tres días distintos en 12 días: cada 6.
      expect(five5.daysBetween, 6);
      expect(five5.ignored, 1);

      expect(HorseTrendSummary(works, chosen: '2F').averageMs, 25000);
      // Elegida en otro periodo y sin trabajos en este: vuelve a la más trabajada.
      expect(HorseTrendSummary(works, chosen: '6F').distance, '5F');
    });

    test('si ninguno cuenta, la lista los trae y no hay mejor ni promedio', () {
      final summary = HorseTrendSummary([
        work([10.23, 8.29, 18.27, 14.69], distance: '03 Furlongs'),
      ]);
      expect(summary.last, hasLength(1));
      expect([summary.best, summary.averageMs], [null, null]);
      expect(summary.noneCounts, isTrue);
      // El que no llegó a la raya tiene primeros: hay mejores tiempos que mostrar.
      expect(
        HorseTrendSummary([
          work([13, 12, 12]),
        ]).noneCounts,
        isFalse,
      );
    });

    test('a lo sumo 10 trabajos; con un solo día no hay «entre trabajos»', () {
      final works = [for (var i = 0; i < 12; i++) work(five, id: '$i')];
      expect(HorseTrendSummary(works).last, hasLength(trendLastCount));
      expect(HorseTrendSummary(works).daysBetween, isNull);
    });

    test('«Mejor 5F» de la portada sigue la misma regla', () {
      final stats = HorseWorkoutStats.of([
        work([12]),
        work([...five, 14]),
        work([1, 1, 1, 1, 1]),
      ]);
      expect(stats.count, 3);
      expect(stats.bestDistance, '5F');
      expect(stats.bestMs, 61500);
    });
  });
}
