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

  // Pide red (4.7): no va a la cola. Lanza ApiFailure.
  Future<String> shareLink(String id, WorkoutShareOptions options) =>
      _ref.read(workoutsApiProvider).createShareLink(id, options);
}

final workoutsActionsProvider = Provider<WorkoutsActions>(WorkoutsActions.new);
