import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/db/app_database.dart';
import '../../core/files/file_uploads.dart';
import '../../core/sync/outbox.dart';
import '../horses/horse_models.dart';
import '../horses/horses_repository.dart';
import '../workouts/workout_files.dart';
import '../workouts/workouts_repository.dart';
import 'legacy_database.dart';
import 'legacy_values.dart';

// Lo que la 2.3.1 dejó sin subir en este teléfono pasa a las colas de la 2.5 (360_DATOS_231_20261212, § 2; decisiones del 12-Dic).
// Corre una vez por cuenta, después de bajar todo de la nube, y compara por id: lo que falta allá se recupera y sube solo. Si otro
// cambió lo mismo después, gana la nube. Nada se borra del archivo viejo hasta 90 días después de que todo haya subido.

@immutable
class LegacyImportResult {
  const LegacyImportResult({
    this.horses = 0,
    this.workouts = 0,
    this.files = 0,
    this.changes = 0,
    this.latestId,
    this.scheduledDay,
  });

  final int horses;
  // Los que faltaban en la nube y los que estaban allá sin sus lapsos.
  final int workouts;
  final int files;
  // Cambios, borrados y favoritos.
  final int changes;
  // Lo que abre «Ver»: el más reciente con lapsos y, si solo había agendados, el día del último.
  final String? latestId;
  final DateTime? scheduledDay;

  bool get isEmpty => horses + workouts + files + changes == 0;
}

typedef _Staged = ({LegacyFile file, StagedFile staged, String idWorkout});

