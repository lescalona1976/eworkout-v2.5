import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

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

// El Calendario (fase 6, maqueta entrega 2): los hechos y los agendados que veo, de drift.
final calendarProvider = StreamProvider<List<WorkoutItem>>((ref) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(const []);
  return ref.watch(workoutsRepositoryProvider).watchCalendar(idUser);
});

// Una tarjeta del Calendario: una sesión (Luis, 10-Dic, entrega 2, punto 1), o un trabajo suelto. Los caballos van juntos.
class CalendarEntry {
  const CalendarEntry(this.items);

  final List<WorkoutItem> items;

  WorkoutItem get first => items.first;
  String get key => first.workout.sessionId ?? first.id;
  bool get scheduled => WorkoutsRepository.scheduled(first.workout);
  DateTime? get date => first.date;
  // El día del calendario: la hora del lugar, la que se muestra.
  DateTime? get day => date == null ? null : DateTime(date!.year, date!.month, date!.day);
  // Los que puedo cronometrar (para ejecutar) y borrar.
  List<WorkoutItem> get trainable => [for (final item in items) if (item.level?.canTrain ?? item.horseless) item];
  bool get canRun => scheduled && trainable.isNotEmpty;
  bool get canDelete => items.any((item) => item.canDelete);
  // Un agendado de un día anterior que nunca se hizo (entrega 2, punto 2): en gris, solo se borra.
  bool missed(DateTime today) => scheduled && day != null && day!.isBefore(DateTime(today.year, today.month, today.day));

  // Agrupa por sesión: misma sesión, mismo estado (agendado o hecho) y misma hora.
  static List<CalendarEntry> group(Iterable<WorkoutItem> list) {
    final groups = <String, List<WorkoutItem>>{};
    for (final item in list) {
      final session = item.workout.sessionId;
      final key = session == null || session.isEmpty
          ? item.id
          : '$session|${WorkoutsRepository.scheduled(item.workout)}|${WorkoutsRepository.dbDateTime(item.workout.date)}';
      groups.putIfAbsent(key, () => []).add(item);
    }
    return [for (final items in groups.values) CalendarEntry(items)];
  }
}

// Los agendados de hoy que puedo cronometrar: el recuadro «Agendados de hoy» del cronómetro (entrega 2, cuadro 5).
final todayScheduledProvider = Provider<List<CalendarEntry>>((ref) {
  final list = ref.watch(calendarProvider).value ?? const <WorkoutItem>[];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (final entry in CalendarEntry.group(list.where((item) => WorkoutsRepository.scheduled(item.workout))))
      if (entry.day == today && entry.canRun) entry,
  ];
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
  // Con un agendado cargado (fase 6), cada caballo que tenía el suyo lo completa con el mismo id (`scheduled`: caballo → id);
  // los agregados en el cronómetro son trabajos nuevos, y si el agendado ya no está, también (nunca se pierden los lapsos).
  Future<List<String>> createTimed({
    required DateTime startedAt,
    required List<int> lapTotalsMs,
    required List<String> horses,
    required Map<String, Object?> fields,
    Map<String, String> scheduled = const {},
  }) async {
    final name = _userName;
    final date = localDateTime(startedAt);
    final ids = <String>[];
    for (final idHorse in horses.isEmpty ? const <String?>[null] : horses) {
      // Sin caballo, la llave es ''.
      final idScheduled = scheduled[idHorse ?? ''];
      if (idScheduled != null && await _execute(idScheduled, date: date, lapTotalsMs: lapTotalsMs, fields: fields)) {
        ids.add(idScheduled);
        continue;
      }
      ids.add(
        await _repository.create(
          _idUser,
          date: date,
          lapTotalsMs: lapTotalsMs,
          idHorse: idHorse,
          createdByName: name,
          fields: fields,
        ),
      );
    }
    _kick();
    return ids;
  }

  // El comentario del creador solo lo escribe el creador (el API responde 400 `CREATOR_COMMENT_ONLY`): si el agendado es de otro,
  // mi comentario va como el mío (4.4), y nada se pierde.
  Future<bool> _execute(
    String id, {
    required String date,
    required List<int> lapTotalsMs,
    required Map<String, Object?> fields,
  }) async {
    final row = await _repository.workoutRow(id);
    final theirs = row != null && row.createdBy != _idUser;
    final text = '${fields['comments'] ?? ''}'.trim();
    final mine = theirs ? ({...fields}..remove('comments')..remove('isVisibleComments')) : fields;
    if (!await _repository.execute(_idUser, id, date: date, lapTotalsMs: lapTotalsMs, fields: mine)) return false;
    if (theirs && text.isNotEmpty) {
      final user = _ref.read(sessionProvider).user;
      await _repository.saveComment(
        _idUser,
        id,
        text: text,
        visible: fields['isVisibleComments'] == true,
        firstName: user?.firstName ?? '',
        lastName: user?.lastName ?? '',
      );
    }
    return true;
  }

  String get _userName {
    final user = _ref.read(sessionProvider).user;
    return [user?.firstName ?? '', user?.lastName ?? ''].where((part) => part.isNotEmpty).join(' ');
  }

  // Agendar (fase 6, maqueta entrega 1, cuadro 2): un trabajo por caballo, sin lapsos y con la marca de agendado; la misma
  // sesión si son varios. Al teléfono ya, y sube solo; al subir, el API avisa a los demás usuarios de cada caballo.
  Future<List<String>> schedule({
    required DateTime at,
    required List<String> horses,
    required String distance,
    String comment = '',
  }) async {
    final name = _userName;
    final text = comment.trim();
    final fields = <String, Object?>{
      'distance': distance,
      'workoutType': 'Breezing',
      'isCalendar': true,
      if (horses.length > 1) 'sessionId': const Uuid().v4(),
      if (text.isNotEmpty) ...{'comments': text, 'isVisibleComments': true},
    };
    final ids = <String>[
      for (final idHorse in horses)
        await _repository.create(
          _idUser,
          date: localDateTime(at),
          lapTotalsMs: const [],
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
