import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/db/app_database.dart';
import '../../core/sync/outbox.dart';
import '../horses/horse_models.dart';
import 'workout_models.dart';

// Los trabajos en el teléfono (04-TRABAJOS; el mismo modelo de Caballos, 360 § 5): se leen siempre de drift, al instante y sin
// red; cada cambio se guarda con su anotación en la cola en una sola transacción, y la sincronía lo sube sola. Lo que llega del
// servidor entra por `applyServer` y `applyComment`, que nunca pisan una fila con cambios sin subir.

abstract final class WorkoutEntity {
  static const workout = 'workout';
  // Mis marcas y mi comentario van por el id del trabajo (los endpoints son `/workouts/:id/me` y `/comments/me`).
  static const mark = 'workoutMark';
  static const comment = 'workoutComment';

  static const all = [workout, mark, comment];
}

// Los motivos de cuarentena propios de Trabajos (los del servidor llegan tal cual).
abstract final class WorkoutCodes {
  // La baja llegó de `/sync/changes` con cambios sin subir.
  static const workoutDeleted = 'WORKOUT_DELETED';
  static const workoutNotFound = 'WORKOUT_NOT_FOUND';
}

class WorkoutsRepository {
  WorkoutsRepository(this.db, {DateTime Function()? clock, String Function()? newId, int Function()? utcOffset})
    : _clock = clock ?? DateTime.now,
      _newId = newId ?? const Uuid().v4,
      _utcOffset = utcOffset ?? (() => DateTime.now().timeZoneOffset.inMinutes);

  final AppDatabase db;
  final DateTime Function() _clock;
  final String Function() _newId;
  // El desfase del teléfono con UTC, en minutos, al cronometrar (zona horaria, Luis 8-Dic). Las pruebas lo fijan.
  final int Function() _utcOffset;

  // Los campos que el teléfono escribe (04-TRABAJOS, 4.2; `WORKOUT_FIELDS` del API). `idHorse` va aparte: solo se asigna.
  static const editableFields = [
    'date',
    // El desfase del lugar (04 § 7.5): viaja con la fecha; lo pone el cronómetro al crear o al ejecutar un agendado.
    'utcOffset',
    'trainer',
    'jockey',
    'racecourse',
    'surface',
    'distance',
    'workoutType',
    'trackCondition',
    'weatherData',
    'customColor',
    'isCalendar',
    'comments',
    'isVisibleComments',
    'sessionId',
    'actualDistanceFurlongs',
  ];

  // ---------------------------------------------------------------------------------------------------------------- Lectura

  JoinedSelectStatement<HasResultSet, dynamic> _joined(String idUser) {
    final outbox = db.outboxTable;
    return db.select(db.workoutTable).join([
      leftOuterJoin(db.horseTable, db.horseTable.id.equalsExp(db.workoutTable.idHorse)),
      leftOuterJoin(
        db.userHorseTable,
        db.userHorseTable.idHorse.equalsExp(db.workoutTable.idHorse) & db.userHorseTable.idUser.equals(idUser),
      ),
      leftOuterJoin(
        db.workoutMarkTable,
        db.workoutMarkTable.idWorkout.equalsExp(db.workoutTable.id) & db.workoutMarkTable.idUser.equals(idUser),
      ),
      // El borrado que espera la red: el trabajo ya no se ve.
      leftOuterJoin(
        outbox,
        outbox.entity.equals(WorkoutEntity.workout) &
            outbox.entityId.equalsExp(db.workoutTable.id) &
            outbox.idUser.equals(idUser) &
            outbox.op.equals(OutboxOp.delete),
      ),
    ]);
  }

  WorkoutItem? _item(TypedResult row, String idUser) {
    final workout = row.readTable(db.workoutTable);
    final access = row.readTableOrNull(db.userHorseTable);
    final removal = row.readTableOrNull(db.outboxTable);
    // Mientras espera, se esconde; si el servidor lo rechazó (cuarentena), vuelve.
    if (removal != null && removal.state == OutboxState.pending) return null;
    // Lo borraron para todos con cambios míos sin subir: solo se ve en «Por subir», como el caballo quitado.
    if (workout.quarantineCode == WorkoutCodes.workoutDeleted) return null;
    if (!isVisible(workout, access, idUser)) return null;
    return WorkoutItem(
      workout: workout,
      horse: row.readTableOrNull(db.horseTable),
      access: access,
      mark: row.readTableOrNull(db.workoutMarkTable),
      idUser: idUser,
      removing: removal != null,
    );
  }

  // Quién ve (04 § 3), la misma regla de `/sync/changes`: el teléfono la repite al leer, porque un acceso que cambia (el
  // Guest que entra, el bloqueado) no reenvía los trabajos que ya están aquí.
  static bool isVisible(WorkoutRow workout, UserHorseRow? access, String idUser) {
    if (workout.idHorse == null) return workout.createdBy == idUser;
    if (access == null) return false;
    // Con el desfase del lugar, en hora exacta contra las fechas del acceso, que llegan en UTC (como el API, 04 § 7.5).
    final instant = workout.utcOffset == null ? null : workoutInstant(workout.date, workout.utcOffset);
    if (instant != null) {
      final since = DateTime.tryParse(access.firstAccessAt ?? access.registerDate ?? '');
      final until = DateTime.tryParse(access.accessChangedAt ?? access.registerDate ?? '');
      switch (AccessLevel.parse(access.accessType)) {
        case AccessLevel.owner || AccessLevel.trainer:
          return true;
        case AccessLevel.blocked when until != null:
          return instant.isBefore(until);
        case AccessLevel.guest when since != null:
          return !instant.isBefore(since);
        default:
          break;
      }
    }
    final date = dbDateTime(workout.date);
    return switch (AccessLevel.parse(access.accessType)) {
      AccessLevel.owner || AccessLevel.trainer => true,
      AccessLevel.blocked => date.compareTo(dbDateTime(access.accessChangedAt ?? access.registerDate)) < 0,
      AccessLevel.guest => date.compareTo(dbDateTime(access.firstAccessAt ?? access.registerDate)) >= 0,
    };
  }

  // La fecha como la compara la base: «2026-12-08 06:42:10», sin zona ni fracción.
  static String dbDateTime(String? value) {
    if (value == null) return '';
    final text = value.replaceFirst('T', ' ');
    return text.length > 19 ? text.substring(0, 19) : text;
  }

