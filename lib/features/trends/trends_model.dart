import '../chronometer/track/track_model.dart';
import '../workouts/workout_models.dart';

// El cálculo de Tendencias (360_TENDENCIAS_20261212; decisiones de Luis, 12-Dic). Todo en milisegundos y en el teléfono, sin Flutter,
// para probar cada regla sin pantalla. Cada lapso son 200 m.

/// Desde cuándo un lapso es creíble: 9 segundos por cada 200 m. El récord de un caballo de carreras está en unos 10,3.
const trendMinLapMs = 9000;

/// Los trabajos del gráfico de la ficha.
const trendLastCount = 10;

/// El periodo: en días; null, todo. Abre en 90 la primera vez.
enum TrendPeriod {
  days7(7),
  days30(30),
  days90(90),
  year(365),
  all(null);

  const TrendPeriod(this.days);

  final int? days;

  static const initial = TrendPeriod.days90;

  static TrendPeriod parse(String? name) => values.firstWhere((period) => period.name == name, orElse: () => initial);

  /// La misma ventana del filtro del carrusel (`WorkoutFilter.matches`): la hora exacta, contada hacia atrás desde ahora.
  bool includes(DateTime? instant, DateTime now) {
    if (days == null) return true;
    return instant != null && !instant.isBefore(now.subtract(Duration(days: days!)));
  }
}

/// De dónde sale el trabajo, ya con la distancia confirmada.
class TrendDistance {
  const TrendDistance._(this.label, this.wireLaps, {this.gate = false});

  /// «5F», «Gate A»; vacía si no se sabe.
  final String label;

  /// El lapso de la raya. En los gates es el 6 (documento de Luis, 6-Oct-2025; `TrackStart.wireLaps`). 0 si sale de la raya; null si
  /// no se sabe.
  final int? wireLaps;
  final bool gate;

  bool get known => wireLaps != null;
  bool get atWire => wireLaps == 0;

  static const unknown = TrendDistance._('', null);

  static TrendDistance of(String distance, {int? confirmed}) {
    final start = TrackStart.values.where((start) => start.distance == distance).firstOrNull;
    if (start != null && start.isGate) return TrendDistance._(distance, start.wireLaps, gate: true);
    if (start == TrackStart.wire) return const TrendDistance._('', 0);
    final furlongs = confirmed != null && confirmed > 0 ? confirmed : distanceFurlongs(distance);
    return furlongs == null ? unknown : TrendDistance._('${furlongs}F', furlongs);
  }
}

/// Por qué un trabajo no da tiempo hasta la raya, en el orden en que se explica: un lapso no creíble, lapsos que no coinciden con la
/// distancia, o que no llegó.
enum TrendIssue { lowLap, unmeasured, notReached }

/// Un trabajo hecho, leído una vez: sus lapsos, su distancia y si cuenta en los mejores tiempos.
class TrendWork {
  TrendWork(this.item)
    : laps = item.laps,
      distance = TrendDistance.of(item.workout.distance, confirmed: item.workout.actualDistanceFurlongs),
      date = item.date,
      instant = item.instant;

  final WorkoutItem item;
  final List<WorkoutLap> laps;
  final TrendDistance distance;
  final DateTime? date;
  final DateTime? instant;

  String? get idHorse => item.horseless ? null : item.workout.idHorse;

  /// Cuenta en los mejores tiempos: se sabe su distancia, no le falta ningún lapso y todos son creíbles. Uno solo por debajo deja
  /// fuera el trabajo completo (Luis, 12-Dic).
  late final bool counts = laps.isNotEmpty && distance.known && _measured && _credible;

  bool get _credible => lowLaps.isEmpty;

  /// Los lapsos por debajo del mínimo.
  late final List<WorkoutLap> lowLaps = [
    for (final lap in laps)
      if (lap.timeMs < trendMinLapMs) lap,
  ];

  /// Por qué no da tiempo hasta la raya; null si lo da. El que solo no llegó sí [counts]: sus primeros lapsos valen.
  TrendIssue? get issue {
    if (!_credible) return TrendIssue.lowLap;
    if (!counts) return TrendIssue.unmeasured;
    return reachedWire ? null : TrendIssue.notReached;
  }

  // Los lapsos van seguidos desde el 1. Con la distancia confirmada, cada lapso son 200 m solo si coinciden: con 3 lapsos en 5F, o con
  // 3 en 1F, no se sabe qué mide cada uno. Si confirma la distancia de la salida, los que sobran son de después de la raya.
  bool get _measured {
    for (var i = 0; i < laps.length; i++) {
      if (laps[i].lap != i + 1) return false;
    }
    final confirmed = item.workout.actualDistanceFurlongs;
    if (confirmed == null || confirmed <= 0 || distance.gate || distance.atWire) return true;
    return laps.length == confirmed ||
        (laps.length > confirmed && confirmed == distanceFurlongs(item.workout.distance));
  }

  bool get reachedWire => distance.known && !distance.atWire && laps.length >= distance.wireLaps!;

