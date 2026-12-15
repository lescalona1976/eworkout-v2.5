import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/horses/horses_api.dart';
import '../../features/horses/horses_repository.dart';
import '../../features/horses/horses_sync.dart';
import '../../features/legacy/legacy_import.dart';
import '../../features/legacy/legacy_notice.dart';
import '../../features/workouts/workouts_api.dart';
import '../../features/workouts/workouts_repository.dart';
import '../../features/workouts/workouts_sync.dart';
import '../api/api_client.dart';
import '../api/api_failure.dart';
import '../db/app_database.dart';
import '../network/connectivity_controller.dart';
import '../session/session_controller.dart';
import 'outbox.dart';
import 'sync_engine.dart';

// La sincronía de la app, sola (CLAUDE.md: el usuario no elige). Cuándo corre (360 de Caballos, § 5.3): al entrar, al guardar
// algo, al volver la señal (`NetworkStatus.recovered`, como `pending_workouts.dart` de eAuction), al volver a la app y cada 5
// minutos con la app abierta; y, si algo quedó esperando, a la hora de su próximo intento. Una sola vuelta a la vez, como las
// preferencias del cronómetro: si se pide otra mientras corre, se repite al terminar.

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final repository = ref.watch(horsesRepositoryProvider);
  final api = ref.watch(horsesApiProvider);
  final workouts = ref.watch(workoutsRepositoryProvider);
  final workoutsApi = ref.watch(workoutsApiProvider);
  return SyncEngine(
    db: ref.watch(appDatabaseProvider),
    api: ref.watch(apiClientProvider),
    // El calendario y los avisos agregan aquí los suyos.
    handlers: [
      HorseSyncHandler(repository, api),
      AccessSyncHandler(repository, api),
      WorkoutSyncHandler(workouts, workoutsApi),
      WorkoutMarkSyncHandler(workouts, workoutsApi),
      WorkoutCommentSyncHandler(workouts, workoutsApi),
    ],
    appliers: [HorsesChangeApplier(repository), WorkoutsChangeApplier(workouts)],
  );
});

final receivedWorkoutsSyncProvider = Provider<ReceivedWorkoutsSync>(
  (ref) => ReceivedWorkoutsSync(ref.watch(workoutsRepositoryProvider), ref.watch(workoutsApiProvider)),
);

class SyncStatus {
  const SyncStatus({this.running = false, this.lastPullAt});

  final bool running;
  final DateTime? lastPullAt;
}

class SyncController extends Notifier<SyncStatus> {
  static const period = Duration(minutes: 5);

  Future<void>? _syncing;
  bool _again = false;
  String? _preparedFor;
  bool _pullFailed = false;
  DateTime? _lastRun;

  static const minGapOnRecovery = Duration(seconds: 2);
  // Al entrar a una pantalla, no más de una vuelta en este lapso: cambiar de pestaña seguido no gasta batería ni datos.
  static const minGapOnOpen = Duration(seconds: 30);
  // La hora de los lapsos de arriba. Las pruebas la adelantan: el reloj falso de `testWidgets` no mueve `DateTime.now()`.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;
  Timer? _retry;

