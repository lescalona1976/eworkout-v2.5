import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:eworkout/core/api/api_client.dart';
import 'package:eworkout/core/api/api_failure.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/sync/outbox.dart';
import 'package:eworkout/core/sync/sync_engine.dart';
import 'package:eworkout/features/calendar/schedule_sheet.dart';
import 'package:eworkout/features/chronometer/track/track_model.dart';
import 'package:eworkout/features/horses/horse_models.dart';
import 'package:eworkout/features/horses/horses_api.dart';
import 'package:eworkout/features/horses/horses_repository.dart';
import 'package:eworkout/features/horses/horses_sync.dart';
import 'package:eworkout/features/trends/trends_model.dart';
import 'package:eworkout/features/workouts/workout_models.dart';
import 'package:eworkout/features/workouts/workouts_api.dart';
import 'package:eworkout/features/workouts/workouts_providers.dart';
import 'package:eworkout/features/workouts/workouts_repository.dart';
import 'package:eworkout/features/workouts/workouts_sync.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// Trabajos en el motor de la sincronía, contra el API simulado (04-TRABAJOS; 360 de Caballos, § 5): la bajada, la ventana de
// quién ve, subir lo editado, el 409, el borrado, las marcas, los comentarios y el cambio de cuenta. Nada se pierde nunca.
class _Hooks implements ApiSessionHooks {
  @override
  Future<String?> accessToken() async => 'token';

  @override
  Future<bool> refreshAccess() async => false;

  @override
  void onSessionKicked() {}

  @override
  void onAccountDeleted() {}

  @override
  void onUpdateRequired() {}

  @override
  Future<String> userAgent() async => 'test';
}

