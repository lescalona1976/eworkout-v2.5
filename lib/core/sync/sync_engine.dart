import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/api_failure.dart';
import '../db/app_database.dart';
import 'outbox.dart';

// El motor de la sincronía (360 de Caballos, § 5.3 y 5.4; doc 06): primero sube la cola, después baja `/sync/changes`. No sabe
// de caballos: cada entidad trae su `SyncHandler` (subir) y su `ChangeApplier` (bajar). Trabajos se enchufa igual.

enum PushResult {
  // Subió y el dato no cambió mientras tanto: la fila de la cola se borra.
  done,
  // Subió, pero el usuario cambió algo mientras: la fila se queda y sube en la vuelta siguiente.
  again,
  // Espera a otra (el padre sin subir): no cuenta como intento.
  wait,
}

abstract interface class SyncHandler {
  // La `entity` de la cola.
  String get entity;
  // El orden de envío (§ 5.3): primero los caballos (0), después los accesos (1).
  int get order;
  // Sube una fila leyendo el dato actual. Un fallo sale como ApiFailure.
  Future<PushResult> push(OutboxRow row);
  // 409 `VERSION_CONFLICT`: fusiona por campos con la copia del servidor; después se reintenta.
  Future<void> resolveConflict(OutboxRow row, Object? details);
  // 403, 404, 409 o 422: marca el dato; nada se borra.
  Future<void> quarantine(OutboxRow row, String code);
  // «Por subir» › Descartar: se renuncia al cambio local y la próxima bajada trae la copia del servidor.
  Future<void> discard(OutboxRow row);
}

abstract interface class ChangeApplier {
  bool handles(String kind);
  // Dentro de la transacción de la página. Nunca pisa una fila con cambios sin subir.
  Future<void> apply(Map<String, dynamic> change, String idUser);
  // Entró otra cuenta: se borra lo sincronizado de las demás; lo pendiente se guarda escondido, nunca se borra.
  Future<void> forgetOtherAccounts(String idUser);
}

class PushReport {
  const PushReport({this.sent = 0, this.again = false, this.stopped = false});

  final int sent;
  // Quedó algo por subir que puede salir ya.
  final bool again;
  // Sin red, 401 o 426: no se sigue.
  final bool stopped;
}

class SyncEngine {
  SyncEngine({
    required this.db,
    required this.api,
    required List<SyncHandler> handlers,
    required this.appliers,
    DateTime Function()? clock,
  }) : _handlers = {for (final handler in handlers) handler.entity: handler},
       _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final ApiClient api;
  final Map<String, SyncHandler> _handlers;
  final List<ChangeApplier> appliers;
  final DateTime Function() _clock;

  static const pageSize = 200;
  // Tres fusiones seguidas por fila y vuelta: si el otro teléfono sigue cambiando, se reintenta en la siguiente.
  static const maxConflicts = 3;

  static const _stopCodes = {
    ApiFailure.unauthorized,
    ApiFailure.tokenExpired,
    ApiFailure.sessionKicked,
    ApiFailure.invalidRefreshToken,
    ApiFailure.updateRequired,
    ApiFailure.accountDisabled,
  };

  static bool isNetwork(ApiFailure failure) =>
      failure.kind == FailureKind.noConnection ||
      failure.kind == FailureKind.timeout ||
      failure.kind == FailureKind.server ||
      (failure.status ?? 0) >= 500;

