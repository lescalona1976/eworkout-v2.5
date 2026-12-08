import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/session/session_controller.dart';
import '../../core/storage/preferences.dart';
import '../../core/sync/sync_controller.dart';
import 'horse_models.dart';
import 'horses_repository.dart';

// Lo que leen las pantallas de Caballos: siempre de drift, al instante y sin red.

String? _me(Ref ref) => ref.watch(sessionProvider.select((session) => session.user?.id));

final horsesProvider = StreamProvider<List<HorseItem>>((ref) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(const []);
  return ref.watch(horsesRepositoryProvider).watchHorses(idUser);
});

final horseProvider = StreamProvider.family<HorseItem?, String>((ref, id) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(null);
  return ref.watch(horsesRepositoryProvider).watchHorse(idUser, id);
});

final pendingChangesProvider = StreamProvider<List<PendingChange>>((ref) {
  final idUser = _me(ref);
  if (idUser == null) return Stream.value(const []);
  return ref.watch(horsesRepositoryProvider).watchPending(idUser);
});

// Los cambios del usuario: al teléfono ya, y la sincronía los sube en seguida.
class HorsesActions {
  HorsesActions(this._ref);

  final Ref _ref;

  HorsesRepository get _repository => _ref.read(horsesRepositoryProvider);

  String get _idUser => _ref.read(sessionProvider).user?.id ?? '';

  void _kick() => _ref.read(syncControllerProvider.notifier).kick();

  Future<String> create(HorseDraft draft) async {
    final id = await _repository.create(_idUser, draft);
    _kick();
    return id;
  }

  Future<void> update(String id, HorseDraft draft) async {
    if (await _repository.update(_idUser, id, draft)) _kick();
  }

  Future<void> setFavorite(String id, bool value) async {
    await _repository.setFavorite(_idUser, id, value);
    _kick();
  }

  Future<void> markSeen(String id) async {
    await _repository.markSeen(_idUser, id);
    _kick();
  }

  // Lanza `LastOwnerException` si el caballo nunca subió y soy su Owner.
  Future<void> removeFromList(String id) async {
    await _repository.removeFromList(_idUser, id);
    _kick();
  }

  // Ya se borró en el servidor (borrar para todos): se va del teléfono.
  Future<void> forget(String id) => _repository.forget(_idUser, id);

  Future<bool> nameTaken(String name, {String? exceptId}) => _repository.nameTaken(_idUser, name, exceptId: exceptId);
}

final horsesActionsProvider = Provider<HorsesActions>(HorsesActions.new);

// El orden elegido para la lista, guardado en el teléfono: el mismo al volver a abrir la app.
class HorseSortController extends Notifier<HorseSort> {
  @override
  HorseSort build() => HorseSort.parse(ref.watch(preferencesProvider).horseSort);

  Future<void> select(HorseSort sort) async {
    state = sort;
    await ref.read(preferencesProvider).setHorseSort(sort.name);
  }
}

final horseSortProvider = NotifierProvider<HorseSortController, HorseSort>(HorseSortController.new);