void main() {
  late AppDatabase db;
  late FakeApi api;
  late WorkoutsRepository workouts;
  late HorsesRepository horses;
  late SyncEngine engine;
  var now = DateTime.utc(2026, 12, 8, 15);
  var ids = 0;

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    api = FakeApi();
    now = DateTime.utc(2026, 12, 8, 15);
    ids = 0;
    horses = HorsesRepository(db, clock: () => now, newId: () => 'id-${++ids}');
    workouts = WorkoutsRepository(db, clock: () => now, newId: () => 'id-${++ids}', utcOffset: () => -360);
    final client = ApiClient(dio: api.dio(), hooks: _Hooks());
    final horsesApi = HorsesApi(client);
    final workoutsApi = WorkoutsApi(client);
    engine = SyncEngine(
      db: db,
      api: client,
      handlers: [
        HorseSyncHandler(horses, horsesApi),
        AccessSyncHandler(horses, horsesApi),
        WorkoutSyncHandler(workouts, workoutsApi),
        WorkoutMarkSyncHandler(workouts, workoutsApi),
        WorkoutCommentSyncHandler(workouts, workoutsApi),
      ],
      appliers: [HorsesChangeApplier(horses), WorkoutsChangeApplier(workouts)],
      clock: () => now,
    );
  });

  tearDown(() => db.close());

  Map<String, dynamic> body(String route, [int index = -1]) {
    final calls = api.calls(route);
    final call = index < 0 ? calls.last : calls[index];
    return jsonDecode(jsonEncode(call.data)) as Map<String, dynamic>;
  }

  Future<List<OutboxRow>> outbox() => db.select(db.outboxTable).get();

  Future<List<WorkoutItem>> visible([String idUser = 'u1']) => workouts.watchWorkouts(idUser).first;

  // Un caballo y sus trabajos, como los baja `/sync/changes`.
  Future<void> seed(List<Map<String, Object?>> changes, {String access = 'Owner', String user = 'u1'}) async {
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(accessType: access), ...changes])),
    ]);
    await engine.pull(user);
  }

  test('baja el trabajo con sus lapsos y mis marcas; el carrusel va del más nuevo al más viejo', () async {
    await seed([
      workoutChange(id: 'w1', date: '2026-12-01T06:00:00', isNew: true),
      workoutChange(id: 'w2', date: '2026-12-07T06:00:00'),
      // Agendado sin lapsos: es del calendario, no del carrusel.
      workoutChange(id: 'w3', date: '2026-12-09T06:00:00', isCalendar: 1, laps: const []),
      // Sin marca de agendado y sin lapsos (hay 27 en la base): tampoco (Luis, 8-Dic).
      workoutChange(id: 'w4', date: '2026-12-05T06:00:00', laps: const []),
    ]);
    final list = await visible();
    expect(list.map((item) => item.id), ['w2', 'w1']);
    final first = list.last;
    expect(first.isNew, isTrue);
    expect(first.horseName, 'Luna Tormenta');
    expect(first.laps.map((lap) => lap.totalMs), [12300, 24400]);
    expect(first.totalMs, 24400);
    expect(first.weather!.temperature, 22.5);
    expect(first.canEdit, isTrue);
  });

  test('la ficha (entrega 3): los agendados de hoy en adelante y las tres cifras del caballo', () async {
    await seed([
      workoutChange(id: 'w1', date: '2026-12-01T06:00:00'),
      workoutChange(
        id: 'w2',
        date: '2026-12-07T06:00:00',
        laps: const [
          {'lap': 1, 'timeMs': 12000, 'totalMs': 12000, 'speedMph': 37.5},
          {'lap': 2, 'timeMs': 11000, 'totalMs': 23000, 'speedMph': 40.9},
        ],
      ),
      // Agendado para mañana: sale arriba en la lista.
      workoutChange(id: 'w3', date: '2026-12-09T06:30:00', isCalendar: 1, laps: const []),
      // Agendado viejo que nunca se ejecutó: no sale (162 así en la base de prueba).
      workoutChange(id: 'w4', date: '2026-12-01T06:30:00', isCalendar: 1, laps: const []),
    ]);
    final scheduled = await workouts.watchScheduled('u1', 'h1', DateTime(2026, 12, 8, 10)).first;
    expect(scheduled.map((item) => item.id), ['w3']);
    final stats = HorseWorkoutStats.of([for (final item in await visible()) TrendWork(item)]);
    expect(stats.count, 2);
    expect(stats.last, DateTime(2026, 12, 7, 6));
    // Dos lapsos de 5F no llegan a la raya: desde el 12-Dic no hay mejor tiempo (antes, 23.00, el total).
    expect(stats.bestMs, isNull);
    expect(stats.bestDistance, '5F');
    expect(HorseWorkoutStats.of(const []).bestMs, isNull);
  });

  test('zona horaria (04 § 7.5): la hora exacta ordena y decide la ventana; sin desfase, como siempre', () {
    // 6:42 en Costa Rica (−360) son las 12:42 UTC; sin desfase, la hora de este teléfono.
    expect(workoutInstant('2026-12-08T06:42:10', -360), DateTime.utc(2026, 12, 8, 12, 42, 10));
    expect(workoutInstant('2026-12-08 06:42:10', 60), DateTime.utc(2026, 12, 8, 5, 42, 10));
    expect(workoutInstant('2026-12-08T06:42:10', null), DateTime(2026, 12, 8, 6, 42, 10));
    expect(workoutInstant('', -360), isNull);

    WorkoutRow row(String date, int? offset) => WorkoutRow(
      id: 'w',
      idHorse: 'h1',
      date: date,
      utcOffset: offset,
      trainer: '',
      jockey: '',
      racecourse: '',
      surface: '',
      distance: '',
      workoutType: '',
      workoutTime: '',
      trackCondition: '',
      customColor: '',
      isCalendar: false,
      comments: '',
      isVisibleComments: false,
      laps: '[]',
      createdBy: 'u2',
      createdByName: '',
      version: 1,
      dirtyFields: '[]',
      syncState: RowSync.synced,
    );
    UserHorseRow access(String type, {String? first, String? changed}) => UserHorseRow(
      id: 'a',
      idUser: 'u1',
      idHorse: 'h1',
      accessType: type,
      isNew: false,
      isFavorite: false,
      firstAccessAt: first,
      accessChangedAt: changed,
      version: 1,
      dirtyFields: '[]',
      syncState: RowSync.synced,
    );
    // El Guest entró a las 12:00 UTC. 6:30 en Costa Rica son las 12:30 UTC: lo ve. A las 6:30 en UTC+1 son 5:30 UTC: no.
    final guest = access('Guest', first: '2026-12-08T12:00:00.000Z');
    expect(WorkoutsRepository.isVisible(row('2026-12-08T06:30:00', -360), guest, 'u1'), isTrue);
    expect(WorkoutsRepository.isVisible(row('2026-12-08T06:30:00', 60), guest, 'u1'), isFalse);
    // El bloqueado desde las 12:00 UTC: el de Costa Rica de las 6:30 ya es posterior, no lo ve.
    final blocked = access('Blocked', first: '2026-12-01T00:00:00.000Z', changed: '2026-12-08T12:00:00.000Z');
    expect(WorkoutsRepository.isVisible(row('2026-12-08T06:30:00', -360), blocked, 'u1'), isFalse);
    expect(WorkoutsRepository.isVisible(row('2026-12-08T05:30:00', -360), blocked, 'u1'), isTrue);
  });

  test('ventana de quién ve: el Guest desde que entró; el bloqueado, hasta que lo bloquearon', () async {
    // El acceso de prueba: entró el 3-Dic y cambió el 12-Oct.
    await seed([
      workoutChange(id: 'antes', date: '2026-10-01T06:00:00'),
      workoutChange(id: 'medio', date: '2026-11-01T06:00:00'),
      workoutChange(id: 'despues', date: '2026-12-05T06:00:00'),
    ], access: 'Guest');
    expect((await visible()).map((item) => item.id), ['despues']);
    expect((await visible()).single.canEdit, isFalse);
    expect((await visible()).single.canComment, isTrue);

    await seed(const [], access: 'Blocked');
    final blocked = await visible();
    expect(blocked.map((item) => item.id), ['antes']);
    expect(blocked.single.blocked, isTrue);
    expect(blocked.single.canComment, isFalse);
  });

  test('sin caballo: solo lo ve quien lo hizo, y solo él lo edita y le asigna caballo', () async {
    await seed([workoutChange(id: 'mio', idHorse: null), workoutChange(id: 'ajeno', idHorse: null, createdBy: 'u9')]);
    final list = await visible();
    expect(list.map((item) => item.id), ['mio']);
    expect(list.single.horseless, isTrue);
    expect(list.single.canEdit, isTrue);
    expect(list.single.canAssign, isTrue);
  });

  test('el Trainer edita los suyos y no los ajenos', () async {
    await seed([
      workoutChange(id: 'suyo', createdBy: 'u1', date: '2026-12-02T06:00:00'),
      workoutChange(id: 'ajeno', createdBy: 'u9'),
    ], access: 'Trainer');
    final byId = {for (final item in await visible()) item.id: item};
    expect(byId['suyo']!.canEdit, isTrue);
    expect(byId['ajeno']!.canEdit, isFalse);
    expect(byId['ajeno']!.canDelete, isFalse);
  });

  test('cambiar el caballo (4.2b): quién puede, por perfil', () async {
    await seed([
      workoutChange(id: 'suyo', createdBy: 'u1', date: '2026-12-02T06:00:00'),
      workoutChange(id: 'ajeno', createdBy: 'u9'),
      workoutChange(id: 'sin', idHorse: null),
    ], access: 'Trainer');
    var byId = {for (final item in await visible()) item.id: item};
    expect(byId['suyo']!.canChangeHorse, isTrue);
    expect(byId['ajeno']!.canChangeHorse, isFalse);
    // Sin caballo no se cambia: se asigna.
    expect(byId['sin']!.canChangeHorse, isFalse);
    expect(byId['sin']!.canAssign, isTrue);

    await seed([workoutChange(id: 'ajeno', createdBy: 'u9')]);
    byId = {for (final item in await visible()) item.id: item};
    expect(byId['ajeno']!.canChangeHorse, isTrue, reason: 'el Owner, cualquiera');

    await seed([workoutChange(id: 'ajeno', createdBy: 'u9')], access: 'Guest');
    byId = {for (final item in await visible()) item.id: item};
    expect(byId['ajeno']?.canChangeHorse ?? false, isFalse);
  });

  test('cambiar el caballo sube idHorse con baseVersion; al mismo caballo no anota nada', () async {
    await seed([workoutChange(), horseChange(id: 'h2', name: 'Rayo del Bajío', accessType: 'Trainer')]);
    expect(await workouts.assignHorse('u1', 'w1', 'h1'), isFalse);
    expect(await outbox(), isEmpty);
    expect(await workouts.assignHorse('u1', 'w1', 'h2'), isTrue);
    final item = (await visible()).single;
    expect(item.horse?.id, 'h2');
    expect(item.pending, isTrue);

    api.on('PUT /workouts/w1', [FakeReply(200, workoutView(idHorse: 'h2', version: 4))]);
    await engine.push('u1');
    expect(body('PUT /workouts/w1'), {'baseVersion': 3, 'idHorse': 'h2'});
    final row = (await workouts.workoutRow('w1'))!;
    expect(row.idHorse, 'h2');
    expect(row.syncState, RowSync.synced);
    expect(await outbox(), isEmpty);
  });

  test('cambio rechazado: «Por subir» con su motivo; descartar trae el caballo del servidor', () async {
    await seed([workoutChange(), horseChange(id: 'h2', name: 'Rayo del Bajío', accessType: 'Trainer')]);
    await workouts.assignHorse('u1', 'w1', 'h2');
    api.on('PUT /workouts/w1', [FakeReply.error(403, 'FORBIDDEN')]);
    await engine.push('u1');
    final quarantined = (await workouts.workoutRow('w1'))!;
    expect(quarantined.syncState, RowSync.quarantine);
    expect(quarantined.quarantineCode, 'FORBIDDEN');
    final row = (await outbox()).single;
    expect(row.state, OutboxState.quarantine);

    await engine.discard(row);
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(), horseChange(id: 'h2', accessType: 'Trainer'), workoutChange()])),
    ]);
    await engine.pull('u1');
    final back = (await workouts.workoutRow('w1'))!;
    expect(back.idHorse, 'h1');
    expect(back.syncState, RowSync.synced);
    expect(await outbox(), isEmpty);
  });

  test('quien deja de verlo por el cambio recibe la baja y el trabajo se va de su teléfono', () async {
    await seed([workoutChange(createdBy: 'u9')], access: 'Trainer');
    expect(await visible(), hasLength(1));
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([workoutRemoved('w1')])),
    ]);
    await engine.pull('u1');
    expect(await workouts.workoutRow('w1'), isNull);
    expect(await visible(), isEmpty);
  });

  test('editar sube solo lo cambiado con baseVersion y toma la versión de la respuesta', () async {
    await seed([workoutChange()]);
    await workouts.updateFields('u1', 'w1', {'trainer': 'Carlos Vega', 'surface': 'Dirt'});
    expect(decodeDirty((await workouts.workoutRow('w1'))!.dirtyFields), {'trainer'});
    expect((await visible()).single.pending, isTrue);

    api.on('PUT /workouts/w1', [FakeReply(200, workoutView(trainer: 'Carlos Vega', version: 4))]);
    final report = await engine.push('u1');
    expect(report.sent, 1);
    expect(body('PUT /workouts/w1'), {'baseVersion': 3, 'trainer': 'Carlos Vega'});
    final row = (await workouts.workoutRow('w1'))!;
    expect(row.version, 4);
    expect(row.syncState, RowSync.synced);
    expect(await outbox(), isEmpty);
  });

  test('409: fusiona por campos (lo mío se queda, lo demás del servidor) y reintenta con la versión nueva', () async {
    await seed([workoutChange()]);
    await workouts.updateFields('u1', 'w1', {'trainer': 'Carlos Vega'});
    api.on('PUT /workouts/w1', [
      FakeReply.error(409, 'VERSION_CONFLICT', details: workoutView(surface: 'Turf', version: 6)),
      FakeReply(200, workoutView(trainer: 'Carlos Vega', surface: 'Turf', version: 7)),
    ]);
    await engine.push('u1');
    expect(api.calls('PUT /workouts/w1'), hasLength(2));
    expect(body('PUT /workouts/w1'), {'baseVersion': 6, 'trainer': 'Carlos Vega'});
    final row = (await workouts.workoutRow('w1'))!;
    expect(row.surface, 'Turf');
    expect(row.trainer, 'Carlos Vega');
    expect(row.version, 7);
  });

  test('el alta del cronómetro sube completa, con los acumulados en segundos', () async {
    final id = await workouts.create(
      'u1',
      date: '2026-12-08T06:42:10',
      idHorse: null,
      lapTotalsMs: const [12300, 24400],
      fields: const {'surface': 'Dirt', 'distance': '02 Furlongs'},
    );
    final laps = decodeLaps((await workouts.workoutRow(id))!.laps);
    expect(laps.map((lap) => lap.timeMs), [12300, 12100]);
    expect(laps.first.speedMph, 36.37);
    // La misma fórmula del API 1: 13 s dan 34.416 mph.
    expect(lapSpeedMph(13000).toStringAsFixed(3), '34.416');

    api.on('PUT /workouts/$id', [FakeReply(201, workoutView(id: id, idHorse: null, version: 2))]);
    await engine.push('u1');
    final sent = body('PUT /workouts/$id');
    expect(sent['baseVersion'], 0);
    expect(sent['laps'], [12.3, 24.4]);
    expect(sent['date'], '2026-12-08T06:42:10');
    expect(sent['surface'], 'Dirt');
    // El desfase de este teléfono al cronometrar (04 § 7.5).
    expect(sent['utcOffset'], -360);
    expect(sent.containsKey('idHorse'), isFalse);
    expect(sent.containsKey('trainer'), isFalse);
    expect((await workouts.workoutRow(id))!.version, 2);
  });

  test('un trabajo de un caballo que no ha subido espera a su caballo', () async {
    final idHorse = await horses.create('u1', const HorseDraft(name: 'Canela', gender: 'filly', color: 'Chestnut'));
    final id = await workouts.create('u1', date: '2026-12-08T06:42:10', idHorse: idHorse, lapTotalsMs: const [12300]);
    // Sin red para el caballo: el trabajo espera y no cuenta intento.
    await engine.push('u1');
    expect(api.calls('PUT /workouts/$id'), isEmpty);
    final row = (await outbox()).firstWhere((row) => row.entity == WorkoutEntity.workout);
    expect(row.attempts, 0);
  });

  test('borrar se esconde ya y se borra al subir; si nunca subió, se va sin red', () async {
    await seed([workoutChange()]);
    await workouts.delete('u1', 'w1');
    expect(await visible(), isEmpty);
    api.on('DELETE /workouts/w1', [
      FakeReply(200, {'removed': true}),
    ]);
    await engine.push('u1');
    expect(api.calls('DELETE /workouts/w1'), hasLength(1));
    expect(await workouts.workoutRow('w1'), isNull);

    final id = await workouts.create('u1', date: '2026-12-08T06:42:10', lapTotalsMs: const [12300]);
    await workouts.delete('u1', id);
    expect(await workouts.workoutRow(id), isNull);
    expect(await outbox(), isEmpty);
  });

  test('la baja que llega: sin cambios míos se va; con cambios sin subir queda en cuarentena', () async {
    await seed([workoutChange(id: 'w1'), workoutChange(id: 'w2', date: '2026-12-06T06:00:00')]);
    await workouts.updateFields('u1', 'w2', {'trainer': 'Carlos Vega'});
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([workoutRemoved('w1'), workoutRemoved('w2')])),
    ]);
    await engine.pull('u1');
    expect(await workouts.workoutRow('w1'), isNull);
    final kept = (await workouts.workoutRow('w2'))!;
    expect(kept.syncState, RowSync.quarantine);
    expect(kept.quarantineCode, WorkoutCodes.workoutDeleted);
    expect((await outbox()).single.state, OutboxState.quarantine);
    expect(await visible(), isEmpty);
  });

  test(
    'ver un trabajo no le borra los lapsos: la respuesta de mis marcas los trae, y sin ellos se quedan (Luis, 8-Dic)',
    () async {
      await seed([workoutChange(isNew: true)]);
      await workouts.markSeen('u1', 'w1');
      api.on('PUT /workouts/w1/me', [FakeReply(200, workoutView())]);
      await engine.push('u1');
      expect((await visible()).single.laps.map((lap) => lap.totalMs), [12300, 24400]);

      // Una respuesta del servidor sin lapsos (la vista sin `laps`) tampoco los borra.
      await workouts.applyServer('u1', {'workout': workoutView()['workout']});
      expect((await visible()).single.laps.map((lap) => lap.totalMs), [12300, 24400]);
    },
  );

  test('favorito sube por /me y espera mientras el trabajo no haya subido', () async {
    await seed([workoutChange(isNew: true)]);
    await workouts.markSeen('u1', 'w1');
    await workouts.setFavorite('u1', 'w1', true);
    expect((await visible()).single.isFavorite, isTrue);
    api.on('PUT /workouts/w1/me', [FakeReply(200, workoutView(isFavorite: true))]);
    await engine.push('u1');
    expect(body('PUT /workouts/w1/me'), {'isFavorite': true, 'isNew': false});
    expect((await workouts.markRow('u1', 'w1'))!.syncState, RowSync.synced);
  });

  test('comentarios: el creador escribe en el trabajo; los demás, el suyo por /comments/me', () async {
    await seed([workoutChange(createdBy: 'u9'), commentChange(id: 'c-otro', idUser: 'u3')]);
    now = now.add(const Duration(hours: 1));
    await workouts.saveComment('u1', 'w1', text: 'Muy bien', visible: true, firstName: 'Ana', lastName: 'Rojas');
    var list = await workouts.comments('u1', 'w1');
    expect(list.map((comment) => comment.text), ['Salió muy suelta.', 'Muy bien']);
    expect(list.last.mine, isTrue);

    api.on('PUT /workouts/w1/comments/me', [
      FakeReply(200, commentJson(id: 'id-1', idUser: 'u1', comments: 'Muy bien')),
    ]);
    await engine.push('u1');
    expect(body('PUT /workouts/w1/comments/me'), {'id': 'id-1', 'comments': 'Muy bien', 'isVisibleComments': 1});

    await workouts.deleteComment('u1', 'w1');
    list = await workouts.comments('u1', 'w1');
    expect(list.map((comment) => comment.text), ['Salió muy suelta.']);
    api.on('DELETE /workouts/w1/comments/me', [
      FakeReply(200, {'removed': true}),
    ]);
    await engine.push('u1');
    expect(await workouts.commentRow('u1', 'w1'), isNull);

    // El de otro que se volvió privado llega vacío y se quita; su baja también.
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([workoutRemoved('w1', reason: 'comment', idComment: 'c-otro')])),
    ]);
    await engine.pull('u1');
    expect(await workouts.comments('u1', 'w1'), isEmpty);
  });

  test('el comentario del creador va en el PUT del trabajo', () async {
    await seed([workoutChange()]);
    // Privado ya lo era: solo sube el texto.
    await workouts.saveComment('u1', 'w1', text: 'Buen trabajo', visible: false);
    api.on('PUT /workouts/w1', [FakeReply(200, workoutView(comments: 'Buen trabajo', version: 4))]);
    await engine.push('u1');
    expect(body('PUT /workouts/w1'), {'baseVersion': 3, 'comments': 'Buen trabajo'});
    final list = await workouts.comments('u1', 'w1');
    expect(list.single.byCreator, isTrue);
  });

  test('un comentario que baja antes que su trabajo no se pierde', () async {
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(), commentChange(), workoutChange(createdBy: 'u9')])),
    ]);
    await engine.pull('u1');
    expect((await workouts.comments('u1', 'w1')).map((comment) => comment.name), ['Pedro Mora']);
  });

  test('la baja de un caballo trae idHorse y no toca los trabajos; la de un trabajo no toca los caballos', () async {
    await seed([workoutChange()]);
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([workoutRemoved('w1')])),
    ]);
    await engine.pull('u1');
    expect(await horses.horseRow('h1'), isNotNull);
    expect(await workouts.workoutRow('w1'), isNull);
  });

  test('cambio de cuenta: se van los trabajos que la nueva no ve; lo pendiente se queda', () async {
    await seed([workoutChange(id: 'w1'), workoutChange(id: 'w2', idHorse: null, date: '2026-12-02T06:00:00')]);
    await workouts.updateFields('u1', 'w2', {'trainer': 'Carlos Vega'});
    await engine.prepareAccount('u2');
    expect(await workouts.workoutRow('w1'), isNull);
    expect(await workouts.workoutRow('w2'), isNotNull);
    expect(await visible('u2'), isEmpty);
  });

  test('«Por subir» nombra el trabajo por su caballo y su fecha', () async {
    await seed([workoutChange()]);
    await workouts.updateFields('u1', 'w1', {'trainer': 'Carlos Vega'});
    final pending = await horses.watchPending('u1').first;
    expect(pending.single.row.entity, WorkoutEntity.workout);
    expect(pending.single.horseName, 'Luna Tormenta');
    expect(pending.single.workout!.date, '2026-12-07T06:42:10');
  });

  test('la dirección de un archivo: con solo el nombre se le antepone el bucket, como la 2.3.1 (Luis, 8-Dic)', () {
    const bucket = 'https://eworkoutspace.sfo3.digitaloceanspaces.com';
    expect(
      WorkoutMedia.fromJson({'filename': 'a2e3_1698111560052.mp4', 'type': 'video/mp4'}).url,
      '$bucket/a2e3_1698111560052.mp4',
    );
    expect(
      WorkoutMedia.fromJson({'filename': '$bucket/app/x/workout/v.mp4', 'type': 'video/mp4'}).url,
      '$bucket/app/x/workout/v.mp4',
    );
    expect(WorkoutMedia.fromJson({'type': 'video/mp4'}).url, '');
  });

  test('los valores del modelo: tiempos, salidas y filtro', () async {
    expect(formatLapTime(12300), '12.30');
    expect(formatLapTime(61200), '1:01.20');
    expect(distanceShort('05 Furlongs'), '5F');
    expect(distanceShort('Gate A'), 'Gate A');
    // Toda salida del cronómetro es una distancia que el API acepta, y se lee como en la hoja «Agendar»: la raya, «2F+».
    for (final start in TrackStart.values) {
      expect(WorkoutValues.distances, contains(start.distance));
      expect(distanceShort(start.distance), startShort(start));
    }
    expect(distanceShort('02 Furlongs Plus'), '2F+');
    await seed([
      workoutChange(id: 'w1', date: '2026-12-07T06:00:00'),
      workoutChange(id: 'w2', idHorse: null, date: '2026-09-01T06:00:00'),
    ]);
    final list = await visible();
    final at = DateTime(2026, 12, 8);
    expect(list.where((item) => const WorkoutFilter(horseless: true).matches(item, at)).map((i) => i.id), ['w2']);
    expect(list.where((item) => const WorkoutFilter(window: DateWindow.days30).matches(item, at)).map((i) => i.id), [
      'w1',
    ]);
    expect(list.where((item) => const WorkoutFilter(band: DistanceBand.middle).matches(item, at)), hasLength(2));
    // Varios caballos, y «Sin caballo» junto con ellos (Luis, 8-Dic).
    final horse = list.firstWhere((item) => item.id == 'w1').workout.idHorse!;
    ids(WorkoutFilter filter) => list.where((item) => filter.matches(item, at)).map((i) => i.id).toList()..sort();
    expect(ids(WorkoutFilter(idHorses: {horse})), ['w1']);
    expect(ids(WorkoutFilter(idHorses: {horse, 'otro'})), ['w1']);
    expect(ids(WorkoutFilter(idHorses: {horse}, horseless: true)), ['w1', 'w2']);
    expect(ids(const WorkoutFilter(idHorses: {'otro'})), isEmpty);
    expect(const WorkoutFilter(idHorses: {'otro'}).isEmpty, isFalse);
  });

  // Fase 6, el trabajo programado (360 del programado; maquetas 1 y 2 del 10-Dic).
  group('agendados', () {
    test('agendar crea uno por caballo, sin lapsos y con su marca; sube completo sin lapsos', () async {
      final id = await workouts.create(
        'u1',
        date: '2026-12-09T06:30:00',
        idHorse: 'h1',
        lapTotalsMs: const [],
        fields: const {'distance': '04 Furlongs', 'workoutType': 'Breezing', 'isCalendar': true},
      );
      final row = (await workouts.workoutRow(id))!;
      expect(WorkoutsRepository.scheduled(row), isTrue);
      expect(WorkoutsRepository.executed(row), isFalse);

      await seed(const []);
      expect((await workouts.watchCalendar('u1').first).map((item) => item.id), [id]);
      // No sale en el carrusel: no tiene lapsos.
      expect(await visible(), isEmpty);

      api.on('PUT /workouts/$id', [FakeReply(201, workoutView(id: id, isCalendar: 1, laps: const [], version: 1))]);
      await engine.push('u1');
      final sent = body('PUT /workouts/$id');
      expect(sent['isCalendar'], 1);
      expect(sent['date'], '2026-12-09T06:30:00');
      expect(sent.containsKey('laps'), isFalse);
    });

    test(
      'ejecutar: el mismo id recibe los lapsos, la fecha real y deja de ser agendado; el PUT lleva los lapsos',
      () async {
        await seed([workoutChange(id: 'w3', date: '2026-12-09T06:30:00', isCalendar: 1, laps: const [])]);
        final done = await workouts.execute(
          'u1',
          'w3',
          date: '2026-12-09T07:02:00',
          lapTotalsMs: const [12300, 24400],
          fields: const {'surface': 'Dirt', 'trackCondition': 'good'},
        );
        expect(done, isTrue);
        final row = (await workouts.workoutRow('w3'))!;
        expect(row.isCalendar, isFalse);
        expect(row.date, '2026-12-09T07:02:00');
        expect(decodeLaps(row.laps).map((lap) => lap.totalMs), [12300, 24400]);
        // Ya es un trabajo hecho: sale en el carrusel y no en los agendados.
        expect((await visible()).map((item) => item.id), ['w3']);

        api.on('PUT /workouts/w3', [FakeReply(200, workoutView(id: 'w3', date: '2026-12-09T07:02:00', version: 4))]);
        await engine.push('u1');
        final sent = body('PUT /workouts/w3');
        expect(sent['baseVersion'], 3);
        expect(sent['laps'], [12.3, 24.4]);
        expect(sent['isCalendar'], 0);
        expect(sent['date'], '2026-12-09T07:02:00');
        final after = (await workouts.workoutRow('w3'))!;
        expect(after.version, 4);
        expect(decodeDirty(after.dirtyFields), isEmpty);
      },
    );

    // La regla del agendador (04, 4.2c; Luis, 12-Dic): lo agendó u9 con su comentario y lo cronometro yo.
    Map<String, Object?> theirs({String comments = 'Suave'}) => {
      'kind': 'workout',
      'id': 'w3',
      'at': '2026-12-08T15:00:00.000Z',
      ...workoutView(id: 'w3', createdBy: 'u9', comments: comments, isCalendar: 1, laps: const []),
    };
    Future<Map<String, (String, bool)>> comments() async => {
      for (final row in await db.select(db.workoutCommentTable).get())
        row.idUser: (row.comments, row.isVisibleComments),
    };

    test('ejecutar el de otro: pasa a ser mío con mi comentario, y el suyo se queda como suyo', () async {
      await seed([theirs()], access: 'Trainer');
      final done = await workouts.execute(
        'u1',
        'w3',
        date: '2026-12-09T07:02:00',
        lapTotalsMs: const [12300],
        fields: const {'comments': 'Lo hice yo', 'isVisibleComments': true},
        createdByName: 'Ana Rojas',
      );
      expect(done, isTrue);
      final row = (await workouts.workoutRow('w3'))!;
      expect((row.createdBy, row.createdByName, row.comments), ('u1', 'Ana Rojas', 'Lo hice yo'));
      expect((await comments()).keys, ['u9']);
      expect((await comments())['u9']!.$1, 'Suave');
      api.on('PUT /workouts/w3', [FakeReply(200, workoutView(id: 'w3', comments: 'Lo hice yo', version: 4))]);
      await engine.push('u1');
      final sent = body('PUT /workouts/w3');
      expect((sent['comments'], sent['isCalendar']), ('Lo hice yo', 0));
      expect(sent['laps'], [12.3]);
      // Nada va por el comentario aparte: el creador ya soy yo.
      expect(api.calls('PUT /workouts/w3/comments/me'), isEmpty);
      expect(await outbox(), isEmpty);
    });

    test('ejecutar el de otro sin comentario: no manda ninguno', () async {
      await seed([theirs()], access: 'Trainer');
      await workouts.execute('u1', 'w3', date: '2026-12-09T07:02:00', lapTotalsMs: const [12300]);
      expect((await workouts.workoutRow('w3'))!.comments, '');
      api.on('PUT /workouts/w3', [FakeReply(200, workoutView(id: 'w3', version: 4))]);
      await engine.push('u1');
      expect(body('PUT /workouts/w3').containsKey('comments'), isFalse);
    });

    test('ejecutar el de otro con un comentario mío sin subir: va en el trabajo y sale de la cola', () async {
      await seed([theirs(comments: '')], access: 'Trainer');
      await workouts.saveComment('u1', 'w3', text: 'Lo veo bien', visible: true);
      await workouts.execute('u1', 'w3', date: '2026-12-09T07:02:00', lapTotalsMs: const [12300]);
      expect(await comments(), isEmpty);
      expect((await outbox()).single.entity, WorkoutEntity.workout);
      api.on('PUT /workouts/w3', [FakeReply(200, workoutView(id: 'w3', comments: 'Lo veo bien', version: 4))]);
      await engine.push('u1');
      expect(body('PUT /workouts/w3')['comments'], 'Lo veo bien');
    });

    test('se perdió la respuesta: el 409 trae mis mismos lapsos y no se crea otro trabajo', () async {
      await seed([theirs()], access: 'Trainer');
      await workouts.execute('u1', 'w3', date: '2026-12-09T07:02:00', lapTotalsMs: const [12300, 24400]);
      api.on('PUT /workouts/w3', [
        FakeReply.error(
          409,
          'VERSION_CONFLICT',
          details: workoutView(id: 'w3', date: '2026-12-09T07:02:00', version: 4),
        ),
        FakeReply(200, workoutView(id: 'w3', date: '2026-12-09T07:02:00', version: 5)),
      ]);
      await engine.push('u1');
      await engine.push('u1');
      expect(await db.select(db.workoutTable).get(), hasLength(1));
      expect(api.calls('PUT /workouts/w3').last.data as Map, isNot(contains('laps')));
      expect(await outbox(), isEmpty);
    });

    test('ejecutar uno que ya no está, o que ya se hizo, no escribe nada', () async {
      expect(await workouts.execute('u1', 'nada', date: '2026-12-09T07:00:00', lapTotalsMs: const [1000]), isFalse);
      await seed([workoutChange(id: 'w1')]);
      expect(await workouts.execute('u1', 'w1', date: '2026-12-09T07:00:00', lapTotalsMs: const [1000]), isFalse);
      expect(await outbox(), isEmpty);
    });

    test('dos teléfonos: si otro ya lo ejecutó, mis lapsos pasan a un trabajo nuevo y nada se pierde', () async {
      await seed([workoutChange(id: 'w3', date: '2026-12-09T06:30:00', isCalendar: 1, laps: const [])]);
      await workouts.execute('u1', 'w3', date: '2026-12-09T07:05:00', lapTotalsMs: const [13000, 26000]);
      api.on('PUT /workouts/w3', [
        FakeReply.error(
          409,
          'VERSION_CONFLICT',
          details: workoutView(id: 'w3', date: '2026-12-09T07:01:00', version: 4),
        ),
      ]);
      await engine.push('u1');
      // El agendado quedó con lo del otro teléfono.
      final theirs = (await workouts.workoutRow('w3'))!;
      expect(theirs.version, 4);
      expect(theirs.syncState, RowSync.synced);
      // El mío espera en la cola como trabajo nuevo, con mis lapsos, y sube.
      final copy = (await outbox()).single.entityId;
      expect(copy, isNot('w3'));
      expect(decodeLaps((await workouts.workoutRow(copy))!.laps).map((lap) => lap.totalMs), [13000, 26000]);
      api.on('PUT /workouts/$copy', [FakeReply(201, workoutView(id: copy, date: '2026-12-09T07:05:00', version: 1))]);
      await engine.push('u1');
      final sent = body('PUT /workouts/$copy');
      expect(sent['baseVersion'], 0);
      expect(sent['laps'], [13, 26]);
      expect(sent['isCalendar'], 0);
      expect(sent['date'], '2026-12-09T07:05:00');
      expect(api.calls('PUT /workouts/w3'), hasLength(1));
    });

    test(
      'el Calendario agrupa por sesión; los de hoy que puedo cronometrar; los pasados quedan «no se hizo»',
      () async {
        await seed([
          workoutChange(id: 'w1', date: '2026-12-08T06:00:00'),
          workoutChange(id: 'w3', date: '2026-12-08T19:15:00', isCalendar: 1, laps: const []),
          workoutChange(id: 'w4', date: '2026-12-01T06:00:00', isCalendar: 1, laps: const []),
        ]);
        final list = await workouts.watchCalendar('u1').first;
        expect(list.map((item) => item.id), ['w4', 'w1', 'w3']);
        final entries = CalendarEntry.group(list);
        expect(entries, hasLength(3));
        final today = DateTime(2026, 12, 8, 20);
        expect(entries.first.missed(today), isTrue);
        expect(entries.last.missed(today), isFalse);
        expect(entries.last.canRun, isTrue);
        expect(entries[1].scheduled, isFalse);
      },
    );
  });

  // 4.7b: lo recibido por enlace (reglas del 8-Dic, decisiones y maqueta del 14-Dic).
  group('lo recibido por enlace', () {
    ReceivedWorkoutsSync received() =>
        ReceivedWorkoutsSync(workouts, WorkoutsApi(ApiClient(dio: api.dio(), hooks: _Hooks())));

    Future<WorkoutReceivedRow?> row(String id, [String idUser = 'u1']) => workouts.receivedRowOf(idUser, id);

    test(
      'entra con quién lo compartió y el nombre del caballo, de solo lectura, junto a los míos y en orden',
      () async {
        await seed([workoutChange(id: 'w1', date: '2026-12-07T06:00:00')]);
        api.on('GET /workouts/received', [
          FakeReply(200, {
            'received': [receivedJson(id: 'w9', date: '2026-12-05T06:00:00')],
          }),
        ]);
        await received().run('u1');
        final list = await visible();
        expect(list.map((item) => item.id), ['w1', 'w9']);
        final item = list.last;
        expect(item.received!.sharedBy, 'Ana Rojas');
        expect(item.horseName, 'Luna Dorada');
        expect(item.horseless, isFalse);
        expect(item.laps.map((lap) => lap.totalMs), [12300, 24400]);
        expect(item.received!.photos && item.received!.details, isTrue);
        expect([
          item.canEdit,
          item.canShare,
          item.canComment,
          item.canAddFiles,
          item.canAssign,
          item.isNew,
        ], everyElement(isFalse));
        expect(item.workout.comments, '');
        // Nunca entra en `workout`: no pisa la copia completa de otra cuenta.
        expect(await workouts.workoutRow('w9'), isNull);
        // Y se abre por su id, como lo abre el enlace.
        expect((await workouts.watchWorkout('u1', 'w9').first)?.received, isNotNull);
      },
    );

    test('si ya lo veo por la vía normal, manda la normal y la píldora se va', () async {
      await seed([workoutChange(id: 'w1')]);
      api.on('GET /workouts/received', [
        FakeReply(200, {
          'received': [receivedJson(id: 'w1', idHorse: 'h1')],
        }),
      ]);
      await received().run('u1');
      final list = await visible();
      expect(list, hasLength(1));
      expect(list.single.received, isNull);
      expect(list.single.canEdit, isTrue);
    });

    test('sin red, el favorito y «Quitar» se ven ya y esperan; al volver suben y la lista manda', () async {
      await workouts.replaceReceived('u1', [
        receivedJson(id: 'w9'),
        receivedJson(id: 'w8', date: '2026-12-04T06:00:00'),
      ]);
      await workouts.setReceivedFavorite('u1', 'w9', true);
      await workouts.removeReceived('u1', 'w8');
      var list = await visible();
      expect(list.map((item) => item.id), ['w9']);
      expect(list.single.isFavorite, isTrue);
      // Sin red: nada se pierde.
      await expectLater(received().run('u1'), throwsA(isA<ApiFailure>()));
      expect((await row('w9'))!.favoritePending, isTrue);
      expect((await row('w8'))!.removing, isTrue);
      // Una lista que llega antes de subir no pisa lo que espera.
      await workouts.replaceReceived('u1', [receivedJson(id: 'w9')]);
      expect((await row('w9'))!.isFavorite, isTrue);
      expect(await row('w8'), isNotNull);
      // Vuelve la red.
      final before = api.calls('DELETE /workouts/w8/received').length;
      api.on('PUT /workouts/w9/me', [FakeReply(200, receivedJson(id: 'w9', isFavorite: true))]);
      api.on('DELETE /workouts/w8/received', [
        const FakeReply(200, {'removed': true}),
      ]);
      api.on('GET /workouts/received', [
        FakeReply(200, {
          'received': [receivedJson(id: 'w9', isFavorite: true)],
        }),
      ]);
      await received().run('u1');
      expect(body('PUT /workouts/w9/me'), {'isFavorite': true});
      expect(api.calls('DELETE /workouts/w8/received'), hasLength(before + 1));
      expect(await row('w8'), isNull);
      expect((await row('w9'))!.favoritePending, isFalse);
      // Lo borraron, o quien compartió perdió el permiso: la lista ya no lo trae y se va.
      api.on('GET /workouts/received', [
        const FakeReply(200, {'received': <Object>[]}),
      ]);
      await received().run('u1');
      list = await visible();
      expect(list, isEmpty);
    });

    test('el servidor rechaza lo que espera (ya no lo recibo): deja de esperar y la lista decide', () async {
      await workouts.replaceReceived('u1', [receivedJson(id: 'w9')]);
      await workouts.setReceivedFavorite('u1', 'w9', true);
      api.on('PUT /workouts/w9/me', [
        const FakeReply(404, {
          'error': {'code': 'WORKOUT_NOT_FOUND', 'message': 'Workout not found.'},
        }),
      ]);
      api.on('GET /workouts/received', [
        const FakeReply(200, {'received': <Object>[]}),
      ]);
      await received().run('u1');
      expect(await row('w9'), isNull);
    });

    test('«Agregar» lo guarda ya; si lo había quitado sin red, vuelve', () async {
      await workouts.replaceReceived('u1', [receivedJson(id: 'w9')]);
      await workouts.removeReceived('u1', 'w9');
      expect(await visible(), isEmpty);
      await workouts.addReceived('u1', receivedJson(id: 'w9'));
      expect((await visible()).single.received, isNotNull);
      expect((await row('w9'))!.removing, isFalse);
    });

    test('cambio de cuenta: lo recibido de la otra se va, salvo lo que espera; la nueva no lo ve', () async {
      await workouts.replaceReceived('u1', [receivedJson(id: 'w9'), receivedJson(id: 'w8')]);
      await workouts.setReceivedFavorite('u1', 'w8', true);
      await engine.prepareAccount('u2');
      expect(await row('w9'), isNull);
      expect(await row('w8'), isNotNull);
      expect(await visible('u2'), isEmpty);
    });
  });
}
