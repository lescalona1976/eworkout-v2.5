import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:eworkout/core/api/api_client.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/sync/outbox.dart';
import 'package:eworkout/core/sync/sync_engine.dart';
import 'package:eworkout/features/horses/horse_models.dart';
import 'package:eworkout/features/horses/horses_api.dart';
import 'package:eworkout/features/horses/horses_repository.dart';
import 'package:eworkout/features/horses/horses_sync.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';

// El motor de la sincronía con Caballos, contra el API simulado (360, § 5): sin red, 401, 403, 409, 5xx, reintentos, la bajada
// y el cambio de cuenta. Nada se pierde nunca.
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
  late HorsesRepository repository;
  late SyncEngine engine;
  var now = DateTime.utc(2026, 12, 8, 15);
  var ids = 0;

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    api = FakeApi();
    now = DateTime.utc(2026, 12, 8, 15);
    ids = 0;
    repository = HorsesRepository(db, clock: () => now, newId: () => 'id-${++ids}');
    final horsesApi = HorsesApi(ApiClient(dio: api.dio(), hooks: _Hooks()));
    engine = SyncEngine(
      db: db,
      api: ApiClient(dio: api.dio(), hooks: _Hooks()),
      handlers: [HorseSyncHandler(repository, horsesApi), AccessSyncHandler(repository, horsesApi)],
      appliers: [HorsesChangeApplier(repository)],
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

  const draft = HorseDraft(name: 'Canela', gender: 'filly', color: 'Chestnut', sire: 'Gran Viento');

  // Un caballo ya sincronizado, como lo baja `/sync/changes`.
  Future<void> seed({
    String id = 'h1',
    String access = 'Owner',
    int version = 3,
    String user = 'u1',
    bool isNew = false,
  }) async {
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(id: id, accessType: access, version: version, isNew: isNew)])),
    ]);
    await engine.pull(user);
  }

  test('la espera crece: 30 s, 2 min, 10 min… y se queda en 6 h', () {
    expect(backoffFor(1), const Duration(seconds: 30));
    expect(backoffFor(2), const Duration(minutes: 2));
    expect(backoffFor(3), const Duration(minutes: 10));
    expect(backoffFor(7), const Duration(hours: 6));
    expect(backoffFor(40), const Duration(hours: 6));
  });

  test(
    'sin red, el alta se queda en el teléfono y espera 30 s; al volver la red sube completa con su acceso',
    () async {
      final id = await repository.create('u1', draft);
      expect((await repository.horse('u1', id))!.pending, isTrue);

      final offline = await engine.push('u1');
      expect(offline.stopped, isTrue);
      var rows = await outbox();
      expect(rows.single.attempts, 1);
      expect(rows.single.lastCode, SyncCodes.network);
      expect(rows.single.nextAttemptAt!.toUtc(), now.add(const Duration(seconds: 30)));
      // Antes de su hora no sale.
      api.on('PUT /horses/$id', [FakeReply(201, savedHorse(id: id, accessId: 'id-2', name: 'Canela'))]);
      await engine.push('u1');
      expect(api.calls('PUT /horses/$id'), hasLength(1));

      now = now.add(const Duration(seconds: 31));
      final report = await engine.push('u1');
      expect(report.sent, 1);
      final sent = body('PUT /horses/$id');
      expect(sent['baseVersion'], 0);
      expect(sent['idAccess'], 'id-2');
      expect(sent['name'], 'Canela');
      expect(sent['gender'], 'filly');
      expect(sent['sire'], 'Gran Viento');
      expect(sent.containsKey('dame'), isFalse);
      rows = await outbox();
      expect(rows, isEmpty);
      final item = (await repository.horse('u1', id))!;
      expect(item.pending, isFalse);
      expect(item.horse.version, 1);
      expect(item.level, AccessLevel.owner);
    },
  );

  test('editar sube solo lo cambiado, con la versión que vio', () async {
    await seed();
    await repository.update(
      'u1',
      'h1',
      const HorseDraft(
        name: 'Luna Tormenta',
        gender: 'mare',
        color: 'Chestnut',
        registrationNumber: 'JC-2023-0412',
        dob: '2023-03-14',
      ),
    );
    api.on('PUT /horses/h1', [FakeReply(200, savedHorse(id: 'h1', version: 4, gender: 'mare'))]);
    await engine.push('u1');
    final sent = body('PUT /horses/h1');
    expect(sent['baseVersion'], 3);
    expect(sent['gender'], 'mare');
    // `sire` y `dame` se borraron en el formulario: también cambiaron.
    expect(sent.keys.toSet(), {'baseVersion', 'gender', 'sire', 'dame'});
    expect((await repository.horseRow('h1'))!.version, 4);
  });

  test('409: fusión por campos con la copia del servidor y reintento; gana lo mío en lo que toqué', () async {
    await seed();
    final current = (await repository.horseRow('h1'))!;
    await repository.update(
      'u1',
      'h1',
      HorseDraft(
        name: 'Luna Nueva',
        registrationNumber: current.registrationNumber,
        gender: current.gender!,
        color: current.color,
        sire: current.sire,
        dame: current.dame,
        dob: current.dob,
      ),
    );
    api.on('PUT /horses/h1', [
      FakeReply.error(
        409,
        'VERSION_CONFLICT',
        details: {
          'horse': horseJson(id: 'h1', version: 5, sire: 'Otro Padre'),
          'access': accessJson(),
        },
      ),
      FakeReply(200, savedHorse(id: 'h1', version: 6, name: 'Luna Nueva', sire: 'Otro Padre')),
    ]);
    await engine.push('u1');
    expect(api.calls('PUT /horses/h1'), hasLength(2));
    final retry = body('PUT /horses/h1');
    expect(retry['baseVersion'], 5);
    expect(retry.keys.toSet(), {'baseVersion', 'name'});
    final row = (await repository.horseRow('h1'))!;
    expect(row.name, 'Luna Nueva');
    expect(row.sire, 'Otro Padre');
    expect(row.version, 6);
    expect(row.syncState, RowSync.synced);
    expect(await outbox(), isEmpty);
  });

  test('403: cuarentena con su motivo; el dato no se borra y se ve en «Por subir»', () async {
    await seed(access: 'Trainer');
    await repository.update('u1', 'h1', const HorseDraft(name: 'Sombra', gender: 'gelding', color: 'Black'));
    api.on('PUT /horses/h1', [FakeReply.error(403, 'FORBIDDEN')]);
    await engine.push('u1');
    final row = (await outbox()).single;
    expect(row.state, OutboxState.quarantine);
    expect(row.lastCode, 'FORBIDDEN');
    final horse = (await repository.horseRow('h1'))!;
    expect(horse.name, 'Sombra');
    expect(horse.syncState, RowSync.quarantine);
    final pending = await repository.watchPending('u1').first;
    expect(pending.single.quarantined, isTrue);
    expect(pending.single.horseName, 'Sombra');
    // La cuarentena no vuelve a salir sola…
    await engine.push('u1');
    expect(api.calls('PUT /horses/h1'), hasLength(1));
    // …solo con «Reintentar».
    api.on('PUT /horses/h1', [FakeReply(200, savedHorse(id: 'h1', version: 4, name: 'Sombra'))]);
    await engine.retryAll('u1');
    await engine.push('u1');
    expect(await outbox(), isEmpty);
  });

  test('401: no toca nada y no cuenta como intento', () async {
    await seed();
    await repository.setFavorite('u1', 'h1', true);
    api.on('PUT /horses/h1/me', [FakeReply.error(401, 'UNAUTHORIZED')]);
    final report = await engine.push('u1');
    expect(report.stopped, isTrue);
    final row = (await outbox()).single;
    expect(row.state, OutboxState.pending);
    expect(row.attempts, 0);
    expect((await repository.accessRow('u1', 'h1'))!.isFavorite, isTrue);
  });

  test('5xx: espera creciente, sin cuarentena', () async {
    await seed();
    await repository.setFavorite('u1', 'h1', true);
    api.on('PUT /horses/h1/me', [const FakeReply(503, {})]);
    await engine.push('u1');
    now = now.add(const Duration(minutes: 1));
    await engine.push('u1');
    final row = (await outbox()).single;
    expect(row.state, OutboxState.pending);
    expect(row.attempts, 2);
    expect(row.nextAttemptAt!.toUtc(), now.add(const Duration(minutes: 2)));
  });

  test('el acceso de un caballo nuevo espera a que suba el caballo', () async {
    final id = await repository.create('u1', draft);
    await repository.setFavorite('u1', id, true);
    api.on('PUT /horses/$id', [FakeReply(201, savedHorse(id: id, accessId: 'id-2'))]);
    api.on('PUT /horses/$id/me', [FakeReply(200, savedHorse(id: id, accessId: 'id-2', isFavorite: true))]);
    await engine.push('u1');
    // En la misma vuelta: primero el caballo y después la estrella.
    expect(api.requests.map((r) => '${r.method} ${r.path}'), ['PUT /horses/$id', 'PUT /horses/$id/me']);
    expect(body('PUT /horses/$id/me'), {'isFavorite': true});
    expect(await outbox(), isEmpty);
  });

  test('la bajada no pisa una fila con cambios sin subir', () async {
    await seed();
    await repository.update('u1', 'h1', const HorseDraft(name: 'Mía', gender: 'mare', color: 'Chestnut'));
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(id: 'h1', version: 9, name: 'Del servidor')])),
    ]);
    await engine.pull('u1');
    final row = (await repository.horseRow('h1'))!;
    expect(row.name, 'Mía');
    expect(row.version, 3);
  });

  test('la bajada va por páginas con su cursor, y esconde el caballo con status 0', () async {
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(id: 'h1')], cursor: 'c1', hasMore: true)),
      FakeReply(200, changesPage([horseChange(id: 'h2', status: 0)], cursor: 'c2')),
    ]);
    await engine.pull('u1');
    expect(api.calls('GET /sync/changes')[1].queryParameters['cursor'], 'c1');
    final state = await db.select(db.syncStateTable).getSingle();
    expect(state.cursor, 'c2');
    expect(state.initialSyncCompleted, isTrue);
    final list = await repository.watchHorses('u1').first;
    expect(list.map((item) => item.id), ['h1']);
  });

  test('una baja sin cambios míos lo saca; con cambios, cuarentena con su motivo y escondido', () async {
    await seed(id: 'h1');
    await seed(id: 'h2');
    await repository.setFavorite('u1', 'h2', true);
    api.on('GET /sync/changes', [
      FakeReply(200, changesPage([removedChange('h1', reason: 'access'), removedChange('h2', reason: 'horse')])),
    ]);
    await engine.pull('u1');
    expect(await repository.horseRow('h1'), isNull);
    expect(await repository.horseRow('h2'), isNotNull);
    expect(await repository.watchHorses('u1').first, isEmpty);
    final row = (await outbox()).single;
    expect(row.state, OutboxState.quarantine);
    expect(row.lastCode, SyncCodes.horseDeleted);
    // Descartar se lo lleva del teléfono.
    await engine.discard(row);
    expect(await repository.horseRow('h2'), isNull);
    expect(await outbox(), isEmpty);
  });

  test('quitar de mi lista: se esconde ya y se va al subir; el último Owner vuelve con su motivo', () async {
    await seed(id: 'h1', access: 'Trainer');
    await seed(id: 'h2', access: 'Owner');
    await repository.removeFromList('u1', 'h1');
    await repository.removeFromList('u1', 'h2');
    expect(await repository.watchHorses('u1').first, isEmpty);
    api.on('DELETE /horses/h1/me', [
      const FakeReply(200, {'removed': true}),
    ]);
    api.on('DELETE /horses/h2/me', [FakeReply.error(409, 'LAST_OWNER')]);
    await engine.push('u1');
    expect(await repository.horseRow('h1'), isNull);
    final list = await repository.watchHorses('u1').first;
    expect(list.single.id, 'h2');
    expect(list.single.quarantined, isTrue);
    expect((await outbox()).single.lastCode, SyncCodes.lastOwner);
  });

  test('el último Owner de un caballo que nunca subió no puede quitarlo', () async {
    final id = await repository.create('u1', draft);
    expect(() => repository.removeFromList('u1', id), throwsA(isA<LastOwnerException>()));
  });

  test('cambio de cuenta: lo pendiente de la anterior se guarda escondido; lo sincronizado se borra', () async {
    await seed(id: 'h1', user: 'u1');
    final mine = await repository.create('u1', draft);
    await engine.prepareAccount('u2');
    expect(await repository.horseRow('h1'), isNull);
    expect(await repository.horseRow(mine), isNotNull);
    expect(await repository.watchHorses('u2').first, isEmpty);
    // La cola de u1 no sale con la sesión de u2.
    await engine.push('u2');
    expect(api.requests, hasLength(1));
    // Si u1 vuelve, su alta sube.
    api.on('PUT /horses/$mine', [FakeReply(201, savedHorse(id: mine, accessId: 'id-2'))]);
    await engine.prepareAccount('u1');
    await engine.push('u1');
    expect(await outbox(), isEmpty);
    expect((await repository.horseRow(mine))!.version, 1);
  });

  test('un cambio mientras subía se queda y sube en la vuelta siguiente', () async {
    await seed(isNew: true);
    await repository.setFavorite('u1', 'h1', true);
    api.on('PUT /horses/h1/me', [
      FakeReply(200, savedHorse(id: 'h1', isFavorite: true, isNew: true), delay: const Duration(milliseconds: 30)),
    ]);
    final handler = AccessSyncHandler(repository, HorsesApi(ApiClient(dio: api.dio(), hooks: _Hooks())));
    final pushing = handler.push((await outbox()).single);
    // El usuario abre la ficha («Nuevo» se limpia) mientras viaja la estrella.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    now = now.add(const Duration(seconds: 1));
    await repository.markSeen('u1', 'h1');
    expect(await pushing, PushResult.again);
    final access = (await repository.accessRow('u1', 'h1'))!;
    expect(access.isNew, isFalse);
    expect(access.isFavorite, isTrue);
    expect((await outbox()).single.state, OutboxState.pending);
  });
}