  /// El tiempo hasta la raya, si cuenta y llegó.
  int? get wireMs => counts && reachedWire ? _sum(0, distance.wireLaps!) : null;

  /// El tiempo hasta la raya para mostrarlo en la lista, aunque un lapso no sea creíble; null si no se puede medir.
  int? get shownWireMs => reachedWire && _measured ? _sum(0, distance.wireLaps!) : null;

  /// Los primeros [count] lapsos.
  int? firstMs(int count) => counts && laps.length >= count ? _sum(0, count) : null;

  /// Los últimos [count] lapsos antes de la raya.
  int? lastMs(int count) {
    if (!counts || !reachedWire || distance.wireLaps! < count) return null;
    return _sum(distance.wireLaps! - count, distance.wireLaps!);
  }

  /// Los primeros [count] lapsos después de la raya. El que sale de la raya no tiene (la 2.3.1, igual).
  int? afterMs(int count) {
    if (!counts || !reachedWire || laps.length < distance.wireLaps! + count) return null;
    return _sum(distance.wireLaps!, distance.wireLaps! + count);
  }

  int get totalMs => _sum(0, laps.length);

  int _sum(int from, int to) {
    var total = 0;
    for (var i = from; i < to; i++) {
      total += laps[i].timeMs;
    }
    return total;
  }
}

/// Un mejor tiempo y el trabajo donde se hizo.
class TrendBest {
  const TrendBest(this.ms, this.work);

  final int ms;
  final TrendWork work;

  /// El menor. Los trabajos vienen del más nuevo al más viejo: a igual tiempo, queda el más nuevo.
  static TrendBest? of(Iterable<TrendWork> works, int? Function(TrendWork work) time) {
    TrendBest? best;
    for (final work in works) {
      final ms = time(work);
      if (ms != null && (best == null || ms < best.ms)) best = TrendBest(ms, work);
    }
    return best;
  }
}

/// Los seis mejores tiempos: primeros, últimos y después de la raya, en 200 y 400 m.
class TrendBestTimes {
  TrendBestTimes(List<TrendWork> works)
    : first200 = TrendBest.of(works, (work) => work.firstMs(1)),
      first400 = TrendBest.of(works, (work) => work.firstMs(2)),
      last200 = TrendBest.of(works, (work) => work.lastMs(1)),
      last400 = TrendBest.of(works, (work) => work.lastMs(2)),
      after200 = TrendBest.of(works, (work) => work.afterMs(1)),
      after400 = TrendBest.of(works, (work) => work.afterMs(2));

  final TrendBest? first200;
  final TrendBest? first400;
  final TrendBest? last200;
  final TrendBest? last400;
  final TrendBest? after200;
  final TrendBest? after400;
}

/// Una barra: cuántos trabajos hay de [value] (vacío: no se sabe).
typedef TrendCount = ({String value, int count});

List<TrendWork> worksIn(List<TrendWork> works, TrendPeriod period, DateTime now) => [
  for (final work in works)
    if (period.includes(work.instant, now)) work,
];

int notCounted(Iterable<TrendWork> works) => works.where((work) => !work.counts).length;

// De menor a mayor: 1F, 2F…, los gates y, al final, lo desconocido. Lo que sale de la raya va antes de los gates.
int _order(TrendDistance distance) {
  if (!distance.known) return 1000;
  if (distance.atWire) return 99;
  if (distance.gate) return distance.label == TrackStart.gateA.distance ? 100 : 101;
  return distance.wireLaps!;
}

/// La pestaña Tendencias, con los trabajos de un periodo.
class TrendSummary {
  TrendSummary(this.works)
    : best = TrendBestTimes(works),
      ignored = notCounted(works),
      byDistance = _byDistance(works),
      surfaces = _surfaces(works),
      distances = _distances(works);

  final List<TrendWork> works;
  final TrendBestTimes best;

  /// Los que no cuentan en los mejores tiempos.
  final int ignored;

  /// El mejor hasta la raya de cada distancia, sin los gates (la 2.3.1).
  final List<TrendBest> byDistance;
  final List<TrendCount> surfaces;
  final List<({TrendDistance distance, int count})> distances;

  static List<TrendBest> _byDistance(List<TrendWork> works) {
    final best = <String, TrendBest>{};
    for (final work in works) {
      final ms = work.distance.gate ? null : work.wireMs;
      if (ms == null) continue;
      final current = best[work.distance.label];
      if (current == null || ms < current.ms) best[work.distance.label] = TrendBest(ms, work);
    }
    return best.values.toList()..sort((a, b) => _order(a.work.distance).compareTo(_order(b.work.distance)));
  }

  static List<TrendCount> _surfaces(List<TrendWork> works) {
    final counts = <String, int>{};
    for (final work in works) {
      final value = WorkoutValues.surfaces.contains(work.item.workout.surface) ? work.item.workout.surface : '';
      counts[value] = (counts[value] ?? 0) + 1;
    }
    return [
      for (final value in [...WorkoutValues.surfaces, ''])
        if (counts[value] != null) (value: value, count: counts[value]!),
    ];
  }

