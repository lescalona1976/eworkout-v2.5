import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/session/session_controller.dart';
import '../../core/sync/sync_controller.dart';
import 'workout_models.dart';
import 'workouts_api.dart';
import 'workouts_repository.dart';

// Lo que leen las pantallas de Trabajos: siempre de drift, al instante y sin red.

String? _me(Ref ref) => ref.watch(sessionProvider.select((session) => session.user?.id));

// Todos los que veo, el más nuevo primero (maqueta 2.1: el carrusel abre en el más nuevo).
final workoutsProvider = StreamProvider<List<WorkoutItem>>((ref) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(const []);
  return ref.watch(workoutsRepositoryProvider).watchWorkouts(idUser);
});

// El filtro del carrusel (cuadro 11). Vive mientras la app está abierta; no se guarda.
class WorkoutFilterController extends Notifier<WorkoutFilter> {
  @override
  WorkoutFilter build() => WorkoutFilter.none;

  void set(WorkoutFilter filter) => state = filter;

  void clear() => state = WorkoutFilter.none;
}

final workoutFilterProvider = NotifierProvider<WorkoutFilterController, WorkoutFilter>(WorkoutFilterController.new);

// Lo que muestra el carrusel: todos, con el filtro encima.
final filteredWorkoutsProvider = Provider<AsyncValue<List<WorkoutItem>>>((ref) {
  final filter = ref.watch(workoutFilterProvider);
  return ref.watch(workoutsProvider).whenData((list) {
    if (filter.isEmpty) return list;
    final now = DateTime.now();
    return list.where((item) => filter.matches(item, now)).toList();
  });
});

final workoutProvider = StreamProvider.family<WorkoutItem?, String>((ref, id) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(null);
  return ref.watch(workoutsRepositoryProvider).watchWorkout(idUser, id);
});

final workoutCommentsProvider = StreamProvider.family<List<WorkoutComment>, String>((ref, id) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(const []);
  return ref.watch(workoutsRepositoryProvider).watchComments(idUser, id);
});

// El último trabajo de cada caballo (la tarjeta del caballo y el orden «Último trabajo», maqueta 2.1).
final lastWorkoutByHorseProvider = Provider<Map<String, WorkoutItem>>((ref) {
  final list = ref.watch(workoutsProvider).value ?? const <WorkoutItem>[];
  final byHorse = <String, WorkoutItem>{};
  // La lista viene del más nuevo al más viejo: el primero de cada caballo es su último trabajo.
  for (final item in list) {
    final idHorse = item.workout.idHorse;
    if (idHorse != null) byHorse.putIfAbsent(idHorse, () => item);
  }
  return byHorse;
});

// Los trabajos de un caballo, el más nuevo primero: la pestaña Trabajos de la ficha (entrega 3, Luis 9-Dic). Los mismos del
// carrusel, así que tocar uno lo encuentra ahí.
final horseWorkoutsProvider = Provider.family<AsyncValue<List<WorkoutItem>>, String>(
  (ref, idHorse) => ref
      .watch(workoutsProvider)
      .whenData((list) => list.where((item) => item.workout.idHorse == idHorse && !item.horseless).toList()),
);

// Los agendados de un caballo, de hoy en adelante.
final horseScheduledProvider = StreamProvider.family<List<WorkoutItem>, String>((ref, idHorse) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(const []);
  return ref.watch(workoutsRepositoryProvider).watchScheduled(idUser, idHorse, DateTime.now());
});

// Las tres cifras de la ficha (entrega 3): cuántos trabajos, el último y el mejor tiempo en la distancia más trabajada.
class HorseWorkoutStats {
  const HorseWorkoutStats({required this.count, this.last, this.bestMs, this.bestDistance});

  final int count;
  final DateTime? last;
  final int? bestMs;
  // La distancia corta de la mejor marca: «4F», «Gate A».
  final String? bestDistance;