class LegacyImporter {
  LegacyImporter({
    required this.db,
    required this.horses,
    required this.workouts,
    required this.files,
    required this.source,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final HorsesRepository horses;
  final WorkoutsRepository workouts;
  final FileUploads files;
  final LegacySource source;
  final DateTime Function() _clock;

  static const keepFor = Duration(days: 90);
  // Cuánto puede tardar en verse en la nube una subida de este mismo teléfono.
  static const _ownUpload = Duration(minutes: 2);

  // Una lectura por cuenta y por arranque: si la base vieja no se puede leer, se intenta al volver a abrir la app.
  final Set<String> _tried = {};

  // [idUser] ya bajó todo de la nube. Devuelve lo recuperado, o null si no había nada que hacer.
  Future<LegacyImportResult?> run(String idUser) async {
    try {
      if (!await source.exists()) return null;
      final done = await _state(idUser);
      if (done != null) {
        await _finish(done);
        return null;
      }
      if (!_tried.add(idUser)) return null;
      final old = await source.read();
      if (old == null) return null;
      final result = await _import(idUser, old);
      return result.isEmpty ? null : result;
    } catch (error) {
      // Lo viejo nunca impide usar la app, y sigue intacto en su archivo. Solo el tipo: el error podría llevar un dato.
      debugPrint('LegacyImporter.run => ${error.runtimeType}');
      return null;
    }
  }

  Future<LegacyImportRow?> _state(String idUser) =>
      (db.select(db.legacyImportTable)..where((row) => row.idUser.equals(idUser))).getSingleOrNull();

  Future<LegacyImportResult> _import(String idUser, LegacySnapshot old) async {
    // Los archivos se copian antes de la transacción: un video pesado no detiene la base. Su id sale del trabajo y del nombre: si la
    // app se cierra a la mitad, se copian encima.
    final staged = await _stageFiles(idUser, old);
    return db.transaction(() async {
      final newHorses = await _horses(idUser, old);
      final recovered = <String>{};
      var changes = newHorses.changes;
      for (final row in old.workouts) {
        switch (await _workout(idUser, old, row)) {
          case _Outcome.recovered:
            recovered.add('${row['id']}');
          case _Outcome.changed:
            changes++;
          case _Outcome.none:
            break;
        }
      }
      final rows = [for (final id in recovered) ?await workouts.workoutRow(id)]
        ..sort((a, b) => _wire(b.date).compareTo(_wire(a.date)));
      changes += await _favorites(idUser, old);
      var queued = 0;
      for (final item in staged) {
        // Sin el trabajo (lo borraron, o no es mío) el archivo no tiene a dónde ir.
        if (await workouts.workoutRow(item.idWorkout) == null || await _removing(idUser, item.idWorkout)) {
          await files.dropStaged(item.staged);
          continue;
        }
        await files.queueStaged(
          item.staged,
          idUser: idUser,
          idWorkout: item.idWorkout,
          audience: item.file.audience,
          moment: item.file.moment,
        );
        queued++;
      }
      await db
          .into(db.legacyImportTable)
          .insert(
            LegacyImportTableCompanion.insert(idUser: idUser, importedAt: _clock(), workouts: Value(recovered.length)),
          );
      return LegacyImportResult(
        horses: newHorses.created,
        workouts: recovered.length,
        files: queued,
        changes: changes,
        latestId: rows.where(WorkoutsRepository.executed).firstOrNull?.id,
        scheduledDay: rows.isEmpty ? null : DateTime.tryParse(rows.first.date),
      );
    });
  }

  // ---------------------------------------------------------------------------------------------------------------- La regla

  // Alguna vez estuvo en la nube: lo bajó de allá, o subió desde aquí. Si hoy no está, lo borraron en otro lado.
  static bool _wasInCloud(LegacyRow row, List<LegacyQueueRow> queue) =>
      row['syncStatus'] == 1 || queue.any((item) => item.synced && !item.removes);

  // ¿Alguien lo cambió en la nube después de mi cambio? Una subida de este mismo teléfono no cuenta.
  static bool _changedAfter(String? serverUpdatedAt, DateTime? mine, List<LegacyQueueRow> queue) {
    final server = DateTime.tryParse(serverUpdatedAt ?? '');
    if (server == null || mine == null) return true;
    if (!server.isAfter(mine)) return false;
    return !queue.any((item) => item.syncedAt != null && item.syncedAt!.difference(server).abs() <= _ownUpload);
  }

  // El último cambio sin subir de esta cuenta, con la copia completa. El de solo fotos no trae los demás campos.
  static LegacyQueueRow? _lastChange(List<LegacyQueueRow> queue, String idUser, String key) => queue
      .where((item) => !item.synced && !item.removes && item.data.containsKey(key) && item.data['updatedBy'] == idUser)
      .lastOrNull;

  // Un borrado no dice quién lo hizo: es mío si nadie más usó este teléfono, o si lo creé yo.
  static LegacyQueueRow? _removal(LegacySnapshot old, List<LegacyQueueRow> queue, LegacyRow row, String idUser) {
    final alone = old.users.length == 1 && old.users.single == idUser;
    if (!alone && row['createdBy'] != idUser) return null;
    return queue.where((item) => !item.synced && item.removes).lastOrNull;
  }

  // ---------------------------------------------------------------------------------------------------------------- Caballos

  Future<({int created, int changes})> _horses(String idUser, LegacySnapshot old) async {
    var created = 0;
    var changes = 0;
    for (final row in old.horses) {
      if (!isLegacyId(row['id'])) continue;
      final id = '${row['id']}';
      final queue = old.queueOf('horse', id);
      final removal = _removal(old, queue, row, idUser);
      final local = await horses.horseRow(id);
      if (local == null) {
        final mine = row['createdBy'] == idUser && row['status'] != 0 && removal == null;
        if (!mine || _wasInCloud(row, queue)) continue;
        final draft = legacyHorseDraft(row);
        // El API no acepta un caballo sin nombre.
        if (draft.name.isEmpty) continue;
        await horses.create(idUser, draft, id: id);
        created++;
        continue;
      }
      // Con cambios de la 2.5 sin subir, manda lo nuevo.
      if (local.version == 0 || local.syncState != RowSync.synced) continue;
      if (removal != null) {
        if (_changedAfter(local.serverUpdatedAt, removal.createdAt, queue)) continue;
        // La 2.3.1 borraba el caballo entero si era su único dueño. Aquí solo sale de mi lista: nada se borra para todos con un
        // pedido viejo. Si soy el único, el API lo rechaza y queda en «Por subir».
        await horses.removeFromList(idUser, id);
        changes++;
        continue;
      }
      final change = _lastChange(queue, idUser, 'name');
      if (change == null || _changedAfter(local.serverUpdatedAt, change.createdAt, queue)) continue;
      if (await horses.update(idUser, id, legacyHorseDraft(change.data, over: local))) changes++;
    }
    return (created: created, changes: changes);
  }

  // ---------------------------------------------------------------------------------------------------------------- Trabajos

  static List<int> _lapsOf(LegacySnapshot old, String id) {
    final stored = legacyLapTotals(old.laps[id] ?? const []);
    if (stored.isNotEmpty) return stored;
    // Como la 2.3.1 al subir: sin lapsos en su tabla, los de la cola.
    return legacyLapTotals([
      for (final item in old.queue)
        if (item.entityType == 'workouttime' && !item.removes && item.data['idWorkout'] == id) item.data,
    ]);
  }

  Future<_Outcome> _workout(String idUser, LegacySnapshot old, LegacyRow row) async {
    if (!isLegacyId(row['id'])) return _Outcome.none;
    final id = '${row['id']}';
    final mine = row['createdBy'] == idUser;
    final queue = old.queueOf('workout', id);
    final removal = _removal(old, queue, row, idUser);
    final laps = _lapsOf(old, id);
    final local = await workouts.workoutRow(id);

    if (local == null) {
      final lost = mine && row['status'] != 0 && removal == null && !_wasInCloud(row, queue);
      // Una fecha rara no deja el trabajo sin recuperar: vale la de su registro.
      final date =
          legacyDate(row['date']) ??
          legacyDate(legacyText(row['date']).replaceAll('Z', '')) ??
          legacyDate(legacyText(row['registerDate']).replaceAll('Z', ''));
      if (!lost || date == null) return _Outcome.none;
      final scheduled = laps.isEmpty && row['isCalendar'] == 1;
      await workouts.create(
        idUser,
        id: id,
        date: date,
        lapTotalsMs: laps,
        // Si me quitaron el caballo, el API lo rechaza y queda en «Por subir» con su motivo (360, § 4).
        idHorse: legacyHorse(row['idHorse']),
        // Sin desfase, como todo lo de la 2.3.1: no se sabe en qué zona se hizo.
        fields: {...legacyWorkoutFields(row), 'utcOffset': null, 'isCalendar': scheduled},
      );
      // Sin lapsos y sin marca de agendado se guarda, pero no se ve en ninguna pantalla: no se cuenta en el aviso.
      return laps.isNotEmpty || scheduled ? _Outcome.recovered : _Outcome.changed;
    }
    // Con cambios de la 2.5 sin subir, manda lo nuevo.
    if (local.version == 0 || local.syncState != RowSync.synced) return _Outcome.none;

    if (removal != null) {
      if (_changedAfter(local.serverUpdatedAt, removal.createdAt, queue)) return _Outcome.none;
      await workouts.delete(idUser, id);
      return _Outcome.changed;
    }

    final change = _lastChange(queue, idUser, 'date');
    final fresh = change != null && !_changedAfter(local.serverUpdatedAt, change.createdAt, queue);
    final fields = fresh ? _changesOf(local, change.data, mine: local.createdBy == idUser) : <String, Object?>{};

    // En la nube sin sus lapsos (el agendado que se cronometró, o la subida que se cortó): los lapsos solo están aquí.
    if (laps.isNotEmpty && !WorkoutsRepository.executed(local) && (mine || change != null)) {
      final done = await workouts.execute(
        idUser,
        id,
        date: legacyDate(change?.data['date'] ?? row['date']) ?? local.date,
        lapTotalsMs: laps,
        fields: {...fields, 'utcOffset': local.utcOffset},
      );
      return done ? _Outcome.recovered : _Outcome.none;
    }

    if (!fresh) return _Outcome.none;
    var changed = await workouts.updateFields(idUser, id, {
      ...fields,
      if (legacyDate(change.data['date']) case final date? when date != _wire(local.date)) 'date': date,
    });
    // Solo asignar o cambiar: nunca quitar el caballo (doc 01, 9-Dic).
    final horse = await _usableHorse(idUser, change.data['idHorse']);
    if (horse != null && horse != local.idHorse && await workouts.assignHorse(idUser, id, horse)) changed = true;
    return changed ? _Outcome.changed : _Outcome.none;
  }

  // El caballo de un cambio viejo, si todavía lo tengo: uno que perdí dejaría en «Por subir» un trabajo que ya está en la nube.
  Future<String?> _usableHorse(String idUser, Object? value) async {
    final id = legacyHorse(value);
    final access = id == null ? null : await horses.accessRow(idUser, id);
    return access == null || AccessLevel.parse(access.accessType) == AccessLevel.blocked ? null : id;
  }

  static String _wire(String date) => WorkoutsRepository.dbDateTime(date).replaceFirst(' ', 'T');

  // Lo que cambió frente a la nube. El comentario del creador solo lo escribe él, y su visibilidad solo cuenta si cambió el texto:
  // la bajada de la 2.3.1 la ponía siempre en privado.
  static Map<String, Object?> _changesOf(WorkoutRow local, LegacyRow data, {required bool mine}) {
    final before = WorkoutsRepository.fieldsOf(local);
    String norm(Object? value) => value == null ? '' : '$value'.trim();
    final comments = mine && norm(data['comments']) != norm(local.comments);
    return {
      for (final MapEntry(:key, :value) in legacyWorkoutFields(data).entries)
        if (switch (key) {
          'comments' || 'isVisibleComments' => comments,
          // El clima no se edita en la 2.3.1; su JSON cambia de orden al guardarse en la base.
          'weatherData' => false,
          // Vacío aquí puede ser un valor que el API no acepta: nunca borra el de la nube.
          'surface' ||
          'distance' ||
          'workoutType' ||
          'trackCondition' ||
          'sessionId' ||
          'customColor' ||
          'actualDistanceFurlongs' => norm(value).isNotEmpty && norm(value) != norm(before[key]),
          _ => norm(value) != norm(before[key]),
        })
          key: value,
    };
  }

  Future<bool> _removing(String idUser, String idWorkout) async =>
      (await db.outboxFor(WorkoutEntity.workout, idWorkout, idUser))?.op == OutboxOp.delete;

  // --------------------------------------------------------------------------------------------------- Favoritos y archivos

  // La última estrella sin subir de cada trabajo y de cada caballo.
  Future<int> _favorites(String idUser, LegacySnapshot old) async {
    final stars = <(String, String), bool>{};
    for (final item in old.queue) {
      final key = switch (item.entityType) {
        'userhorseworkout' => 'idWorkout',
        'userhorse' => 'idHorse',
        _ => null,
      };
      if (key == null || item.synced || item.action != 'UPDATE' || item.data['idUser'] != idUser) continue;
      final value = item.data['isFavorite'];
      if (value != null) stars[(key, legacyText(item.data[key]))] = value == true || value == 1;
    }
    var changes = 0;
    for (final MapEntry(key: (kind, id), :value) in stars.entries) {
      if (kind == 'idWorkout') {
        if (await workouts.workoutRow(id) == null || await _removing(idUser, id)) continue;
        if ((await workouts.markRow(idUser, id))?.isFavorite == value) continue;
        await workouts.setFavorite(idUser, id, value);
      } else {
        final access = await horses.accessRow(idUser, id);
        if (access == null || access.isFavorite == value) continue;
        await horses.setFavorite(idUser, id, value);
      }
      changes++;
    }
    return changes;
  }

  Future<List<_Staged>> _stageFiles(String idUser, LegacySnapshot old) async {
    final out = <_Staged>[];
    for (final row in old.workouts) {
      if (!isLegacyId(row['id'])) continue;
      final id = '${row['id']}';
      // La última copia de la cola manda: la bajada de la 2.3.1 pisa los archivos de la fila.
      final cloud = '${(await workouts.workoutRow(id))?.media ?? ''}${legacyText(row['media'])}';
      final last = old.queueOf('workout', id).where((item) => item.data.containsKey('media')).lastOrNull;
      for (final file in legacyLocalFiles(last == null ? row['media'] : last.data['media'])) {
        if (file.uploadedBy != idUser) continue;
        // Ya está en la nube: allá conserva su nombre.
        if (_uploadedName(cloud, file.path.split('/').last)) continue;
        final found = await source.media(file.path);
        // Una línea por archivo que se queda: antes se saltaba en silencio (18-Dic). Solo el nombre, que es un id.
        if (found == null) {
          debugPrint('LegacyImporter => no está en el teléfono: ${file.path.split('/').last}');
          continue;
        }
        final kind = file.audio
            ? (contentType: voiceNoteContentType, extension: 'm4a')
            : sniffMedia(await _head(found));
        // Un formato que el API no acepta: se queda en el teléfono.
        if (kind == null) {
          debugPrint('LegacyImporter => formato no aceptado: ${file.path.split('/').last}');
          continue;
        }
        out.add((
          file: file,
          idWorkout: id,
          staged: await files.stage(
            found,
            id: const Uuid().v5(Namespace.url.value, 'eworkout-2.3.1/$id/${file.path.split('/').last}'),
            contentType: kind.contentType,
            extension: kind.extension,
          ),
        ));
      }
    }
    return out;
  }

  static bool _uploadedName(String media, String name) =>
      _mediaUrls.allMatches(media).any((match) => match.group(0)!.split('/').last == name);

  static final _mediaUrls = RegExp(r'https?://[^"\\\s]+|eworkoutspace\.[^"\\\s]+');

  static Future<List<int>> _head(File file) async {
    final open = await file.open();
    try {
      return await open.read(16);
    } finally {
      await open.close();
    }
  }

  // ---------------------------------------------------------------------------------------------------------- El archivo viejo

  // Todo lo de esta cuenta subió: desde ahí corren los 90 días. Después se borra, si no queda nada de otra cuenta.
  Future<void> _finish(LegacyImportRow done) async {
    final uploadedAt = done.uploadedAt;
    if (uploadedAt == null) {
      final waiting = await (db.select(db.fileUploadTable)..where((row) => row.idUser.equals(done.idUser))).get();
      if (waiting.isNotEmpty || await db.outboxCount(done.idUser) > 0) return;
      await (db.update(
        db.legacyImportTable,
      )..where((row) => row.idUser.equals(done.idUser))).write(LegacyImportTableCompanion(uploadedAt: Value(_clock())));
      return;
    }
    if (_clock().difference(uploadedAt) < keepFor || !_tried.add(done.idUser)) return;
    final old = await source.read();
    if (old == null) return;
    final finished = {
      for (final row in await db.select(db.legacyImportTable).get())
        if (row.uploadedAt != null) row.idUser,
    };
    if (old.users.every((user) => finished.contains(user) || !_hasPending(old, user))) await source.delete();
  }

  static bool _hasPending(LegacySnapshot old, String idUser) {
    bool unsent(String type, LegacyRow row) =>
        row['createdBy'] == idUser && row['status'] != 0 && !_wasInCloud(row, old.queueOf(type, '${row['id']}'));
    // Un borrado sin subir no dice de quién es: cuenta para todos.
    return old.workouts.any((row) => unsent('workout', row)) ||
        old.horses.any((row) => unsent('horse', row)) ||
        old.queue.any(
          (item) => !item.synced && (item.removes || item.data['updatedBy'] == idUser || item.data['idUser'] == idUser),
        ) ||
        old.workouts.any((row) => legacyLocalFiles(row['media']).any((file) => file.uploadedBy == idUser));
  }
}

enum _Outcome { none, recovered, changed }

final legacyImporterProvider = Provider<LegacyImporter>(
  (ref) => LegacyImporter(
    db: ref.watch(appDatabaseProvider),
    horses: ref.watch(horsesRepositoryProvider),
    workouts: ref.watch(workoutsRepositoryProvider),
    files: ref.watch(fileUploadsProvider),
    source: ref.watch(legacySourceProvider),
  ),
);