  // El carrusel (maqueta 2.1): solo los que tienen lapsos, el más nuevo primero (Luis, 8-Dic). Un trabajo sin lapsos es un
  // agendado que no se ejecutó: en la base de prueba hay 27 sin marca de agendado y 162 con ella. El único agendado con lapsos
  // sí sale.
  static bool executed(WorkoutRow workout) => workout.laps != '[]';

  // En hora exacta cuando el trabajo trae su desfase; sin él, su fecha como hora de este teléfono (04 § 7.5).
  static int newestFirst(WorkoutItem a, WorkoutItem b) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final byDate = (b.instant ?? epoch).compareTo(a.instant ?? epoch);
    if (byDate != 0) return byDate;
    return (b.workout.registerDate ?? '').compareTo(a.workout.registerDate ?? '');
  }

  // Los míos y los que me compartieron por enlace (4.7b), juntos y en el mismo orden. Si un trabajo me llega por las dos vías
  // (me dieron acceso al caballo), manda la normal y la píldora se va (reglas del 8-Dic).
  Stream<List<WorkoutItem>> watchWorkouts(String idUser) =>
      db.customSelect('SELECT 1', readsFrom: _watched).watch().asyncMap((_) => _workouts(idUser));

  Set<TableInfo<Table, Object?>> get _watched => {
    db.workoutTable,
    db.horseTable,
    db.userHorseTable,
    db.workoutMarkTable,
    db.outboxTable,
    db.workoutReceivedTable,
  };

  Future<List<WorkoutItem>> _workouts(String idUser) async {
    final own = (await _joined(
      idUser,
    ).get()).map((row) => _item(row, idUser)).whereType<WorkoutItem>().where((item) => executed(item.workout)).toList();
    final ids = {for (final item in own) item.id};
    final received = (await receivedItems(idUser)).where((item) => !ids.contains(item.id) && executed(item.workout));
    return [...own, ...received]..sort(newestFirst);
  }

  // Los agendados de un caballo de hoy en adelante, el más próximo primero (ficha, entrega 3, Luis 9-Dic): con la marca de
  // agendado y sin lapsos. Los viejos que nunca se ejecutaron (162 en la base de prueba) no se muestran.
  Stream<List<WorkoutItem>> watchScheduled(String idUser, String idHorse, DateTime today) {
    final query = _joined(idUser)
      ..where(
        db.workoutTable.idHorse.equals(idHorse) &
            db.workoutTable.isCalendar.equals(true) &
            db.workoutTable.laps.equals('[]'),
      );
    final from = DateTime(today.year, today.month, today.day);
    return query.watch().map(
      (rows) =>
          rows
              .map((row) => _item(row, idUser))
              .whereType<WorkoutItem>()
              .where((item) => !(item.date?.isBefore(from) ?? true))
              .toList()
            ..sort((a, b) => dbDateTime(a.workout.date).compareTo(dbDateTime(b.workout.date))),
    );
  }

  // Un agendado que no se ha ejecutado: con su marca y sin lapsos.
  static bool scheduled(WorkoutRow workout) => workout.isCalendar && workout.laps == '[]';

  // El Calendario (fase 6, maqueta entrega 2): los hechos y los agendados que veo, por hora. Los que no son ni lo uno ni lo otro
  // (sin marca y sin lapsos, 27 en la base) no salen.
  Stream<List<WorkoutItem>> watchCalendar(String idUser) => _joined(idUser).watch().map(
    (rows) =>
        rows
            .map((row) => _item(row, idUser))
            .whereType<WorkoutItem>()
            .where((item) => executed(item.workout) || scheduled(item.workout))
            .toList()
          ..sort((a, b) => dbDateTime(a.workout.date).compareTo(dbDateTime(b.workout.date))),
  );

  Stream<WorkoutItem?> watchWorkout(String idUser, String id) =>
      db.customSelect('SELECT 1', readsFrom: _watched).watch().asyncMap((_) async {
        final query = _joined(idUser)..where(db.workoutTable.id.equals(id));
        final rows = await query.get();
        final own = rows.isEmpty ? null : _item(rows.first, idUser);
        return own ?? (await receivedItems(idUser, id: id)).firstOrNull;
      });

  // -------------------------------------------------------------------------------------------------- Lo recibido (4.7b)

  // Lo que me compartieron por enlace, como trabajos de solo lectura. Lo que quité sin red ya no se ve.
  Future<List<WorkoutItem>> receivedItems(String idUser, {String? id}) async {
    final query = db.select(db.workoutReceivedTable)
      ..where((row) => row.idUser.equals(idUser) & row.removing.equals(false));
    if (id != null) query.where((row) => row.idWorkout.equals(id));
    final items = <WorkoutItem>[];
    for (final row in await query.get()) {
      final view = _decode(row.view);
      final json = _map(view?['workout']);
      if (json == null || json['id'] == null) continue;
      final workout = receivedRow(json, view?['laps']);
      final idHorse = workout.idHorse;
      final horse = idHorse == null ? null : await horseRow(idHorse);
      final access = idHorse == null
          ? null
          : await (db.select(
              db.userHorseTable,
            )..where((access) => access.idUser.equals(idUser) & access.idHorse.equals(idHorse))).getSingleOrNull();
      final options = _decode(row.options) ?? const <String, dynamic>{};
      items.add(
        WorkoutItem(
          workout: workout,
          horse: horse,
          access: access,
          mark: null,
          idUser: idUser,
          received: WorkoutReceived(
            sharedBy: row.sharedBy,
            horseName: row.horseName,
            isFavorite: row.isFavorite,
            photos: _flag(options['photos']),
            videos: _flag(options['videos']),
            audios: _flag(options['audios']),
            details: _flag(options['details']),
          ),
        ),
      );
    }
    return items;
  }

  // La fila en memoria, de la vista del API: nunca entra en `workout`, así no pisa la copia completa de otra cuenta.
  static WorkoutRow receivedRow(Map<String, dynamic> json, Object? laps) => WorkoutRow(
    version: (json['version'] as num?)?.toInt() ?? 1,
    serverUpdatedAt: _text(json['updatedAt']),
    dirtyFields: '[]',
    syncState: RowSync.synced,
    id: '${json['id']}',
    idHorse: _text(json['idHorse']),
    date: '${json['date'] ?? ''}',
    trainer: '${json['trainer'] ?? ''}',
    jockey: '${json['jockey'] ?? ''}',
    racecourse: '${json['racecourse'] ?? ''}',
    surface: '${json['surface'] ?? ''}',
    distance: '${json['distance'] ?? ''}',
    workoutType: '${json['workoutType'] ?? ''}',
    workoutTime: '${json['workoutTime'] ?? ''}',
    trackCondition: '${json['trackCondition'] ?? ''}',
    weatherData: _json(json['weatherData']),
    media: _json(json['media']),
    customColor: '${json['customColor'] ?? ''}',
    isCalendar: _flag(json['isCalendar']),
    comments: '',
    isVisibleComments: false,
    sessionId: _text(json['sessionId']),
    actualDistanceFurlongs: (json['actualDistanceFurlongs'] as num?)?.toInt(),
    utcOffset: (json['utcOffset'] as num?)?.toInt(),
    laps: laps is List ? jsonEncode(laps) : '[]',
    registerDate: _text(json['registerDate']),
    createdBy: _text(json['createdBy']),
    createdByName: '${json['createdByName'] ?? ''}',
    updatedBy: _text(json['updatedBy']),
  );

  static Map<String, dynamic>? _decode(String raw) {
    try {
      return _map(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  // Un elemento de `GET /workouts/received` o de «Agregar»: `{workout, laps, me, horse, sharedBy, options}`.
  WorkoutReceivedTableCompanion _receivedCompanion(
    String idUser,
    Map<String, dynamic> item, {
    WorkoutReceivedRow? local,
  }) {
    final workout = _map(item['workout']) ?? const <String, dynamic>{};
    final sharedBy = _map(item['sharedBy']) ?? const <String, dynamic>{};
    final name = [
      sharedBy['firstName'],
      sharedBy['lastName'],
    ].map((part) => '${part ?? ''}'.trim()).where((part) => part.isNotEmpty).join(' ');
    final keepMine = local?.favoritePending ?? false;
    return WorkoutReceivedTableCompanion.insert(
      idUser: idUser,
      idWorkout: '${workout['id']}',
      view: jsonEncode({'workout': workout, 'laps': item['laps'] ?? const []}),
      horseName: Value('${_map(item['horse'])?['name'] ?? ''}'),
      sharedBy: Value(name),
      options: Value(jsonEncode(item['options'] ?? const <String, dynamic>{})),
      // Un favorito que cambié aquí y no ha subido se queda.
      isFavorite: Value(keepMine ? local!.isFavorite : _flag(_map(item['me'])?['isFavorite'])),
      favoritePending: Value(keepMine),
      removing: Value(local?.removing ?? false),
      receivedAt: local?.receivedAt ?? _now,
    );
  }

  // «Agregar»: el trabajo que respondió el servidor entra ya, sin esperar la vuelta.
  Future<void> addReceived(String idUser, Map<String, dynamic> item) async {
    final id = '${_map(item['workout'])?['id'] ?? ''}';
    if (id.isEmpty) return;
    final local = await receivedRowOf(idUser, id);
    await db.into(db.workoutReceivedTable).insertOnConflictUpdate(_receivedCompanion(idUser, item, local: local));
    // Si lo había quitado sin red y lo vuelvo a agregar, ya no se quita.
    if (local?.removing ?? false) {
      await (db.update(db.workoutReceivedTable)..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(id)))
          .write(const WorkoutReceivedTableCompanion(removing: Value(false)));
    }
  }

  // La lista del servidor reemplaza la mía. Lo que espera la red (un favorito, un «Quitar») no se toca.
  Future<void> replaceReceived(String idUser, List<Map<String, dynamic>> items) => db.transaction(() async {
    final locals = {
      for (final row in await (db.select(db.workoutReceivedTable)..where((row) => row.idUser.equals(idUser))).get())
        row.idWorkout: row,
    };
    final incoming = <String>{};
    for (final item in items) {
      final id = '${_map(item['workout'])?['id'] ?? ''}';
      if (id.isEmpty) continue;
      incoming.add(id);
      await db
          .into(db.workoutReceivedTable)
          .insertOnConflictUpdate(_receivedCompanion(idUser, item, local: locals[id]));
    }
    for (final local in locals.values) {
      if (incoming.contains(local.idWorkout) || local.favoritePending || local.removing) continue;
      await forgetReceived(idUser, local.idWorkout);
    }
  });

  Future<WorkoutReceivedRow?> receivedRowOf(String idUser, String idWorkout) => (db.select(
    db.workoutReceivedTable,
  )..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout))).getSingleOrNull();

  // Lo que espera la red: el favorito y «Quitar de mi cuenta».
  Future<List<WorkoutReceivedRow>> pendingReceived(String idUser) => (db.select(
    db.workoutReceivedTable,
  )..where((row) => row.idUser.equals(idUser) & (row.favoritePending.equals(true) | row.removing.equals(true)))).get();

  // La estrella de lo recibido: al teléfono ya, y sube en la próxima vuelta (`PUT /workouts/:id/me`).
  Future<void> setReceivedFavorite(String idUser, String idWorkout, bool value) =>
      (db.update(db.workoutReceivedTable)..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout)))
          .write(WorkoutReceivedTableCompanion(isFavorite: Value(value), favoritePending: const Value(true)));

  // Subió el favorito; si lo cambié mientras viajaba, sigue esperando.
  Future<void> receivedFavoriteSent(String idUser, String idWorkout, bool sent) =>
      (db.update(db.workoutReceivedTable)
            ..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout) & row.isFavorite.equals(sent)))
          .write(const WorkoutReceivedTableCompanion(favoritePending: Value(false)));

  // «Quitar de mi cuenta»: se esconde ya y se quita en el servidor en la próxima vuelta. No lo borra para nadie más.
  Future<void> removeReceived(String idUser, String idWorkout) =>
      (db.update(db.workoutReceivedTable)..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout)))
          .write(const WorkoutReceivedTableCompanion(removing: Value(true)));

  Future<void> forgetReceived(String idUser, String idWorkout) => (db.delete(
    db.workoutReceivedTable,
  )..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout))).go();

  // Los comentarios que veo (N2): el del creador, que va en el trabajo, y uno por persona. Los privados ajenos no llegan.
  // Vigila las dos tablas: un cambio en cualquiera vuelve a leer.
  Stream<List<WorkoutComment>> watchComments(String idUser, String idWorkout) => db
      .customSelect('SELECT 1', readsFrom: {db.workoutTable, db.workoutCommentTable})
      .watch()
      .asyncMap((_) => comments(idUser, idWorkout));

  Future<List<WorkoutComment>> comments(String idUser, String idWorkout) async {
    final workout = await workoutRow(idWorkout);
    if (workout == null) return const [];
    final others =
        await (db.select(db.workoutCommentTable)
              ..where((row) => row.idWorkout.equals(idWorkout))
              ..orderBy([(row) => OrderingTerm.asc(row.updatedAt)]))
            .get();
    return [
      if (workout.comments.trim().isNotEmpty)
        WorkoutComment(
          idUser: workout.createdBy ?? '',
          name: workout.createdByName,
          text: workout.comments,
          visible: workout.isVisibleComments,
          mine: workout.createdBy == idUser,
          byCreator: true,
        ),
      for (final comment in others)
        if (comment.comments.trim().isNotEmpty)
          WorkoutComment(
            idUser: comment.idUser,
            name: '${comment.firstName} ${comment.lastName}'.trim(),
            text: comment.comments,
            visible: comment.isVisibleComments,
            mine: comment.idUser == idUser,
            byCreator: false,
          ),
    ];
  }

  Future<WorkoutRow?> workoutRow(String id) =>
      (db.select(db.workoutTable)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<WorkoutMarkRow?> markRow(String idUser, String idWorkout) => (db.select(
    db.workoutMarkTable,
  )..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout))).getSingleOrNull();

  Future<WorkoutCommentRow?> commentRow(String idUser, String idWorkout) => (db.select(
    db.workoutCommentTable,
  )..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout))).getSingleOrNull();

  Future<HorseRow?> horseRow(String id) =>
      (db.select(db.horseTable)..where((row) => row.id.equals(id))).getSingleOrNull();

  // -------------------------------------------------------------------------------------------------------------- Escritura

  DateTime get _now => _clock();

  String _iso(DateTime at) => at.toUtc().toIso8601String();

  // Un trabajo nuevo (lo crea el cronómetro): el id nace aquí, con sus lapsos (los acumulados, en milisegundos).
  // Con [id], uno que la 2.3.1 guardó en este teléfono y nunca subió: conserva el suyo.
  Future<String> create(
    String idUser, {
    String? id,
    required String date,
    required List<int> lapTotalsMs,
    String? idHorse,
    String createdByName = '',
    Map<String, Object?> fields = const {},
  }) async {
    final idWorkout = id ?? _newId();
    final now = _now;
    // El desfase de este teléfono al cronometrar, salvo que venga en los campos.
    fields = {'utcOffset': _utcOffset(), ...fields};
    await db.transaction(() async {
      await db
          .into(db.workoutTable)
          .insert(
            _apply(
              WorkoutTableCompanion.insert(
                id: idWorkout,
                idHorse: Value(idHorse),
                date: date,
                laps: Value(jsonEncode([for (final lap in lapsFromTotals(lapTotalsMs)) lap.toJson()])),
                registerDate: Value(_iso(now)),
                createdBy: Value(idUser),
                createdByName: Value(createdByName),
                updatedBy: Value(idUser),
                localUpdatedAt: Value(now),
                dirtyFields: Value(encodeDirty(['date', ...fields.keys])),
                syncState: const Value(RowSync.pending),
              ),
              fields,
            ),
          );
      await db.enqueue(
        entity: WorkoutEntity.workout,
        entityId: idWorkout,
        op: OutboxOp.upsert,
        idUser: idUser,
        now: now,
      );
    });
    return idWorkout;
  }

  // Los lapsos desde los acumulados, con la velocidad de la 2.3.1 y del API (200 m por lapso; null bajo 5 s, que se muestra «—»).
  static List<WorkoutLap> lapsFromTotals(List<int> totalsMs) => [
    for (var i = 0; i < totalsMs.length; i++)
      () {
        final timeMs = totalsMs[i] - (i == 0 ? 0 : totalsMs[i - 1]);
        return WorkoutLap(
          lap: i + 1,
          timeMs: timeMs,
          totalMs: totalsMs[i],
          speedMph: timeMs < 5000 ? null : double.parse(lapSpeedMph(timeMs).toStringAsFixed(2)),
        );
      }(),
  ];

  // Ejecutar un agendado (fase 6; la 2.3.1, CP:4033-4060; 360 del programado): el mismo id recibe los lapsos y deja de ser
  // agendado. La fecha es la real del arranque (Luis, 10-Dic, punto 1). En la cola, «laps» en los campos sucios hace que el PUT
  // los lleve aunque el trabajo ya esté en la nube; el API los acepta una sola vez y avisa a los demás. Si ya no está en el
  // teléfono, devuelve false y el cronómetro lo guarda como uno nuevo: nunca se pierden los lapsos.
  // Si lo agendó otro (la regla del agendador, 04 § 4.2c; Luis, 12-Dic), pasa a ser mío, igual que en el servidor: su comentario se
  // queda como suyo, y el que yo hubiera escrito antes va en el trabajo, salvo que traiga uno nuevo.
  Future<bool> execute(
    String idUser,
    String id, {
    required String date,
    required List<int> lapTotalsMs,
    Map<String, Object?> fields = const {},
    String createdByName = '',
  }) async {
    final current = await workoutRow(id);
    if (current == null || executed(current)) return false;
    final now = _now;
    final theirs = current.idHorse != null && current.createdBy != idUser;
    final own = theirs ? await commentRow(idUser, id) : null;
    final keepOwn = own != null && own.comments.trim().isNotEmpty && '${fields['comments'] ?? ''}'.trim().isEmpty;
    final changes = {
      'utcOffset': _utcOffset(),
      ...fields,
      if (keepOwn) ...{'comments': own.comments, 'isVisibleComments': own.isVisibleComments},
      'date': date,
      'isCalendar': false,
    };
    await db.transaction(() async {
      if (theirs) await _keepSchedulerComment(current, idUser);
      await (db.update(db.workoutTable)..where((row) => row.id.equals(id))).write(
        _apply(
          WorkoutTableCompanion(
            laps: Value(jsonEncode([for (final lap in lapsFromTotals(lapTotalsMs)) lap.toJson()])),
            createdBy: theirs ? Value(idUser) : const Value.absent(),
            createdByName: theirs ? Value(createdByName) : const Value.absent(),
            comments: theirs ? const Value('') : const Value.absent(),
            isVisibleComments: theirs ? const Value(false) : const Value.absent(),
            updatedBy: Value(idUser),
            localUpdatedAt: Value(now),
            dirtyFields: Value(
              encodeDirty({
                ...decodeDirty(current.dirtyFields),
                ...changes.keys.where(editableFields.contains),
                lapsField,
              }),
            ),
            syncState: const Value(RowSync.pending),
            quarantineCode: const Value(null),
          ),
          changes,
        ),
      );
      await db.enqueue(entity: WorkoutEntity.workout, entityId: id, op: OutboxOp.upsert, idUser: idUser, now: now);
    });
    return true;
  }

  // El comentario de quien agendó pasa a su fila, y la mía se va con lo que tuviera en la cola. El servidor hace lo mismo: cuando
  // baja la suya, con su id, reemplaza a esta.
  Future<void> _keepSchedulerComment(WorkoutRow scheduled, String idUser) async {
    await forgetComment(idUser, scheduled.id);
    final waiting = await db.outboxFor(WorkoutEntity.comment, scheduled.id, idUser);
    if (waiting != null) await db.removeOutbox(waiting.id);
    final author = scheduled.createdBy;
    if (author == null || scheduled.comments.trim().isEmpty) return;
    final previous = await commentRow(author, scheduled.id);
    await db
        .into(db.workoutCommentTable)
        .insertOnConflictUpdate(
          WorkoutCommentTableCompanion.insert(
            id: previous?.id ?? _newId(),
            idWorkout: scheduled.id,
            idUser: author,
            comments: Value(scheduled.comments),
            isVisibleComments: Value(scheduled.isVisibleComments),
            firstName: Value(scheduled.createdByName),
            syncState: const Value(RowSync.synced),
          ),
        );
  }

  // La marca de la cola para los lapsos de un agendado que se ejecutó (no es un campo editable: solo viaja una vez).
  static const lapsField = 'laps';

  // Editar los datos (pestaña Datos): solo se anotan los campos que cambiaron, para la fusión por campos de un 409.
  Future<bool> updateFields(String idUser, String id, Map<String, Object?> changes) async {
    final current = await workoutRow(id);
    if (current == null) return false;
    final before = fieldsOf(current);
    final changed = [
      for (final entry in changes.entries)
        if (editableFields.contains(entry.key) && !_same(before[entry.key], entry.value)) entry.key,
    ];
    if (changed.isEmpty) return false;
    final now = _now;
    await db.transaction(() async {
      await (db.update(db.workoutTable)..where((row) => row.id.equals(id))).write(
        _apply(
          WorkoutTableCompanion(
            updatedBy: Value(idUser),
            localUpdatedAt: Value(now),
            dirtyFields: Value(encodeDirty({...decodeDirty(current.dirtyFields), ...changed})),
            syncState: const Value(RowSync.pending),
            quarantineCode: const Value(null),
          ),
          {for (final field in changed) field: changes[field]},
        ),
      );
      await db.enqueue(entity: WorkoutEntity.workout, entityId: id, op: OutboxOp.upsert, idUser: idUser, now: now);
    });
    return true;
  }

  // Asignar caballo a uno que no tiene (cuadro de asignar), o cambiarlo por otro (Luis, 9-Dic; 04 §4.2b). Quitarlo no se puede:
  // el API responde `HORSE_LOCKED`. Si el API rechaza el caballo nuevo, el trabajo queda en «Por subir» con su motivo, y
  // «Descartar» trae la copia del servidor, con su caballo (como cualquier cambio rechazado).
  Future<bool> assignHorse(String idUser, String id, String idHorse) async {
    final current = await workoutRow(id);
    if (current == null || current.idHorse == idHorse) return false;
    final now = _now;
    await db.transaction(() async {
      await (db.update(db.workoutTable)..where((row) => row.id.equals(id))).write(
        WorkoutTableCompanion(
          idHorse: Value(idHorse),
          updatedBy: Value(idUser),
          localUpdatedAt: Value(now),
          dirtyFields: Value(encodeDirty({...decodeDirty(current.dirtyFields), 'idHorse'})),
          syncState: const Value(RowSync.pending),
          quarantineCode: const Value(null),
        ),
      );
      await db.enqueue(entity: WorkoutEntity.workout, entityId: id, op: OutboxOp.upsert, idUser: idUser, now: now);
    });
    return true;
  }

  // La estrella y «Nuevo» (`PUT /workouts/:id/me`).
  Future<void> setFavorite(String idUser, String idWorkout, bool value) => _mark(idUser, idWorkout, isFavorite: value);

  // «Nuevo» se limpia al verlo en el carrusel.
  Future<void> markSeen(String idUser, String idWorkout) => _mark(idUser, idWorkout, isNew: false);

  Future<void> _mark(String idUser, String idWorkout, {bool? isFavorite, bool? isNew}) async {
    if (await workoutRow(idWorkout) == null) return;
    final current = await markRow(idUser, idWorkout);
    final favorite = current?.isFavorite ?? false;
    final fresh = current?.isNew ?? false;
    if ((isFavorite == null || isFavorite == favorite) && (isNew == null || isNew == fresh)) return;
    final now = _now;
    await db.transaction(() async {
      await db
          .into(db.workoutMarkTable)
          .insertOnConflictUpdate(
            WorkoutMarkTableCompanion.insert(
              idUser: idUser,
              idWorkout: idWorkout,
              isFavorite: Value(isFavorite ?? favorite),
              isNew: Value(isNew ?? fresh),
              localUpdatedAt: Value(now),
              dirtyFields: Value(
                encodeDirty({
                  ...decodeDirty(current?.dirtyFields ?? '[]'),
                  if (isFavorite != null) 'isFavorite',
                  if (isNew != null) 'isNew',
                }),
              ),
              syncState: const Value(RowSync.pending),
            ),
          );
      await db.enqueue(entity: WorkoutEntity.mark, entityId: idWorkout, op: OutboxOp.upsert, idUser: idUser, now: now);
    });
  }

  // Mi comentario (N2): el creador lo escribe en el trabajo (4.2); los demás, en el suyo (4.4). Uno por persona.
  Future<void> saveComment(
    String idUser,
    String idWorkout, {
    required String text,
    required bool visible,
    String firstName = '',
    String lastName = '',
  }) async {
    final workout = await workoutRow(idWorkout);
    if (workout == null) return;
    if (workout.createdBy == idUser) {
      await updateFields(idUser, idWorkout, {'comments': text.trim(), 'isVisibleComments': visible});
      return;
    }
    final current = await commentRow(idUser, idWorkout);
    if (current != null && current.comments == text.trim() && current.isVisibleComments == visible) return;
    final now = _now;
    await db.transaction(() async {
      await db
          .into(db.workoutCommentTable)
          .insertOnConflictUpdate(
            WorkoutCommentTableCompanion.insert(
              id: current?.id ?? _newId(),
              idWorkout: idWorkout,
              idUser: idUser,
              comments: Value(text.trim()),
              isVisibleComments: Value(visible),
              firstName: Value(current?.firstName ?? firstName),
              lastName: Value(current?.lastName ?? lastName),
              updatedAt: Value(current?.updatedAt ?? _iso(now)),
              localUpdatedAt: Value(now),
              syncState: const Value(RowSync.pending),
            ),
          );
      await db.enqueue(
        entity: WorkoutEntity.comment,
        entityId: idWorkout,
        op: OutboxOp.upsert,
        idUser: idUser,
        now: now,
      );
    });
  }

  Future<void> deleteComment(String idUser, String idWorkout) async {
    final workout = await workoutRow(idWorkout);
    if (workout == null) return;
    if (workout.createdBy == idUser) {
      await updateFields(idUser, idWorkout, {'comments': ''});
      return;
    }
    final current = await commentRow(idUser, idWorkout);
    if (current == null) return;
    final now = _now;
    await db.transaction(() async {
      // Se vacía ya (y se esconde); la fila se va cuando el servidor lo confirma.
      await (db.update(db.workoutCommentTable)..where((row) => row.id.equals(current.id))).write(
        WorkoutCommentTableCompanion(
          comments: const Value(''),
          localUpdatedAt: Value(now),
          syncState: const Value(RowSync.pending),
          quarantineCode: const Value(null),
        ),
      );
      await db.enqueue(
        entity: WorkoutEntity.comment,
        entityId: idWorkout,
        op: OutboxOp.delete,
        idUser: idUser,
        now: now,
      );
    });
  }

  // Borrar para todos (4.5): se esconde ya y se borra al subir. Si nunca subió, se va del teléfono sin pasar por la red.
  Future<void> delete(String idUser, String id) async {
    final current = await workoutRow(id);
    if (current == null) return;
    if (current.version == 0) {
      await forget(id);
      return;
    }
    final now = _now;
    await db.transaction(() async {
      await (db.update(db.workoutTable)..where((row) => row.id.equals(id))).write(
        WorkoutTableCompanion(
          localUpdatedAt: Value(now),
          syncState: const Value(RowSync.pending),
          quarantineCode: const Value(null),
        ),
      );
      await db.enqueue(entity: WorkoutEntity.workout, entityId: id, op: OutboxOp.delete, idUser: idUser, now: now);
    });
  }

  // El trabajo se fue del teléfono: se lleva sus marcas, sus comentarios (en cascada) y sus anotaciones en la cola.
  Future<void> forget(String id) => db.transaction(() async {
    await (db.delete(
      db.outboxTable,
    )..where((row) => row.entityId.equals(id) & row.entity.isIn(WorkoutEntity.all))).go();
    await (db.delete(db.workoutCommentTable)..where((row) => row.idWorkout.equals(id))).go();
    await (db.delete(db.workoutTable)..where((row) => row.id.equals(id))).go();
  });

  // ------------------------------------------------------------------------------------------------------- Lo del servidor

  // La vista del trabajo (4.1): `{workout, laps, me}`. Con `force`, aunque la fila tenga cambios sin subir: solo lo usa la
  // subida cuando el dato no cambió mientras viajaba.
  Future<void> applyServer(
    String idUser,
    Map<String, dynamic>? view, {
    bool forceWorkout = false,
    bool forceMark = false,
  }) async {
    final workout = _map(view?['workout']);
    if (workout == null || workout['id'] == null) return;
    final id = '${workout['id']}';
    final local = await workoutRow(id);
    if (local == null || forceWorkout || local.syncState == RowSync.synced) {
      await db.into(db.workoutTable).insertOnConflictUpdate(_workoutCompanion(workout, view?['laps']));
    }
    final me = _map(view?['me']);
    if (me != null) {
      final mark = await markRow(idUser, id);
      if (mark == null || forceMark || mark.syncState == RowSync.synced) {
        await db
            .into(db.workoutMarkTable)
            .insertOnConflictUpdate(
              WorkoutMarkTableCompanion.insert(
                idUser: idUser,
                idWorkout: id,
                isFavorite: Value(_flag(me['isFavorite'])),
                isNew: Value(_flag(me['isNew'])),
                dirtyFields: const Value('[]'),
                syncState: const Value(RowSync.synced),
              ),
            );
      }
    }
  }

  // La respuesta de subir o quitar un archivo (la vista 4.1, 04 §4.6). Si el trabajo no tiene cambios sin subir, entra completa
  // con su versión nueva. Si los tiene, solo cambian los archivos: la versión queda, y la subida de esos cambios recibe un 409 que
  // fusiona por campos. Nunca pisa lo que el usuario escribió.
  Future<void> applyMedia(String idUser, Map<String, dynamic> view) async {
    final workout = _map(view['workout']);
    if (workout == null || workout['id'] == null) return;
    final local = await workoutRow('${workout['id']}');
    if (local == null) return;
    if (local.syncState == RowSync.synced) return applyServer(idUser, view);
    await (db.update(
      db.workoutTable,
    )..where((row) => row.id.equals(local.id))).write(WorkoutTableCompanion(media: Value(_json(workout['media']))));
  }

  // Un comentario ajeno o el mío (4.4). Vacío y ajeno: se volvió privado, se quita. Se guarda aunque su trabajo todavía no
  // esté: puede llegar en la página siguiente.
  Future<void> applyComment(String idUser, Map<String, dynamic>? json, {bool force = false}) async {
    if (json == null || json['id'] == null) return;
    final idWorkout = '${json['idWorkout'] ?? ''}';
    final author = '${json['idUser'] ?? ''}';
    if (idWorkout.isEmpty) return;
    final local = await commentRow(author, idWorkout);
    if (local != null && !force && local.syncState != RowSync.synced) return;
    final text = '${json['comments'] ?? ''}';
    // Un comentario rehecho con otro id reemplaza al anterior (uno por persona).
    if (local != null && local.id != '${json['id']}') {
      await (db.delete(db.workoutCommentTable)..where((row) => row.id.equals(local.id))).go();
    }
    if (text.trim().isEmpty && author != idUser) {
      await (db.delete(db.workoutCommentTable)..where((row) => row.id.equals('${json['id']}'))).go();
      return;
    }
    await db
        .into(db.workoutCommentTable)
        .insertOnConflictUpdate(
          WorkoutCommentTableCompanion.insert(
            id: '${json['id']}',
            idWorkout: idWorkout,
            idUser: author,
            comments: Value(text),
            isVisibleComments: Value(_flag(json['isVisibleComments'])),
            firstName: Value('${json['firstName'] ?? ''}'),
            lastName: Value('${json['lastName'] ?? ''}'),
            updatedAt: Value(_text(json['updatedAt'])),
            syncState: const Value(RowSync.synced),
            quarantineCode: const Value(null),
          ),
        );
  }

  // La baja de un comentario (`removed`, `reason: comment`). El mío con cambios sin subir se queda.
  Future<void> removeComment(String idComment) async {
    final row = await (db.select(db.workoutCommentTable)..where((r) => r.id.equals(idComment))).getSingleOrNull();
    if (row == null || row.syncState != RowSync.synced) return;
    await (db.delete(db.workoutCommentTable)..where((r) => r.id.equals(idComment))).go();
  }

  Future<void> forgetComment(String idUser, String idWorkout) => (db.delete(
    db.workoutCommentTable,
  )..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout))).go();

  static Map<String, dynamic>? _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : null;

  static String? _text(Object? value) => value == null ? null : '$value';

  static bool _flag(Object? value) => value == true || value == 1 || value == '1';

  static String? _json(Object? value) => switch (value) {
    null => null,
    final String text => text.isEmpty ? null : text,
    _ => jsonEncode(value),
  };

  WorkoutTableCompanion _workoutCompanion(Map<String, dynamic> json, Object? laps) => WorkoutTableCompanion(
    id: Value('${json['id']}'),
    idHorse: Value(_text(json['idHorse'])),
    date: Value('${json['date'] ?? ''}'),
    trainer: Value('${json['trainer'] ?? ''}'),
    jockey: Value('${json['jockey'] ?? ''}'),
    racecourse: Value('${json['racecourse'] ?? ''}'),
    surface: Value('${json['surface'] ?? ''}'),
    distance: Value('${json['distance'] ?? ''}'),
    workoutType: Value('${json['workoutType'] ?? ''}'),
    workoutTime: Value('${json['workoutTime'] ?? ''}'),
    trackCondition: Value('${json['trackCondition'] ?? ''}'),
    weatherData: Value(_json(json['weatherData'])),
    media: Value(_json(json['media'])),
    customColor: Value('${json['customColor'] ?? ''}'),
    isCalendar: Value(_flag(json['isCalendar'])),
    comments: Value('${json['comments'] ?? ''}'),
    isVisibleComments: Value(_flag(json['isVisibleComments'])),
    sessionId: Value(_text(json['sessionId'])),
    actualDistanceFurlongs: Value((json['actualDistanceFurlongs'] as num?)?.toInt()),
    utcOffset: Value((json['utcOffset'] as num?)?.toInt()),
    // Sin lapsos en la respuesta, los guardados se quedan: los lapsos se escriben una sola vez (04, 4.2). Una fila nueva toma
    // la lista vacía de la columna. Antes, la respuesta de mis marcas sin lapsos los borraba (prueba de Luis, 8-Dic).
    laps: laps is List ? Value(jsonEncode(laps)) : const Value.absent(),
    registerDate: Value(_text(json['registerDate'])),
    createdBy: Value(_text(json['createdBy'])),
    createdByName: Value('${json['createdByName'] ?? ''}'),
    updatedBy: Value(_text(json['updatedBy'])),
    version: Value((json['version'] as num?)?.toInt() ?? 1),
    serverUpdatedAt: Value(_text(json['updatedAt'])),
    dirtyFields: const Value('[]'),
    syncState: const Value(RowSync.synced),
    quarantineCode: const Value(null),
  );

  // Escribe en la fila los campos dados, con el tipo de cada columna.
  static WorkoutTableCompanion _apply(WorkoutTableCompanion companion, Map<String, Object?> fields) {
    String str(String key) => '${fields[key] ?? ''}';
    return companion.copyWith(
      date: fields.containsKey('date') ? Value(str('date')) : companion.date,
      trainer: fields.containsKey('trainer') ? Value(str('trainer')) : companion.trainer,
      jockey: fields.containsKey('jockey') ? Value(str('jockey')) : companion.jockey,
      racecourse: fields.containsKey('racecourse') ? Value(str('racecourse')) : companion.racecourse,
      surface: fields.containsKey('surface') ? Value(str('surface')) : companion.surface,
      distance: fields.containsKey('distance') ? Value(str('distance')) : companion.distance,
      workoutType: fields.containsKey('workoutType') ? Value(str('workoutType')) : companion.workoutType,
      trackCondition: fields.containsKey('trackCondition') ? Value(str('trackCondition')) : companion.trackCondition,
      weatherData: fields.containsKey('weatherData') ? Value(_json(fields['weatherData'])) : companion.weatherData,
      customColor: fields.containsKey('customColor') ? Value(str('customColor')) : companion.customColor,
      isCalendar: fields.containsKey('isCalendar') ? Value(_flag(fields['isCalendar'])) : companion.isCalendar,
      comments: fields.containsKey('comments') ? Value(str('comments')) : companion.comments,
      isVisibleComments: fields.containsKey('isVisibleComments')
          ? Value(_flag(fields['isVisibleComments']))
          : companion.isVisibleComments,
      sessionId: fields.containsKey('sessionId') ? Value(_text(fields['sessionId'])) : companion.sessionId,
      actualDistanceFurlongs: fields.containsKey('actualDistanceFurlongs')
          ? Value((fields['actualDistanceFurlongs'] as num?)?.toInt())
          : companion.actualDistanceFurlongs,
      utcOffset: fields.containsKey('utcOffset') ? Value((fields['utcOffset'] as num?)?.toInt()) : companion.utcOffset,
    );
  }

  // El 409: los campos que no toqué toman la copia del servidor; los míos se quedan, y la versión pasa a la del servidor.
  // Un agendado que ejecuté aquí y que otro teléfono ya ejecutó (el servidor trae lapsos): mis lapsos no se pierden, pasan a un
  // trabajo nuevo con mis datos, y el agendado toma la copia del servidor (360 del programado, escenario de los dos teléfonos).
  Future<void> mergeWorkout(String id, Map<String, dynamic>? view) async {
    final server = _map(view?['workout']);
    final local = await workoutRow(id);
    if (server == null || local == null) return;
    var dirty = decodeDirty(local.dirtyFields);
    final serverLaps = view?['laps'];
    if (dirty.contains(lapsField) && serverLaps is List && serverLaps.isNotEmpty) {
      if (!_sameLaps(local, serverLaps)) {
        await _splitExecuted(local, server, serverLaps);
        return;
      }
      // Son los míos: subieron y se perdió la respuesta. Nada que separar; solo sube lo que haya cambiado después.
      dirty = {...dirty}..remove(lapsField);
    }
    final mine = fieldsOf(local);
    final merged = _apply(_workoutCompanion(server, view?['laps']), {
      for (final field in dirty)
        if (editableFields.contains(field)) field: mine[field],
    });
    await (db.update(db.workoutTable)..where((row) => row.id.equals(id))).write(
      merged.copyWith(
        idHorse: dirty.contains('idHorse') ? Value(local.idHorse) : merged.idHorse,
        dirtyFields: Value(encodeDirty(dirty)),
        syncState: const Value(RowSync.pending),
        localUpdatedAt: Value(local.localUpdatedAt),
      ),
    );
  }

  // Los mismos acumulados, en centésimas, que es como viajan.
  static bool _sameLaps(WorkoutRow local, List<Object?> serverLaps) {
    int hundredths(num ms) => (ms / 10).round();
    final mine = [for (final lap in decodeLaps(local.laps)) hundredths(lap.totalMs)];
    final theirs = [for (final lap in serverLaps) hundredths((_map(lap)?['totalMs'] as num?) ?? -1)];
    return listEquals(mine, theirs);
  }

  Future<void> _splitExecuted(WorkoutRow local, Map<String, dynamic> server, List<Object?> serverLaps) async {
    final id = _newId();
    final idUser = local.updatedBy ?? local.createdBy ?? '';
    final now = _now;
    await db.transaction(() async {
      await db
          .into(db.workoutTable)
          .insert(
            local
                .toCompanion(false)
                .copyWith(
                  id: Value(id),
                  isCalendar: const Value(false),
                  media: const Value(null),
                  registerDate: Value(_iso(now)),
                  createdBy: Value(idUser),
                  version: const Value(0),
                  serverUpdatedAt: const Value(null),
                  localUpdatedAt: Value(now),
                  dirtyFields: Value(encodeDirty(['date', ...editableFields])),
                  syncState: const Value(RowSync.pending),
                  quarantineCode: const Value(null),
                ),
          );
      await db.enqueue(entity: WorkoutEntity.workout, entityId: id, op: OutboxOp.upsert, idUser: idUser, now: now);
      await db.into(db.workoutTable).insertOnConflictUpdate(_workoutCompanion(server, serverLaps));
    });
  }

  static Map<String, Object?> fieldsOf(WorkoutRow row) => {
    'date': row.date,
    'trainer': row.trainer,
    'jockey': row.jockey,
    'racecourse': row.racecourse,
    'surface': row.surface,
    'distance': row.distance,
    'workoutType': row.workoutType,
    'trackCondition': row.trackCondition,
    'weatherData': row.weatherData,
    'customColor': row.customColor,
    'isCalendar': row.isCalendar,
    'comments': row.comments,
    'isVisibleComments': row.isVisibleComments,
    'sessionId': row.sessionId,
    'actualDistanceFurlongs': row.actualDistanceFurlongs,
    'utcOffset': row.utcOffset,
  };

  // El valor de un campo como lo pide el API (4.2): banderas 0/1, el clima como objeto y la fecha con «T».
  static Object? apiValue(String field, Object? value) => switch (field) {
    'isCalendar' || 'isVisibleComments' => _flag(value) ? 1 : 0,
    'weatherData' => value is String && value.isNotEmpty ? jsonDecode(value) : null,
    'date' => dbDateTime('${value ?? ''}').replaceFirst(' ', 'T'),
    _ => value,
  };

  static bool _same(Object? a, Object? b) {
    if (a is bool || b is bool) return _flag(a) == _flag(b);
    String norm(Object? value) => value == null ? '' : '$value'.trim();
    return norm(a) == norm(b);
  }

  // Marca el trabajo, mi marca o mi comentario (o los saca de la cuarentena).
  Future<void> setWorkoutState(String id, String state, {String? code}) =>
      (db.update(db.workoutTable)..where((row) => row.id.equals(id))).write(
        WorkoutTableCompanion(syncState: Value(state), quarantineCode: Value(code)),
      );

  Future<void> setMarkState(String idUser, String idWorkout, String state) =>
      (db.update(db.workoutMarkTable)..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout)))
          .write(WorkoutMarkTableCompanion(syncState: Value(state)));

  Future<void> setCommentState(String idUser, String idWorkout, String state, {String? code}) =>
      (db.update(db.workoutCommentTable)..where((row) => row.idUser.equals(idUser) & row.idWorkout.equals(idWorkout)))
          .write(WorkoutCommentTableCompanion(syncState: Value(state), quarantineCode: Value(code)));

  // Entró otra cuenta (§ 5.6): se borran los trabajos que esta cuenta no ve y no esperan subir; lo pendiente se queda, escondido.
  // Las marcas de las demás cuentas, también, salvo las pendientes. Los comentarios se van en cascada con su trabajo.
  Future<void> forgetOtherAccounts(String idUser) async {
    await db.customStatement('DELETE FROM userhorseworkout WHERE "idUser" <> ? AND "syncState" = \'synced\'', [idUser]);
    await db.customStatement(
      'DELETE FROM workout WHERE NOT EXISTS (SELECT 1 FROM outbox o WHERE o."entityId" = workout.id) '
      'AND NOT (workout."idHorse" IS NULL AND workout."createdBy" = ?) '
      'AND NOT EXISTS (SELECT 1 FROM userhorse u WHERE u."idHorse" = workout."idHorse" AND u."idUser" = ?)',
      [idUser, idUser],
    );
    await db.customStatement(
      'DELETE FROM workoutcomment WHERE "syncState" = \'synced\' '
      'AND NOT EXISTS (SELECT 1 FROM workout w WHERE w.id = workoutcomment."idWorkout")',
    );
    // Lo recibido de las demás cuentas, salvo lo que espera la red.
    await db.customStatement(
      'DELETE FROM workout_received WHERE "idUser" <> ? AND "favoritePending" = 0 AND removing = 0',
      [idUser],
    );
    db.markTablesUpdated([db.workoutMarkTable, db.workoutTable, db.workoutCommentTable, db.workoutReceivedTable]);
  }
}

final workoutsRepositoryProvider = Provider<WorkoutsRepository>(
  (ref) => WorkoutsRepository(ref.watch(appDatabaseProvider)),
);