  @override
  SyncStatus build() {
    ref.listen<SessionStatus>(sessionProvider.select((session) => session.status), (previous, next) {
      if (next == SessionStatus.signedIn && previous != SessionStatus.signedIn) unawaited(sync());
    });
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      // Como las preferencias: solo si quedó algo por hacer (algo en la cola, o la última bajada falló). Así una red que va y
      // viene no dispara vueltas en cadena.
      if (NetworkStatus.recovered(previous, next)) unawaited(_syncIfBehind());
    });
    final timer = Timer.periodic(period, (_) => unawaited(sync()));
    final lifecycle = AppLifecycleListener(onResume: () => unawaited(sync()));
    ref.onDispose(() {
      timer.cancel();
      _retry?.cancel();
      lifecycle.dispose();
    });
    if (ref.read(sessionProvider).isSignedIn) scheduleMicrotask(() => unawaited(sync()));
    return const SyncStatus();
  }

  SyncEngine get _engine => ref.read(syncEngineProvider);

  Future<void> _syncIfBehind() async {
    final idUser = ref.read(sessionProvider).user?.id;
    if (idUser == null) return;
    // Una vuelta que acaba de empezar no se repite: una red que parpadea no la encadena.
    final last = _lastRun;
    if (last != null && now().difference(last) < minGapOnRecovery) return;
    if (!_pullFailed && await ref.read(appDatabaseProvider).outboxCount(idUser) == 0) return;
    // Lo que esperaba por falta de red sale ya, sin esperar su turno.
    await ref.read(syncEngineProvider).retryNetwork(idUser);
    await sync();
  }

  // Tras guardar algo: sube ya, sin esperar a nadie.
  void kick() => unawaited(sync());

  // Al entrar a Caballos, Trabajos o Calendario baja lo que cambiaron los demás sin esperar los 5 minutos. Es el precedente de
  // la 2.3.1 (`syncNow()` al abrir cada una, `PULL_SYNC_IMPLEMENTATION_2025_10_18`): un caballo editado en otro teléfono no se
  // veía hasta el reloj (prueba de Luis y Dellys, 14-Dic). Con una vuelta en marcha o reciente no hace nada.
  void pullOnOpen() {
    if (_syncing != null) return;
    final last = _lastRun;
    if (last != null && now().difference(last) < minGapOnOpen) return;
    unawaited(sync());
  }

  // Cuando termine la vuelta en marcha; al instante si no hay ninguna.
  Future<void> get idle => _syncing ?? Future.value();

  Future<void> sync() {
    if (_syncing != null) _again = true;
    return _syncing ??= _loop().whenComplete(() => _syncing = null);
  }

  Future<void> _loop() async {
    if (!ref.mounted) return;
    state = SyncStatus(running: true, lastPullAt: state.lastPullAt);
    try {
      do {
        _again = false;
        await _sync();
      } while (_again && ref.mounted);
    } finally {
      if (ref.mounted) state = SyncStatus(lastPullAt: state.lastPullAt);
    }
  }

  Future<void> _sync() async {
    final session = ref.read(sessionProvider);
    final idUser = session.user?.id;
    if (!session.isSignedIn || idUser == null) return;
    final engine = _engine;
    _lastRun = now();
    try {
      if (_preparedFor != idUser) {
        await engine.prepareAccount(idUser);
        _preparedFor = idUser;
      }
      var report = await engine.push(idUser);
      // Lo que cambió mientras subía sale en la misma vuelta (con tope, para no girar sin fin).
      for (var round = 0; report.again && !report.stopped && round < 3; round++) {
        report = await engine.push(idUser);
      }
      if (!report.stopped) {
        await engine.pull(idUser);
        // Lo recibido por enlace (4.7b): aparte de la bajada. Si falla, lo demás ya quedó y se intenta en la vuelta siguiente.
        try {
          await ref.read(receivedWorkoutsSyncProvider).run(idUser);
        } on ApiFailure catch (failure) {
          debugPrint('SyncController.received => $failure');
        }
        if (ref.mounted) state = SyncStatus(running: true, lastPullAt: DateTime.now());
        // Lo que la 2.3.1 dejó sin subir en este teléfono, una vez por cuenta: con la nube ya bajada se sabe qué le falta. Lo
        // recuperado sube en la vuelta siguiente.
        final recovered = ref.mounted ? await ref.read(legacyImporterProvider).run(idUser) : null;
        if (recovered != null && ref.mounted) {
          _again = true;
          // Si en medio salió de la cuenta, no se anuncia.
          if (ref.read(sessionProvider).user?.id == idUser) {
            ref.read(legacyNoticeProvider.notifier).recovered(recovered);
          }
        }
      }
      _pullFailed = report.stopped;
    } on ApiFailure catch (failure) {
      _pullFailed = true;
      // Sin red o con el servidor caído: todo sigue en el teléfono y se intenta de nuevo sola.
      debugPrint('SyncController.sync => $failure');
    }
    await _scheduleRetry(engine, idUser);
  }

  Future<void> _scheduleRetry(SyncEngine engine, String idUser) async {
    _retry?.cancel();
    final next = await engine.nextAttempt(idUser);
    if (next == null || !ref.mounted) return;
    final wait = next.difference(DateTime.now());
    _retry = Timer(wait.isNegative ? Duration.zero : wait, () => unawaited(sync()));
  }

  // «Por subir» › Reintentar.
  Future<void> retryAll() async {
    final idUser = ref.read(sessionProvider).user?.id;
    if (idUser == null) return;
    await _engine.retryAll(idUser);
    await sync();
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncStatus>(SyncController.new);

// Lo que la cuenta tiene sin subir (pendiente o en cuarentena): el chip «N por subir».
final pendingCountProvider = StreamProvider<int>((ref) {
  final idUser = ref.watch(sessionProvider.select((session) => session.user?.id));
  if (idUser == null) return Stream.value(0);
  return ref.watch(appDatabaseProvider).watchOutboxCount(idUser);
});
