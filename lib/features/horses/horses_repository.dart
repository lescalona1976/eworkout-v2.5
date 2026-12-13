import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/db/app_database.dart';
import '../../core/sync/outbox.dart';
import 'horse_models.dart';

// Los caballos en el teléfono (360 de Caballos, § 5): se leen siempre de drift, al instante y sin red; cada cambio se guarda con
// su anotación en la cola en una sola transacción, y la sincronía lo sube sola. Lo que llega del servidor (la bajada, la
// respuesta de una subida o de un 409) entra por `applyServer`, que nunca pisa una fila con cambios sin subir.

abstract final class OutboxEntity {
  static const horse = 'horse';
  // Mi acceso, por el id del caballo (los endpoints son `/horses/:id/me`).
  static const access = 'access';
}

// El último Owner no puede quitar el caballo de su lista (409 `LAST_OWNER`). Si el caballo nunca subió, el teléfono ya lo sabe.
class LastOwnerException implements Exception {
  const LastOwnerException();
}

class HorsesRepository {
  HorsesRepository(this.db, {DateTime Function()? clock, String Function()? newId})
    : _clock = clock ?? DateTime.now,
      _newId = newId ?? const Uuid().v4;

  final AppDatabase db;
  final DateTime Function() _clock;
  final String Function() _newId;

  // Los campos del caballo que el teléfono edita y sube (03-CABALLOS, 4.2).
  static const editableFields = [
    'name',
    'registrationNumber',
    'gender',
    'color',
    'breed',
    'sire',
    'dame',
    'dob',
    'weight',
    'height',
  ];

  static const _removalCodes = [SyncCodes.accessRemoved, SyncCodes.horseDeleted];

  // ---------------------------------------------------------------------------------------------------------------- Lectura

  JoinedSelectStatement<HasResultSet, dynamic> _joined(String idUser) {
    final outbox = db.outboxTable;
    return db.select(db.userHorseTable).join([
      innerJoin(db.horseTable, db.horseTable.id.equalsExp(db.userHorseTable.idHorse)),
      // La baja de mi lista que espera la red: el caballo ya no se ve.
      leftOuterJoin(
        outbox,
        outbox.entity.equals(OutboxEntity.access) &
            outbox.entityId.equalsExp(db.userHorseTable.idHorse) &
            outbox.idUser.equals(idUser) &
            outbox.op.equals(OutboxOp.delete),
      ),
    ])..where(
      db.userHorseTable.idUser.equals(idUser) &
          db.horseTable.status.equals(1) &
          (db.userHorseTable.quarantineCode.isNull() | db.userHorseTable.quarantineCode.isNotIn(_removalCodes)),
    );
  }

  HorseItem? _item(TypedResult row) {
    final removal = row.readTableOrNull(db.outboxTable);
    // Mientras espera, se esconde; si el servidor lo rechazó (cuarentena), vuelve a la lista.
    if (removal != null && removal.state == OutboxState.pending) return null;
    return HorseItem(horse: row.readTable(db.horseTable), access: row.readTable(db.userHorseTable));
  }

  // El orden de entrada, el nombre de la A a la Z (Luis, 8-Dic). La lista aplica encima el que elija el usuario (`HorseSort`).
  static int compare(HorseItem a, HorseItem b) => HorseSort.name.compare(a, b);

  Stream<List<HorseItem>> watchHorses(String idUser) =>
      _joined(idUser).watch().map((rows) => rows.map(_item).whereType<HorseItem>().toList()..sort(compare));

  Stream<HorseItem?> watchHorse(String idUser, String idHorse) {
    final query = _joined(idUser)..where(db.horseTable.id.equals(idHorse));
    return query.watch().map((rows) => rows.isEmpty ? null : _item(rows.first));
  }

  Future<HorseItem?> horse(String idUser, String idHorse) async {
    final query = _joined(idUser)..where(db.horseTable.id.equals(idHorse));
    final rows = await query.get();
    return rows.isEmpty ? null : _item(rows.first);
  }

