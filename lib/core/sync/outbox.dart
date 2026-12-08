import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/app_database.dart';

// La cola de salida y sus valores (360 de Caballos, § 5.1 y 5.3). Es de toda la app: Caballos la estrena y Trabajos, el
// calendario y los avisos la reusan con su propia `entity`.

abstract final class RowSync {
  static const synced = 'synced';
  static const pending = 'pending';
  static const quarantine = 'quarantine';
}

abstract final class OutboxOp {
  static const upsert = 'upsert';
  static const delete = 'delete';
}

abstract final class OutboxState {
  static const pending = 'pending';
  static const quarantine = 'quarantine';
}

// Los códigos de cuarentena que pone el teléfono (los del servidor llegan tal cual: `FORBIDDEN`, `ACCESS_BLOCKED`…).
abstract final class SyncCodes {
  static const versionConflict = 'VERSION_CONFLICT';
  static const horseNotFound = 'HORSE_NOT_FOUND';
  static const lastOwner = 'LAST_OWNER';
  // La baja llegó de `/sync/changes` con cambios sin subir: «me quitaron el caballo» o «lo borraron».
  static const accessRemoved = 'ACCESS_REMOVED';
  static const horseDeleted = 'HORSE_DELETED';
  // Sin red, sin respuesta o 5xx: espera, nunca cuarentena.
  static const network = 'NETWORK';
}

// La espera creciente (§ 5.3): 30 s, 2 min, 10 min, 30 min, 1 h, 3 h y después 6 h, sin tope de intentos.
const _backoff = [
  Duration(seconds: 30),
  Duration(minutes: 2),
  Duration(minutes: 10),
  Duration(minutes: 30),
  Duration(hours: 1),
  Duration(hours: 3),
  Duration(hours: 6),
];

Duration backoffFor(int attempts) => _backoff[(attempts - 1).clamp(0, _backoff.length - 1)];

// La lista JSON de los campos cambiados.
Set<String> decodeDirty(String raw) {
  try {
    return {for (final field in jsonDecode(raw) as List) '$field'};
  } catch (_) {
    return {};
  }
}

String encodeDirty(Iterable<String> fields) => jsonEncode(fields.toSet().toList()..sort());

extension OutboxWrites on AppDatabase {
  // Anota un cambio en la cola, en la misma transacción que el dato (quien llama abre la transacción). Un segundo cambio sobre la
  // misma entidad se fusiona en su fila: vuelve a `pending`, sin intentos y sin espera. Un `delete` manda sobre un `upsert`.
  Future<void> enqueue({
    required String entity,
    required String entityId,
    required String op,
    required String idUser,
    DateTime? now,
  }) async {
    final existing =
        await (select(outboxTable)
              ..where((row) => row.entity.equals(entity) & row.entityId.equals(entityId) & row.idUser.equals(idUser)))
            .getSingleOrNull();
    if (existing == null) {
      await into(outboxTable).insert(
        OutboxTableCompanion.insert(
          entity: entity,
          entityId: entityId,
          op: op,
          idUser: idUser,
          createdAt: now ?? DateTime.now(),
        ),
      );
      return;
    }
    final nextOp = existing.op == OutboxOp.delete || op == OutboxOp.delete ? OutboxOp.delete : OutboxOp.upsert;
    await (update(outboxTable)..where((row) => row.id.equals(existing.id))).write(
      OutboxTableCompanion(
        op: Value(nextOp),
        state: const Value(OutboxState.pending),
        attempts: const Value(0),
        nextAttemptAt: const Value(null),
        lastCode: const Value(null),
      ),
    );
  }

  Future<OutboxRow?> outboxFor(String entity, String entityId, String idUser) =>
      (select(outboxTable)
            ..where((row) => row.entity.equals(entity) & row.entityId.equals(entityId) & row.idUser.equals(idUser)))
          .getSingleOrNull();

  Future<void> removeOutbox(int id) => (delete(outboxTable)..where((row) => row.id.equals(id))).go();

  Future<void> quarantineOutbox(int id, String code) => (update(outboxTable)..where((row) => row.id.equals(id))).write(
    OutboxTableCompanion(state: const Value(OutboxState.quarantine), lastCode: Value(code)),
  );

  // Lo pendiente o en cuarentena de una cuenta: el chip «N por subir».
  Stream<int> watchOutboxCount(String idUser) {
    final count = outboxTable.id.count();
    return (selectOnly(outboxTable)
          ..addColumns([count])
          ..where(outboxTable.idUser.equals(idUser)))
        .map((row) => row.read(count) ?? 0)
        .watchSingle();
  }

  Future<int> outboxCount(String idUser) async {
    final count = outboxTable.id.count();
    final row =
        await (selectOnly(outboxTable)
              ..addColumns([count])
              ..where(outboxTable.idUser.equals(idUser)))
            .getSingle();
    return row.read(count) ?? 0;
  }
}
