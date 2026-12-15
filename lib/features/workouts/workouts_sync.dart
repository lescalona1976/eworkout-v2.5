import 'package:drift/drift.dart';

import '../../core/api/api_failure.dart';
import '../../core/db/app_database.dart';
import '../../core/sync/outbox.dart';
import '../../core/sync/sync_engine.dart';
import 'workout_models.dart';
import 'workouts_api.dart';
import 'workouts_repository.dart';

// Trabajos en el motor de la sincronía (04-TRABAJOS; el mismo contrato de Caballos, 360 § 5.3 y 5.4): cómo sube un trabajo, mis
// marcas y mi comentario, y cómo se aplica lo que baja de `/sync/changes` (`workout`, `comment` y `removed`).

Map<String, dynamic>? _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : null;

bool _isRemoval(String? code) =>
    code == WorkoutCodes.workoutDeleted || code == WorkoutCodes.workoutNotFound || code == SyncCodes.horseDeleted;

// `PUT /workouts/:id`, con `baseVersion`. Si nunca subió, va completo con sus lapsos (los acumulados en segundos); si no, solo
// lo cambiado, y los lapsos si se ejecutó un agendado. La versión siempre se toma de la respuesta: los lapsos la suben (los triggers de la 003b).
class WorkoutSyncHandler implements SyncHandler {
  WorkoutSyncHandler(this.repository, this.api);

  final WorkoutsRepository repository;
  final WorkoutsApi api;

  @override
  String get entity => WorkoutEntity.workout;

  // Después de los caballos (0) y los accesos (1): un trabajo con caballo nuevo espera a su caballo.
  @override
  int get order => 2;

  @override
  Future<PushResult> push(OutboxRow row) async {
    final workout = await repository.workoutRow(row.entityId);
    if (workout == null) return PushResult.done;
    if (row.op == OutboxOp.delete) {
      if (workout.version > 0) await api.deleteWorkout(workout.id);
      await repository.forget(workout.id);
      return PushResult.done;
    }
    if (workout.idHorse != null) {
      final horse = await repository.horseRow(workout.idHorse!);
      // El caballo todavía no existe en el servidor: espera a que suba (§ 5.3, el padre primero).
      if (horse != null && horse.version == 0) return PushResult.wait;
    }
    final dirty = decodeDirty(workout.dirtyFields);
    final fresh = workout.version == 0;
    if (!fresh && dirty.isEmpty) {
      await repository.setWorkoutState(workout.id, RowSync.synced);
      return PushResult.done;
    }
    final response = await api.saveWorkout(workout.id, bodyFor(workout, dirty));
    return repository.db.transaction(() async {
      final now = await repository.workoutRow(workout.id);
      // Si el usuario lo cambió mientras viajaba, lo nuevo se queda y sube en la vuelta siguiente: solo se toma la versión.
      final unchanged = now != null && now.localUpdatedAt == workout.localUpdatedAt;
      if (unchanged) {
        await repository.applyServer(row.idUser, response, forceWorkout: true);
        return PushResult.done;
      }
      await repository.mergeWorkout(workout.id, response);
      return PushResult.again;
    });
  }

  // El cuerpo de 4.2. Exportado para las pruebas.
  static Map<String, Object?> bodyFor(WorkoutRow workout, Set<String> dirty) {
    final fresh = workout.version == 0;
    final fields = WorkoutsRepository.fieldsOf(workout);
    final laps = decodeLaps(workout.laps);
    bool worth(Object? value) => value != null && (value is! String || value.isNotEmpty);
    return {
      'baseVersion': workout.version,
      if ((fresh && workout.idHorse != null) || (!fresh && dirty.contains('idHorse'))) 'idHorse': workout.idHorse,
      // Nuevo con lapsos, o un agendado que se ejecutó (fase 6): los lapsos viajan una sola vez.
      if (laps.isNotEmpty && (fresh || dirty.contains(WorkoutsRepository.lapsField)))
        'laps': [for (final lap in laps) (lap.totalMs / 10).round() / 100],
      for (final field in WorkoutsRepository.editableFields)
        if (fresh ? worth(fields[field]) : dirty.contains(field))
          field: WorkoutsRepository.apiValue(field, fields[field]),
    };
  }

  @override
  Future<void> resolveConflict(OutboxRow row, Object? details) => repository.mergeWorkout(row.entityId, _map(details));

