import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/preferences.dart';
import '../horses/horses_providers.dart';
import '../workouts/workout_models.dart';
import '../workouts/workouts_providers.dart';
import '../workouts/workouts_repository.dart';
import 'trends_model.dart';

// Lo que leen las dos pantallas de Tendencias: los trabajos que ya están en el teléfono, sin red y sin API. Los lapsos se leen una vez
// por cambio de datos, no en cada dibujo.

// Todos los que veo. El bloqueado no ve tendencias de ese caballo, aunque conserve en el carrusel los trabajos de antes (Luis, 8-Dic).
// Lo recibido por enlace tampoco cuenta: es un trabajo suelto que me compartieron, no la historia del caballo (4.7b).
final trendWorksProvider = Provider<AsyncValue<List<TrendWork>>>(
  (ref) => ref
      .watch(workoutsProvider)
      .whenData(
        (list) => [
          for (final item in list)
            if (!item.blocked && item.received == null) TrendWork(item),
        ],
      ),
);

final horseTrendWorksProvider = Provider.family<AsyncValue<List<TrendWork>>, String>(
  (ref, idHorse) => ref
      .watch(trendWorksProvider)
      .whenData(
        (list) => [
          for (final work in list)
            if (work.idHorse == idHorse) work,
        ],
      ),
);

// El periodo, el mismo en las dos pantallas; se recuerda en el teléfono.
class TrendPeriodController extends Notifier<TrendPeriod> {
  @override
  TrendPeriod build() => TrendPeriod.parse(ref.watch(preferencesProvider).trendPeriod);

  Future<void> select(TrendPeriod period) async {
    state = period;
    await ref.read(preferencesProvider).setTrendPeriod(period.name);
  }
}

final trendPeriodProvider = NotifierProvider<TrendPeriodController, TrendPeriod>(TrendPeriodController.new);

// El cálculo del periodo, una vez por cambio.
final trendSummaryProvider = Provider<AsyncValue<TrendSummary>>((ref) {
  final period = ref.watch(trendPeriodProvider);
  return ref.watch(trendWorksProvider).whenData((works) => TrendSummary(worksIn(works, period, DateTime.now())));
});

// El resumen de arriba, que no depende del periodo.
typedef TrendTotals = ({int horses, int works, int scheduled, int active});

const _activeDays = TrendPeriod.days30;

final trendTotalsProvider = Provider<TrendTotals>((ref) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final works = ref.watch(trendWorksProvider).value ?? const <TrendWork>[];
  final horses = ref.watch(horsesProvider).value ?? const [];
  final calendar = ref.watch(calendarProvider).value ?? const <WorkoutItem>[];
  return (
    horses: horses.where((horse) => horse.level.canSee).length,
    works: works.length,
    // De hoy en adelante. En la 2.3.1 daba siempre 0.
    scheduled: calendar
        .where(
          (item) =>
              WorkoutsRepository.scheduled(item.workout) && !item.blocked && !(item.date?.isBefore(today) ?? true),
        )
        .length,
    active: {
      for (final work in works)
        if (work.idHorse != null && _activeDays.includes(work.instant, now)) work.idHorse,
    }.length,
  );
});