  // [workouts] viene del más nuevo al más viejo. A igual número de trabajos, gana la distancia del más reciente.
  static HorseWorkoutStats of(List<WorkoutItem> workouts, String Function(WorkoutItem item) distanceOf) {
    if (workouts.isEmpty) return const HorseWorkoutStats(count: 0);
    final byDistance = <String, List<WorkoutItem>>{};
    for (final item in workouts) {
      final distance = distanceOf(item);
      if (distance.isEmpty || item.totalMs <= 0) continue;
      byDistance.putIfAbsent(distance, () => []).add(item);
    }
    String? top;
    for (final entry in byDistance.entries) {
      if (top == null || entry.value.length > byDistance[top]!.length) top = entry.key;
    }
    final best = top == null ? null : byDistance[top]!.map((item) => item.totalMs).reduce((a, b) => a < b ? a : b);
    return HorseWorkoutStats(count: workouts.length, last: workouts.first.date, bestMs: best, bestDistance: top);
  }
}

// Los cambios del usuario: al teléfono ya, y la sincronía los sube en seguida.
class WorkoutsActions {
  WorkoutsActions(this._ref);

  final Ref _ref;

  WorkoutsRepository get _repository => _ref.read(workoutsRepositoryProvider);

  String get _idUser => _ref.read(sessionProvider).user?.id ?? '';

  void _kick() => _ref.read(syncControllerProvider.notifier).kick();

  Future<void> updateFields(String id, Map<String, Object?> changes) async {
    if (await _repository.updateFields(_idUser, id, changes)) _kick();
  }

  // Lo que guarda el cronómetro (fase 1, paso 3): un trabajo por caballo, con los mismos lapsos, campos y sesión, como la
  // 2.3.1 (`_saveWorkout`, CP:4098-4169). Sin caballos, uno sin caballo. La fecha es la hora local del arranque, sin zona; el
  // desfase lo pone el repositorio (04 § 7.5). Se guarda en el teléfono y sube solo. Devuelve los ids, en el orden de los
  // caballos.
  Future<List<String>> createTimed({
    required DateTime startedAt,
    required List<int> lapTotalsMs,
    required List<String> horses,
    required Map<String, Object?> fields,
  }) async {
    final user = _ref.read(sessionProvider).user;
    final name = [user?.firstName ?? '', user?.lastName ?? ''].where((part) => part.isNotEmpty).join(' ');
    final date = localDateTime(startedAt);
    final ids = <String>[
      for (final idHorse in horses.isEmpty ? const <String?>[null] : horses)
        await _repository.create(
          _idUser,
          date: date,
          lapTotalsMs: lapTotalsMs,
          idHorse: idHorse,
          createdByName: name,
          fields: fields,
        ),
    ];
    _kick();
    return ids;
  }

  Future<void> assignHorse(String id, String idHorse) async {
    if (await _repository.assignHorse(_idUser, id, idHorse)) _kick();
  }

  Future<void> setFavorite(String id, bool value) async {
    await _repository.setFavorite(_idUser, id, value);
    _kick();
  }

  Future<void> markSeen(String id) async {
    await _repository.markSeen(_idUser, id);
    _kick();
  }

  Future<void> saveComment(String id, {required String text, required bool visible}) async {
    final user = _ref.read(sessionProvider).user;
    await _repository.saveComment(
      _idUser,
      id,
      text: text,
      visible: visible,
      firstName: user?.firstName ?? '',
      lastName: user?.lastName ?? '',
    );
    _kick();
  }

  Future<void> deleteComment(String id) async {
    await _repository.deleteComment(_idUser, id);
    _kick();
  }

  Future<void> delete(String id) async {
    await _repository.delete(_idUser, id);
    _kick();
  }

  // Pide red (4.2b): quiénes dejan de verlo al cambiar el caballo. Lanza ApiFailure.
  Future<HorseChangePreview> horseChangePreview(String id, String idHorse) =>
      _ref.read(workoutsApiProvider).horseChange(id, idHorse);

  // Pide red (4.7): no va a la cola. Lanza ApiFailure.
  Future<String> shareLink(String id, WorkoutShareOptions options) =>
      _ref.read(workoutsApiProvider).createShareLink(id, options);
}

final workoutsActionsProvider = Provider<WorkoutsActions>(WorkoutsActions.new);