  static List<({TrendDistance distance, int count})> _distances(List<TrendWork> works) => distanceCounts(works);
}

/// Cuántos trabajos hay de cada distancia, de menor a mayor.
List<({TrendDistance distance, int count})> distanceCounts(List<TrendWork> works) {
  final byOrder = <int, ({TrendDistance distance, int count})>{};
  for (final work in works) {
    final key = _order(work.distance);
    byOrder[key] = (distance: work.distance, count: (byOrder[key]?.count ?? 0) + 1);
  }
  return [for (final key in byOrder.keys.toList()..sort()) byOrder[key]!];
}

/// La pestaña Tendencias de la ficha: los trabajos de un caballo en un periodo, mirando una distancia.
class HorseTrendSummary {
  HorseTrendSummary._(this.works, this.distances, this.distance, this.ofDistance, List<TrendWork> finished)
    : bestTimes = TrendBestTimes(works),
      ignored = notCounted(works),
      best = TrendBest.of(finished, (work) => work.wireMs),
      averageMs = finished.isEmpty
          ? null
          : (finished.fold(0, (total, work) => total + work.wireMs!) / finished.length).round(),
      last = ofDistance.take(trendLastCount).toList(),
      daysBetween = _daysBetween(works);

  /// [chosen] es la distancia elegida. Si el caballo no la trabajó en este periodo, se mira la más trabajada.
  factory HorseTrendSummary(List<TrendWork> works, {String? chosen}) {
    final distances = [
      for (final entry in distanceCounts(works))
        if (entry.distance.known && !entry.distance.atWire) (label: entry.distance.label, count: entry.count),
    ];
    String? distance;
    if (distances.any((entry) => entry.label == chosen)) {
      distance = chosen;
    } else if (distances.isNotEmpty) {
      distance = distances.reduce((a, b) => b.count > a.count ? b : a).label;
    }
    final ofDistance = [
      for (final work in works)
        if (distance != null && work.distance.label == distance) work,
    ];
    final finished = [
      for (final work in ofDistance)
        if (work.wireMs != null) work,
    ];
    return HorseTrendSummary._(works, distances, distance, ofDistance, finished);
  }

  final List<TrendWork> works;
  final List<({String label, int count})> distances;

  /// La distancia que se mira; null si ningún trabajo la tiene.
  final String? distance;
  final TrendBest? best;
  final int? averageMs;

  /// Los de esa distancia, cuenten o no.
  final List<TrendWork> ofDistance;

  /// Los últimos de esa distancia, el más nuevo primero. Salen también los que no cuentan, con su razón (Luis, 12-Dic): el que se
  /// acaba de hacer siempre se ve. [best] y [averageMs] solo miran los que cuentan.
  final List<TrendWork> last;

  /// Cada cuántos días trabaja, contando los días con trabajo; null con un solo día.
  final int? daysBetween;
  final TrendBestTimes bestTimes;
  final int ignored;

  /// Ningún trabajo del periodo cuenta, en ninguna distancia.
  bool get noneCounts => ignored == works.length;

  static int? _daysBetween(List<TrendWork> works) {
    // En UTC, para que un cambio de hora no quite ni ponga un día.
    final days = {
      for (final work in works)
        if (work.date != null) DateTime.utc(work.date!.year, work.date!.month, work.date!.day),
    }.toList()..sort();
    if (days.length < 2) return null;
    final gap = days.last.difference(days.first).inDays / (days.length - 1);
    return gap.round().clamp(1, double.maxFinite.toInt());
  }
}

// Las tres cifras de la ficha (entrega 3): cuántos trabajos, el último y el mejor tiempo en la distancia más trabajada. El mejor sigue
// la regla de Tendencias desde el 12-Dic (Luis): hasta la raya y solo los que cuentan; antes comparaba el tiempo total.
class HorseWorkoutStats {
  const HorseWorkoutStats({required this.count, this.last, this.bestMs, this.bestDistance});

  final int count;
  final DateTime? last;
  final int? bestMs;
  // La distancia corta de la mejor marca: «4F», «Gate A».
  final String? bestDistance;

  // [works] viene del más nuevo al más viejo. A igual número de trabajos, gana la distancia del más reciente.
  static HorseWorkoutStats of(List<TrendWork> works) {
    if (works.isEmpty) return const HorseWorkoutStats(count: 0);
    final byDistance = <String, List<TrendWork>>{};
    for (final work in works) {
      if (work.distance.label.isNotEmpty) byDistance.putIfAbsent(work.distance.label, () => []).add(work);
    }
    String? top;
    for (final entry in byDistance.entries) {
      if (top == null || entry.value.length > byDistance[top]!.length) top = entry.key;
    }
    final best = top == null ? null : TrendBest.of(byDistance[top]!, (work) => work.wireMs);
    return HorseWorkoutStats(count: works.length, last: works.first.date, bestMs: best?.ms, bestDistance: top);
  }
}
