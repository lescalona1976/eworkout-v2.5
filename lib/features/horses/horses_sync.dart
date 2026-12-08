import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/sync/outbox.dart';
import '../../core/sync/sync_engine.dart';
import 'horses_api.dart';
import 'horses_repository.dart';

// Caballos en el motor de la sincronía (360, § 5.3 y 5.4): cómo sube un caballo, cómo sube mi acceso y cómo se aplica lo que
// baja de `/sync/changes`.

Map<String, dynamic>? _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : null;

// `PUT /horses/:id`, con `baseVersion`. Si nunca subió, va completo y con el id de mi acceso de Owner; si no, solo lo cambiado.
class HorseSyncHandler implements SyncHandler {
  HorseSyncHandler(this.repository, this.api);

  final HorsesRepository repository;
  final HorsesApi api;

  @override
  String get entity => OutboxEntity.horse;

  @override
  int get order => 0;

  @override
  Future<PushResult> push(OutboxRow row) async {
    final horse = await repository.horseRow(row.entityId);
    if (horse == null) return PushResult.done;
    final dirty = decodeDirty(horse.dirtyFields);
    final fields = HorsesRepository.fieldsOf(horse);
    final fresh = horse.version == 0;
    if (!fresh && dirty.isEmpty) {
      await repository.setHorseState(horse.id, RowSync.synced);
      return PushResult.done;
    }
    final access = await repository.accessRow(row.idUser, horse.id);
    final body = <String, Object?>{
      'baseVersion': horse.version,
      if (fresh && access != null) 'idAccess': access.id,
      for (final field in HorsesRepository.editableFields)
        if (fresh ? fields[field] != null : dirty.contains(field)) field: fields[field],
    };
    final response = await api.saveHorse(horse.id, body);
    return repository.db.transaction(() async {
      final now = await repository.horseRow(horse.id);
      // Si el usuario lo cambió mientras viajaba, lo nuevo se queda y sube en la vuelta siguiente: solo se toma la versión.
      final unchanged = now != null && now.localUpdatedAt == horse.localUpdatedAt;
      if (unchanged) {
        await repository.applyServer(row.idUser, _map(response['horse']), _map(response['access']), forceHorse: true);
        return PushResult.done;
      }
      final server = _map(response['horse']);
      if (server != null) await repository.mergeHorse(horse.id, server);
      return PushResult.again;
    });
  }

  @override
  Future<void> resolveConflict(OutboxRow row, Object? details) async {
    final server = _map(_map(details)?['horse']);
    if (server != null) await repository.mergeHorse(row.entityId, server);
  }

  @override
  Future<void> quarantine(OutboxRow row, String code) =>
      repository.setHorseState(row.entityId, RowSync.quarantine, code: code);

  @override
  Future<void> discard(OutboxRow row) async {
    final horse = await repository.horseRow(row.entityId);
    // Nunca subió, o el servidor ya no lo tiene: se va del teléfono.
    if (horse == null || horse.version == 0 || _isRemoval(row.lastCode)) {
      await repository.forget(row.idUser, row.entityId);
      return;
    }
    await repository.setHorseState(row.entityId, RowSync.synced);
    await repository.db.customStatement('UPDATE horse SET "dirtyFields" = \'[]\' WHERE id = ?', [row.entityId]);
  }
}

bool _isRemoval(String? code) =>
    code == SyncCodes.accessRemoved || code == SyncCodes.horseDeleted || code == SyncCodes.horseNotFound;

// Mi acceso: `PUT /horses/:id/me` (estrella y «Nuevo») o `DELETE /horses/:id/me` (quitar de mi lista).
class AccessSyncHandler implements SyncHandler {
  AccessSyncHandler(this.repository, this.api);

  final HorsesRepository repository;
  final HorsesApi api;

  @override
  String get entity => OutboxEntity.access;

  @override
  int get order => 1;