  // Lo que puede salir ya: de la cuenta, pendiente y sin espera; los caballos antes que los accesos.
  Future<List<OutboxRow>> _ready(String idUser) async {
    final now = _clock();
    final rows =
        await (db.select(db.outboxTable)
              ..where(
                (row) =>
                    row.idUser.equals(idUser) &
                    row.state.equals(OutboxState.pending) &
                    (row.nextAttemptAt.isNull() | row.nextAttemptAt.isSmallerOrEqualValue(now)),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.createdAt), (row) => OrderingTerm.asc(row.id)]))
            .get();
    int order(OutboxRow row) => _handlers[row.entity]?.order ?? 99;
    return rows..sort((a, b) => order(a).compareTo(order(b)));
  }

  // Cuándo toca el próximo intento con espera, para el reloj del controlador.
  Future<DateTime?> nextAttempt(String idUser) async {
    final row =
        await (db.select(db.outboxTable)
              ..where(
                (row) =>
                    row.idUser.equals(idUser) & row.state.equals(OutboxState.pending) & row.nextAttemptAt.isNotNull(),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.nextAttemptAt)])
              ..limit(1))
            .getSingleOrNull();
    return row?.nextAttemptAt;
  }

  Future<PushReport> push(String idUser) async {
    var sent = 0;
    var again = false;
    for (final row in await _ready(idUser)) {
      final handler = _handlers[row.entity];
      if (handler == null) continue;
      var conflicts = 0;
      while (true) {
        try {
          final current = await (db.select(db.outboxTable)..where((r) => r.id.equals(row.id))).getSingleOrNull();
          // Ya no está (se descartó, o la bajó otra vuelta) o pasó a cuarentena.
          if (current == null || current.state != OutboxState.pending) break;
          final result = await handler.push(current);
          switch (result) {
            case PushResult.done:
              await db.removeOutbox(row.id);
              sent++;
            case PushResult.again:
              again = true;
              sent++;
            case PushResult.wait:
              break;
          }
        } on ApiFailure catch (failure) {
          if (failure.hasCode(SyncCodes.versionConflict) && conflicts < maxConflicts) {
            conflicts++;
            await handler.resolveConflict(row, failure.details);
            continue;
          }
          if (failure.hasCode(SyncCodes.versionConflict)) {
            await _backoff(row, SyncCodes.versionConflict);
            break;
          }
          if (isNetwork(failure)) {
            await _backoff(row, SyncCodes.network);
            return PushReport(sent: sent, stopped: true);
          }
          if (failure.status == 401 || failure.status == 426 || _stopCodes.contains(failure.code)) {
            return PushReport(sent: sent, stopped: true);
          }
          // 400, 403, 404, 409 o 422: cuarentena con su motivo, visible en «Por subir».
          final code = failure.code ?? 'HTTP_${failure.status ?? 0}';
          await db.transaction(() async {
            await handler.quarantine(row, code);
            await db.quarantineOutbox(row.id, code);
          });
        } catch (error) {
          // Un fallo del teléfono (un dato que no se entiende): espera, nunca se pierde nada.
          debugPrint('SyncEngine.push ${row.entity}/${row.entityId} => $error');
          await _backoff(row, 'UNKNOWN');
        }
        break;
      }
    }
    return PushReport(sent: sent, again: again);
  }

  Future<void> _backoff(OutboxRow row, String code) async {
    final current = await (db.select(db.outboxTable)..where((r) => r.id.equals(row.id))).getSingleOrNull();
    if (current == null) return;
    final attempts = current.attempts + 1;
    await (db.update(db.outboxTable)..where((r) => r.id.equals(row.id))).write(
      OutboxTableCompanion(
        attempts: Value(attempts),
        nextAttemptAt: Value(_clock().add(backoffFor(attempts))),
        lastCode: Value(code),
      ),
    );
  }

  // Baja todo lo que cambió desde el cursor, página por página. Cada página y su cursor van en una transacción: si se corta a la
  // mitad, la siguiente vuelta sigue desde la última página guardada.
  Future<int> pull(String idUser) async {
    var applied = 0;
    while (true) {
      final state = await _syncState(idUser);
      final response = await api.get(
        '/sync/changes',
        query: {if (state.cursor.isNotEmpty) 'cursor': state.cursor, 'limit': pageSize},
      );
      final changes = (response['changes'] as List? ?? const []).whereType<Map>().map(Map<String, dynamic>.from);
      final hasMore = response['hasMore'] == true;
      final nextCursor = '${response['nextCursor'] ?? state.cursor}';
      await db.transaction(() async {
        for (final change in changes) {
          final kind = '${change['kind']}';
          for (final applier in appliers) {
            if (applier.handles(kind)) await applier.apply(change, idUser);
          }
          applied++;
        }
        await (db.update(db.syncStateTable)..where((row) => row.idUser.equals(idUser))).write(
          SyncStateTableCompanion(
            cursor: Value(nextCursor),
            initialSyncCompleted: Value(state.initialSyncCompleted || !hasMore),
            lastPullAt: Value(response['serverTime'] as String?),
          ),
        );
      });
      if (!hasMore) return applied;
    }
  }

  Future<SyncStateRow> _syncState(String idUser) async {
    final existing = await (db.select(db.syncStateTable)..where((row) => row.idUser.equals(idUser))).getSingleOrNull();
    if (existing != null) return existing;
    await db.into(db.syncStateTable).insert(SyncStateTableCompanion.insert(idUser: idUser));
    return (db.select(db.syncStateTable)..where((row) => row.idUser.equals(idUser))).getSingle();
  }

  // La cuenta del teléfono (§ 5.6): si entró otra, lo sincronizado de las demás se borra y su cursor se olvida. Lo pendiente
  // queda guardado con su dueño, escondido, y sube si esa cuenta vuelve a entrar.
  Future<void> prepareAccount(String idUser) => db.transaction(() async {
    for (final applier in appliers) {
      await applier.forgetOtherAccounts(idUser);
    }
    await (db.delete(db.syncStateTable)..where((row) => row.idUser.equals(idUser).not())).go();
  });

  // Descargar todo de nuevo: tras descartar un cambio, para traer la copia del servidor.
  Future<void> resetCursor(String idUser) => (db.update(
    db.syncStateTable,
  )..where((row) => row.idUser.equals(idUser))).write(const SyncStateTableCompanion(cursor: Value('')));

  // «Por subir» › Reintentar: todo lo de la cuenta vuelve a salir ya, también la cuarentena.
  Future<void> retryAll(String idUser) => (db.update(db.outboxTable)..where((row) => row.idUser.equals(idUser))).write(
    const OutboxTableCompanion(state: Value(OutboxState.pending), attempts: Value(0), nextAttemptAt: Value(null)),
  );

  // Volvió la red: lo que esperaba por ella sale ya (la cuarentena no).
  Future<void> retryNetwork(String idUser) =>
      (db.update(db.outboxTable)..where(
            (row) =>
                row.idUser.equals(idUser) &
                row.state.equals(OutboxState.pending) &
                row.lastCode.equals(SyncCodes.network),
          ))
          .write(const OutboxTableCompanion(nextAttemptAt: Value(null)));

  Future<void> discard(OutboxRow row) => db.transaction(() async {
    await _handlers[row.entity]?.discard(row);
    await db.removeOutbox(row.id);
    await resetCursor(row.idUser);
  });
}