  @override
  Future<void> quarantine(OutboxRow row, String code) =>
      repository.setWorkoutState(row.entityId, RowSync.quarantine, code: code);

  @override
  Future<void> discard(OutboxRow row) async {
    final workout = await repository.workoutRow(row.entityId);
    // Nunca subió, o el servidor ya no lo tiene: se va del teléfono.
    if (workout == null || workout.version == 0 || _isRemoval(row.lastCode)) {
      await repository.forget(row.entityId);
      return;
    }
    await repository.setWorkoutState(row.entityId, RowSync.synced);
    await repository.db.customStatement('UPDATE workout SET "dirtyFields" = \'[]\' WHERE id = ?', [row.entityId]);
  }
}

// Mis marcas: `PUT /workouts/:id/me` (estrella y «Nuevo»).
class WorkoutMarkSyncHandler implements SyncHandler {
  WorkoutMarkSyncHandler(this.repository, this.api);

  final WorkoutsRepository repository;
  final WorkoutsApi api;

  @override
  String get entity => WorkoutEntity.mark;

  @override
  int get order => 3;

  @override
  Future<PushResult> push(OutboxRow row) async {
    final workout = await repository.workoutRow(row.entityId);
    final mark = await repository.markRow(row.idUser, row.entityId);
    if (workout == null || mark == null) return PushResult.done;
    if (workout.version == 0) return PushResult.wait;
    final dirty = decodeDirty(mark.dirtyFields);
    final body = <String, Object?>{
      if (dirty.isEmpty || dirty.contains('isFavorite')) 'isFavorite': mark.isFavorite,
      if (dirty.isEmpty || dirty.contains('isNew')) 'isNew': mark.isNew,
    };
    final response = await api.saveMine(row.entityId, body);
    return repository.db.transaction(() async {
      final now = await repository.markRow(row.idUser, row.entityId);
      if (now != null && now.localUpdatedAt == mark.localUpdatedAt) {
        // La respuesta es la vista entera (4.3): el trabajo con sus lapsos y mis marcas.
        await repository.applyServer(row.idUser, response, forceMark: true);
        return PushResult.done;
      }
      return PushResult.again;
    });
  }

  // Las marcas no llevan versión: no hay 409.
  @override
  Future<void> resolveConflict(OutboxRow row, Object? details) async {}

  @override
  Future<void> quarantine(OutboxRow row, String code) =>
      repository.setMarkState(row.idUser, row.entityId, RowSync.quarantine);

  @override
  Future<void> discard(OutboxRow row) async {
    await repository.setMarkState(row.idUser, row.entityId, RowSync.synced);
    await repository.db.customStatement(
      'UPDATE userhorseworkout SET "dirtyFields" = \'[]\' WHERE "idUser" = ? AND "idWorkout" = ?',
      [row.idUser, row.entityId],
    );
  }
}

// Mi comentario en un trabajo ajeno: `PUT` o `DELETE /workouts/:id/comments/me`.
class WorkoutCommentSyncHandler implements SyncHandler {
  WorkoutCommentSyncHandler(this.repository, this.api);

  final WorkoutsRepository repository;
  final WorkoutsApi api;

  @override
  String get entity => WorkoutEntity.comment;

  @override
  int get order => 3;

  @override
  Future<PushResult> push(OutboxRow row) async {
    final workout = await repository.workoutRow(row.entityId);
    final comment = await repository.commentRow(row.idUser, row.entityId);
    if (workout == null || comment == null) return PushResult.done;
    if (workout.version == 0) return PushResult.wait;
    if (row.op == OutboxOp.delete) {
      await api.deleteComment(row.entityId);
      return repository.db.transaction(() async {
        final now = await repository.commentRow(row.idUser, row.entityId);
        // Lo volvió a escribir mientras viajaba la baja: sube en la vuelta siguiente.
        if (now != null && now.localUpdatedAt != comment.localUpdatedAt) return PushResult.again;
        await repository.forgetComment(row.idUser, row.entityId);
        return PushResult.done;
      });
    }
    final response = await api.saveComment(row.entityId, {
      'id': comment.id,
      'comments': comment.comments,
      'isVisibleComments': comment.isVisibleComments ? 1 : 0,
    });
    return repository.db.transaction(() async {
      final now = await repository.commentRow(row.idUser, row.entityId);
      if (now != null && now.localUpdatedAt == comment.localUpdatedAt) {
        await repository.applyComment(row.idUser, response, force: true);
        return PushResult.done;
      }
      return PushResult.again;
    });
  }