  @override
  Future<PushResult> push(OutboxRow row) async {
    final horse = await repository.horseRow(row.entityId);
    final access = await repository.accessRow(row.idUser, row.entityId);
    if (horse == null || access == null) return PushResult.done;
    // El caballo todavía no existe en el servidor: espera a que suba (§ 5.3, el padre primero).
    if (horse.version == 0) return PushResult.wait;
    if (row.op == OutboxOp.delete) {
      await api.removeMine(row.entityId);
      await repository.forget(row.idUser, row.entityId);
      return PushResult.done;
    }
    final dirty = decodeDirty(access.dirtyFields);
    final body = <String, Object?>{
      if (dirty.isEmpty || dirty.contains('isFavorite')) 'isFavorite': access.isFavorite,
      if (dirty.isEmpty || dirty.contains('isNew')) 'isNew': access.isNew,
    };
    final response = await api.saveMine(row.entityId, body);
    return repository.db.transaction(() async {
      final now = await repository.accessRow(row.idUser, row.entityId);
      final unchanged = now != null && now.localUpdatedAt == access.localUpdatedAt;
      if (unchanged) {
        await repository.applyServer(row.idUser, _map(response['horse']), _map(response['access']), forceAccess: true);
        return PushResult.done;
      }
      final server = _map(response['access']);
      if (server != null) await repository.mergeAccess(row.idUser, row.entityId, server);
      return PushResult.again;
    });
  }

  @override
  Future<void> resolveConflict(OutboxRow row, Object? details) async {
    final server = _map(_map(details)?['access']);
    if (server != null) await repository.mergeAccess(row.idUser, row.entityId, server);
  }

  @override
  Future<void> quarantine(OutboxRow row, String code) =>
      repository.setAccessState(row.idUser, row.entityId, RowSync.quarantine, code: code);

  @override
  Future<void> discard(OutboxRow row) async {
    if (_isRemoval(row.lastCode)) {
      await repository.forget(row.idUser, row.entityId);
      return;
    }
    await repository.setAccessState(row.idUser, row.entityId, RowSync.synced);
    await repository.db.customStatement(
      'UPDATE userhorse SET "dirtyFields" = \'[]\' WHERE "idUser" = ? AND "idHorse" = ?',
      [row.idUser, row.entityId],
    );
  }
}

// Lo que baja (03-CABALLOS, 4.1): `horse` (el caballo con mi acceso) y `removed` (la baja).
class HorsesChangeApplier implements ChangeApplier {
  HorsesChangeApplier(this.repository);

  final HorsesRepository repository;

  @override
  bool handles(String kind) => kind == 'horse' || kind == 'removed';

  @override
  Future<void> apply(Map<String, dynamic> change, String idUser) async {
    if (change['kind'] == 'horse') {
      await repository.applyServer(idUser, _map(change['horse']), _map(change['access']));
      return;
    }
    final idHorse = '${change['idHorse'] ?? ''}';
    if (idHorse.isEmpty) return;
    final db = repository.db;
    final mine = await (db.select(
      db.outboxTable,
    )..where((row) => row.idUser.equals(idUser) & row.entityId.equals(idHorse))).get();
    final waiting = mine.where((row) => row.op != OutboxOp.delete).toList();
    // Sin nada mío por subir (o solo mi propia baja): se va del teléfono.
    if (waiting.isEmpty) {
      await repository.forget(idUser, idHorse);
      return;
    }
    // Con cambios sin subir: cuarentena con su motivo, nunca se borra en silencio (§ 5.4).
    final code = change['reason'] == 'horse' ? SyncCodes.horseDeleted : SyncCodes.accessRemoved;
    for (final row in waiting) {
      await db.quarantineOutbox(row.id, code);
    }
    await repository.setHorseState(idHorse, RowSync.quarantine, code: code);
    await repository.setAccessState(idUser, idHorse, RowSync.quarantine, code: code);
  }

  @override
  Future<void> forgetOtherAccounts(String idUser) => repository.forgetOtherAccounts(idUser);
}