  // «Por subir»: lo de la cuenta, primero lo más viejo. Trabajos usa la misma cola: se une a su trabajo y al caballo de este.
  Stream<List<PendingChange>> watchPending(String idUser) {
    final workoutHorse = db.alias(db.horseTable, 'workout_horse');
    final query =
        db.select(db.outboxTable).join([
            leftOuterJoin(db.horseTable, db.horseTable.id.equalsExp(db.outboxTable.entityId)),
            leftOuterJoin(db.workoutTable, db.workoutTable.id.equalsExp(db.outboxTable.entityId)),
            leftOuterJoin(workoutHorse, workoutHorse.id.equalsExp(db.workoutTable.idHorse)),
          ])
          ..where(db.outboxTable.idUser.equals(idUser))
          ..orderBy([OrderingTerm.asc(db.outboxTable.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          PendingChange(
            row: row.readTable(db.outboxTable),
            horseName: row.readTableOrNull(db.horseTable)?.name ?? row.readTableOrNull(workoutHorse)?.name ?? '',
            horseVersion: row.readTableOrNull(db.horseTable)?.version ?? 0,
            workout: row.readTableOrNull(db.workoutTable),
          ),
      ],
    );
  }

  Future<HorseRow?> horseRow(String id) =>
      (db.select(db.horseTable)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<UserHorseRow?> accessRow(String idUser, String idHorse) => (db.select(
    db.userHorseTable,
  )..where((row) => row.idUser.equals(idUser) & row.idHorse.equals(idHorse))).getSingleOrNull();

  // Ya tienes un caballo con ese nombre: aviso suave en el formulario (hay 14 repetidos hoy).
  Future<bool> nameTaken(String idUser, String name, {String? exceptId}) async {
    final rows = await _joined(idUser).get();
    final wanted = name.trim().toLowerCase();
    return rows.any((row) {
      final horse = row.readTable(db.horseTable);
      return horse.id != exceptId && horse.name.trim().toLowerCase() == wanted;
    });
  }

  // -------------------------------------------------------------------------------------------------------------- Escritura

  DateTime get _now => _clock();

  String _iso(DateTime at) => at.toUtc().toIso8601String();

  // Un caballo nuevo: el caballo, mi acceso de Owner (el id nace aquí, § 5.2) y su anotación en la cola.
  // Con [id], uno que la 2.3.1 creó en este teléfono y nunca subió: conserva el suyo.
  Future<String> create(String idUser, HorseDraft draft, {String? id}) async {
    final idHorse = id ?? _newId();
    final now = _now;
    await db.transaction(() async {
      final fields = draft.toFields();
      await db
          .into(db.horseTable)
          .insert(
            HorseTableCompanion.insert(
              id: idHorse,
              name: Value(draft.name),
              registrationNumber: Value(draft.registrationNumber),
              gender: Value(draft.gender),
              color: Value(draft.color),
              sire: Value(draft.sire),
              dame: Value(draft.dame),
              dob: Value(draft.dob),
              weight: Value(draft.weight),
              height: Value(draft.height),
              registerDate: Value(_iso(now)),
              createdBy: Value(idUser),
              updatedBy: Value(idUser),
              localUpdatedAt: Value(now),
              dirtyFields: Value(encodeDirty(fields.keys)),
              syncState: const Value(RowSync.pending),
            ),
          );
      await db
          .into(db.userHorseTable)
          .insert(
            UserHorseTableCompanion.insert(
              id: _newId(),
              idUser: idUser,
              idHorse: idHorse,
              accessType: AccessLevel.owner.code,
              firstAccessAt: Value(_iso(now)),
              accessChangedAt: Value(_iso(now)),
              registerDate: Value(_iso(now)),
              createdBy: Value(idUser),
              localUpdatedAt: Value(now),
              // Lo crea el servidor con el alta (idAccess): no lleva fila propia en la cola.
            ),
          );
      await db.enqueue(entity: OutboxEntity.horse, entityId: idHorse, op: OutboxOp.upsert, idUser: idUser, now: now);
    });
    return idHorse;
  }

  // Editar: solo se anotan los campos que cambiaron, para la fusión por campos de un 409.
  Future<bool> update(String idUser, String id, HorseDraft draft) async {
    final current = await horseRow(id);
    if (current == null) return false;
    final before = _fieldsOf(current);
    final after = draft.toFields();
    final changed = [
      for (final entry in after.entries)
        if (!_same(before[entry.key], entry.value)) entry.key,
    ];
    if (changed.isEmpty) return false;
    final now = _now;
    await db.transaction(() async {
      await (db.update(db.horseTable)..where((row) => row.id.equals(id))).write(
        HorseTableCompanion(
          name: Value(draft.name),
          registrationNumber: Value(draft.registrationNumber),
          gender: Value(draft.gender),
          color: Value(draft.color),
          sire: Value(draft.sire),
          dame: Value(draft.dame),
          dob: Value(draft.dob),
          weight: Value(draft.weight),
          height: Value(draft.height),
          updatedBy: Value(idUser),
          localUpdatedAt: Value(now),
          dirtyFields: Value(encodeDirty({...decodeDirty(current.dirtyFields), ...changed})),
          syncState: const Value(RowSync.pending),
          quarantineCode: const Value(null),
        ),
      );
      await db.enqueue(entity: OutboxEntity.horse, entityId: id, op: OutboxOp.upsert, idUser: idUser, now: now);
    });
    return true;
  }

  // La estrella y «Nuevo»: mi marca sobre el caballo (`PUT /horses/:id/me`).
  Future<void> setFavorite(String idUser, String idHorse, bool value) => _mark(idUser, idHorse, isFavorite: value);

  // «Nuevo» se limpia al abrir la ficha (360, 4.2).
  Future<void> markSeen(String idUser, String idHorse) => _mark(idUser, idHorse, isNew: false);

  Future<void> _mark(String idUser, String idHorse, {bool? isFavorite, bool? isNew}) async {
    final current = await accessRow(idUser, idHorse);
    if (current == null) return;
    if ((isFavorite == null || isFavorite == current.isFavorite) && (isNew == null || isNew == current.isNew)) return;
    final now = _now;
    await db.transaction(() async {
      await (db.update(db.userHorseTable)..where((row) => row.id.equals(current.id))).write(
        UserHorseTableCompanion(
          isFavorite: isFavorite == null ? const Value.absent() : Value(isFavorite),
          isNew: isNew == null ? const Value.absent() : Value(isNew),
          localUpdatedAt: Value(now),
          dirtyFields: Value(
            encodeDirty({
              ...decodeDirty(current.dirtyFields),
              if (isFavorite != null) 'isFavorite',
              if (isNew != null) 'isNew',
            }),
          ),
          syncState: const Value(RowSync.pending),
          quarantineCode: const Value(null),
        ),
      );
      await db.enqueue(entity: OutboxEntity.access, entityId: idHorse, op: OutboxOp.upsert, idUser: idUser, now: now);
    });
  }

  // Quitar de mi lista (`DELETE /horses/:id/me`): se esconde ya y se quita al subir. Los demás lo siguen teniendo.
  Future<void> removeFromList(String idUser, String idHorse) async {
    final horse = await horseRow(idHorse);
    final access = await accessRow(idUser, idHorse);
    if (horse == null || access == null) return;
    // Nunca subió y soy su único Owner: el servidor diría `LAST_OWNER`.
    if (horse.version == 0 && AccessLevel.parse(access.accessType) == AccessLevel.owner) {
      throw const LastOwnerException();
    }
    final now = _now;
    await db.transaction(() async {
      await (db.update(db.userHorseTable)..where((row) => row.id.equals(access.id))).write(
        UserHorseTableCompanion(
          localUpdatedAt: Value(now),
          syncState: const Value(RowSync.pending),
          quarantineCode: const Value(null),
        ),
      );
      await db.enqueue(entity: OutboxEntity.access, entityId: idHorse, op: OutboxOp.delete, idUser: idUser, now: now);
    });
  }

  // El caballo se fue del teléfono: lo borraron para todos, me quité o descarté una baja. Se lleva mis anotaciones en la cola.
  // Si otra cuenta del teléfono lo tiene (con algo pendiente), el caballo se queda para ella.
  Future<void> forget(String idUser, String idHorse) => db.transaction(() async {
    await (db.delete(db.userHorseTable)..where((row) => row.idUser.equals(idUser) & row.idHorse.equals(idHorse))).go();
    await (db.delete(db.outboxTable)..where((row) => row.idUser.equals(idUser) & row.entityId.equals(idHorse))).go();
    final others = await (db.select(db.userHorseTable)..where((row) => row.idHorse.equals(idHorse))).get();
    if (others.isEmpty) await (db.delete(db.horseTable)..where((row) => row.id.equals(idHorse))).go();
  });

  // ------------------------------------------------------------------------------------------------------- Lo del servidor

  // El caballo y mi acceso como los manda el servidor (03-CABALLOS, 4.1). Con `force`, aunque la fila tenga cambios sin subir:
  // solo lo usa la subida cuando el dato no cambió mientras viajaba.
  Future<void> applyServer(
    String idUser,
    Map<String, dynamic>? horse,
    Map<String, dynamic>? access, {
    bool forceHorse = false,
    bool forceAccess = false,
  }) async {
    if (horse != null && horse['id'] != null) {
      final id = '${horse['id']}';
      final local = await horseRow(id);
      if (local == null || forceHorse || local.syncState == RowSync.synced) {
        await db.into(db.horseTable).insertOnConflictUpdate(_horseCompanion(horse));
      }
      if (access != null && access['id'] != null) {
        final mine = await accessRow(idUser, id);
        if (mine == null || forceAccess || mine.syncState == RowSync.synced) {
          // Un acceso con otro id (por ejemplo, rehecho en el servidor) reemplaza al mío.
          if (mine != null && mine.id != '${access['id']}') {
            await (db.delete(db.userHorseTable)..where((row) => row.id.equals(mine.id))).go();
          }
          await db.into(db.userHorseTable).insertOnConflictUpdate(_accessCompanion(idUser, id, access));
        }
      }
    }
  }

  // La respuesta de subir o quitar la foto (`{horse, access}`, 04 §4.6). Si el caballo no tiene cambios sin subir, entra
  // completo, con su versión nueva. Si los tiene, solo cambia la foto: la versión queda, y la subida de esos cambios recibe un
  // 409 que fusiona por campos y trae la versión del servidor. Nunca pisa lo que el usuario escribió.
  Future<void> applyPhoto(String idUser, Map<String, dynamic> response) async {
    final horse = response['horse'];
    if (horse is! Map || horse['id'] == null) return;
    final server = Map<String, dynamic>.from(horse);
    final access = response['access'] is Map ? Map<String, dynamic>.from(response['access'] as Map) : null;
    final local = await horseRow('${server['id']}');
    if (local == null) return;
    if (local.syncState == RowSync.synced) return applyServer(idUser, server, access);
    await (db.update(
      db.horseTable,
    )..where((row) => row.id.equals(local.id))).write(HorseTableCompanion(media: Value(_mediaText(server['media']))));
  }

  static String? _text(Object? value) => value == null ? null : '$value';

  static double? _number(Object? value) => switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };

  static bool _flag(Object? value) => value == true || value == 1 || value == '1';

  static String? _mediaText(Object? media) => switch (media) {
    null => null,
    final String text => text,
    _ => jsonEncode(media),
  };

  // El bloqueado solo recibe `id`, `name` y `media`: lo demás queda vacío.
  HorseTableCompanion _horseCompanion(Map<String, dynamic> json) => HorseTableCompanion(
    id: Value('${json['id']}'),
    name: Value('${json['name'] ?? ''}'),
    registrationNumber: Value(_text(json['registrationNumber'])),
    gender: Value(_text(json['gender'])),
    color: Value(_text(json['color'])),
    breed: Value(_text(json['breed'])),
    sire: Value(_text(json['sire'])),
    dame: Value(_text(json['dame'])),
    dob: Value(_dobText(json['dob'])),
    weight: Value(_number(json['weight'])),
    height: Value(_number(json['height'])),
    media: Value(_mediaText(json['media'])),
    status: Value((json['status'] as num?)?.toInt() ?? 1),
    registerDate: Value(_text(json['registerDate'])),
    createdBy: Value(_text(json['createdBy'])),
    updatedBy: Value(_text(json['updatedBy'])),
    version: Value((json['version'] as num?)?.toInt() ?? 1),
    serverUpdatedAt: Value(_text(json['updatedAt'])),
    dirtyFields: const Value('[]'),
    syncState: const Value(RowSync.synced),
    quarantineCode: const Value(null),
  );

  // La base manda la fecha sola («2023-03-14») o con hora: se guarda la fecha.
  static String? _dobText(Object? value) {
    final text = _text(value);
    if (text == null || text.isEmpty) return null;
    return text.length >= 10 ? text.substring(0, 10) : text;
  }

  UserHorseTableCompanion _accessCompanion(String idUser, String idHorse, Map<String, dynamic> json) =>
      UserHorseTableCompanion(
        id: Value('${json['id']}'),
        idUser: Value(idUser),
        idHorse: Value(idHorse),
        accessType: Value('${json['accessType'] ?? AccessLevel.blocked.code}'),
        isNew: Value(_flag(json['isNew'])),
        isFavorite: Value(_flag(json['isFavorite'])),
        firstAccessAt: Value(_text(json['firstAccessAt'])),
        accessChangedAt: Value(_text(json['accessChangedAt'])),
        registerDate: Value(_text(json['registerDate'])),
        createdBy: Value(_text(json['createdBy'])),
        version: Value((json['version'] as num?)?.toInt() ?? 1),
        serverUpdatedAt: Value(_text(json['updatedAt'])),
        dirtyFields: const Value('[]'),
        syncState: const Value(RowSync.synced),
        quarantineCode: const Value(null),
      );

  // El 409: los campos que no toqué toman la copia del servidor; los míos se quedan, y la versión pasa a la del servidor.
  Future<void> mergeHorse(String id, Map<String, dynamic> server) async {
    final local = await horseRow(id);
    if (local == null) return;
    final dirty = decodeDirty(local.dirtyFields);
    final merged = _horseCompanion(server);
    final mine = _fieldsOf(local);
    await (db.update(db.horseTable)..where((row) => row.id.equals(id))).write(
      merged.copyWith(
        name: dirty.contains('name') ? Value(local.name) : merged.name,
        registrationNumber: dirty.contains('registrationNumber')
            ? Value(mine['registrationNumber'] as String?)
            : merged.registrationNumber,
        gender: dirty.contains('gender') ? Value(local.gender) : merged.gender,
        color: dirty.contains('color') ? Value(local.color) : merged.color,
        breed: dirty.contains('breed') ? Value(local.breed) : merged.breed,
        sire: dirty.contains('sire') ? Value(local.sire) : merged.sire,
        dame: dirty.contains('dame') ? Value(local.dame) : merged.dame,
        dob: dirty.contains('dob') ? Value(local.dob) : merged.dob,
        weight: dirty.contains('weight') ? Value(local.weight) : merged.weight,
        height: dirty.contains('height') ? Value(local.height) : merged.height,
        dirtyFields: Value(local.dirtyFields),
        syncState: const Value(RowSync.pending),
        localUpdatedAt: Value(local.localUpdatedAt),
      ),
    );
  }

  Future<void> mergeAccess(String idUser, String idHorse, Map<String, dynamic> server) async {
    final local = await accessRow(idUser, idHorse);
    if (local == null) return;
    final dirty = decodeDirty(local.dirtyFields);
    await (db.update(db.userHorseTable)..where((row) => row.id.equals(local.id))).write(
      UserHorseTableCompanion(
        accessType: Value('${server['accessType'] ?? local.accessType}'),
        isFavorite: dirty.contains('isFavorite') ? Value(local.isFavorite) : Value(_flag(server['isFavorite'])),
        isNew: dirty.contains('isNew') ? Value(local.isNew) : Value(_flag(server['isNew'])),
        version: Value((server['version'] as num?)?.toInt() ?? local.version),
        serverUpdatedAt: Value(_text(server['updatedAt'])),
      ),
    );
  }

  static Map<String, Object?> _fieldsOf(HorseRow row) => {
    'name': row.name,
    'registrationNumber': row.registrationNumber,
    'gender': row.gender,
    'color': row.color,
    'breed': row.breed,
    'sire': row.sire,
    'dame': row.dame,
    'dob': row.dob,
    'weight': row.weight,
    'height': row.height,
  };

  static Map<String, Object?> fieldsOf(HorseRow row) => _fieldsOf(row);

  static bool _same(Object? a, Object? b) {
    String norm(Object? value) => value == null ? '' : '$value'.trim();
    if (a is num || b is num) return _number(a) == _number(b);
    return norm(a) == norm(b);
  }

  // Marca el caballo y mi acceso como en cuarentena (o los saca de ella).
  Future<void> setHorseState(String id, String state, {String? code}) =>
      (db.update(db.horseTable)..where((row) => row.id.equals(id))).write(
        HorseTableCompanion(syncState: Value(state), quarantineCode: Value(code)),
      );

  Future<void> setAccessState(String idUser, String idHorse, String state, {String? code}) =>
      (db.update(db.userHorseTable)..where((row) => row.idUser.equals(idUser) & row.idHorse.equals(idHorse))).write(
        UserHorseTableCompanion(syncState: Value(state), quarantineCode: Value(code)),
      );

  // Entró otra cuenta (§ 5.6): lo sincronizado de las demás se borra; lo pendiente se queda con su dueño, escondido.
  Future<void> forgetOtherAccounts(String idUser) async {
    await db.customStatement(
      'DELETE FROM userhorse WHERE "idUser" <> ? AND NOT EXISTS '
      '(SELECT 1 FROM outbox o WHERE o."idUser" = userhorse."idUser" AND o."entityId" = userhorse."idHorse")',
      [idUser],
    );
    await db.customStatement(
      'DELETE FROM horse WHERE NOT EXISTS (SELECT 1 FROM userhorse u WHERE u."idHorse" = horse.id) '
      'AND NOT EXISTS (SELECT 1 FROM outbox o WHERE o."entityId" = horse.id)',
    );
    db.markTablesUpdated([db.userHorseTable, db.horseTable]);
  }
}

final horsesRepositoryProvider = Provider<HorsesRepository>((ref) => HorsesRepository(ref.watch(appDatabaseProvider)));