  @override
  Future<void> resolveConflict(OutboxRow row, Object? details) async {}

  @override
  Future<void> quarantine(OutboxRow row, String code) =>
      repository.setCommentState(row.idUser, row.entityId, RowSync.quarantine, code: code);

  // Se renuncia: el mío se quita y la bajada trae la copia del servidor, si la hay.
  @override
  Future<void> discard(OutboxRow row) => repository.forgetComment(row.idUser, row.entityId);
}

// Lo que baja (04-TRABAJOS, 4.1): `workout`, `comment` y `removed` con `idWorkout` (la baja de un caballo trae `idHorse` y la
// atiende Caballos).
class WorkoutsChangeApplier implements ChangeApplier {
  WorkoutsChangeApplier(this.repository);

  final WorkoutsRepository repository;

  @override
  bool handles(String kind) => kind == 'workout' || kind == 'comment' || kind == 'removed';

  @override
  Future<void> apply(Map<String, dynamic> change, String idUser) async {
    switch (change['kind']) {
      case 'workout':
        await repository.applyServer(idUser, change);
      case 'comment':
        await repository.applyComment(idUser, _map(change['comment']));
      case 'removed':
        final idWorkout = '${change['idWorkout'] ?? ''}';
        if (idWorkout.isEmpty) return;
        if (change['reason'] == 'comment') {
          final idComment = '${change['idComment'] ?? ''}';
          if (idComment.isNotEmpty) await repository.removeComment(idComment);
          return;
        }
        await _removeWorkout(idWorkout, idUser);
    }
  }

  Future<void> _removeWorkout(String idWorkout, String idUser) async {
    final db = repository.db;
    final mine =
        await (db.select(db.outboxTable)..where(
              (row) => row.idUser.equals(idUser) & row.entityId.equals(idWorkout) & row.entity.isIn(WorkoutEntity.all),
            ))
            .get();
    final waiting = mine.where((row) => !(row.entity == WorkoutEntity.workout && row.op == OutboxOp.delete)).toList();
    // Sin nada mío por subir (o solo mi propio borrado): se va del teléfono.
    if (waiting.isEmpty) {
      await repository.forget(idWorkout);
      return;
    }
    // Con cambios sin subir: cuarentena con su motivo, nunca se borra en silencio (§ 5.4).
    for (final row in waiting) {
      await db.quarantineOutbox(row.id, WorkoutCodes.workoutDeleted);
    }
    await repository.setWorkoutState(idWorkout, RowSync.quarantine, code: WorkoutCodes.workoutDeleted);
  }

  @override
  Future<void> forgetOtherAccounts(String idUser) => repository.forgetOtherAccounts(idUser);
}

// Lo recibido por enlace (04-TRABAJOS 4.7b; reglas del 8-Dic): no baja por `/sync/changes`. Cada vuelta, después de la bajada,
// sube lo que espera (el favorito y «Quitar de mi cuenta») y trae la lista entera, que reemplaza la del teléfono: así se ve al
// día y desaparece si lo borran, si quien compartió pierde el permiso o si ya veo el caballo.
class ReceivedWorkoutsSync {
  ReceivedWorkoutsSync(this.repository, this.api);

  final WorkoutsRepository repository;
  final WorkoutsApi api;

  Future<void> run(String idUser) async {
    for (final row in await repository.pendingReceived(idUser)) {
      try {
        if (row.removing) {
          await api.removeReceived(row.idWorkout);
          await repository.forgetReceived(idUser, row.idWorkout);
        } else {
          await api.saveMine(row.idWorkout, {'isFavorite': row.isFavorite});
          await repository.receivedFavoriteSent(idUser, row.idWorkout, row.isFavorite);
        }
      } on ApiFailure catch (failure) {
        // Sin red, o el servidor caído: todo espera a la vuelta siguiente.
        if (failure.kind != FailureKind.api) rethrow;
        // El servidor lo rechazó (ya no lo recibo: lo borraron o el enlace dejó de servir). Se deja de esperar; la lista de
        // abajo decide si se queda.
        if (row.removing) {
          await repository.forgetReceived(idUser, row.idWorkout);
        } else {
          await repository.receivedFavoriteSent(idUser, row.idWorkout, row.isFavorite);
        }
      }
    }
    await repository.replaceReceived(idUser, await api.received());
  }
}
