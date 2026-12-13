import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../features/horses/horses_repository.dart';
import '../../features/more/me_api.dart';
import '../../features/workouts/workouts_repository.dart';
import '../api/api_failure.dart';
import '../db/app_database.dart';
import '../network/connectivity_controller.dart';
import '../session/session_controller.dart';
import '../sync/outbox.dart';
import '../sync/sync_controller.dart';
import '../sync/sync_engine.dart';
import 'files_api.dart';

// La cola de archivos (360_ARCHIVOS_20261209; decisión del 9-Dic, punto 2): la foto del perfil, la del caballo y, con la
// galería, los archivos del trabajo. Local primero: lo elegido se copia a `Documents/pendientes/`, se ve al instante desde el
// teléfono y sube sola. Nunca se pierde por falta de red, por un 401 ni al cambiar de cuenta (cada fila lleva su dueño). Solo
// sale de la cola cuando subió, o cuando el API lo rechaza para siempre (un 4xx: el caballo ya no es tuyo, por ejemplo), como
// el 404 de eAuction.

abstract final class FilePurpose {
  static const avatar = 'avatar';
  static const horse = 'horse';
  static const workout = 'workout';
  // La transmisión en vivo (fase 7): no pasa por esta cola; la sube `live_broadcast.dart`.
  static const live = 'live';
}

// Un archivo que ya subió en vivo: de qué transmisión y con qué clave (09-EN_VIVO, 2.4).
typedef LiveFileRef = ({String idLive, String key});

abstract final class FileOp {
  static const upload = 'upload';
  static const remove = 'remove';
}

// La regla de eAuction (13-Nov): hasta 25 MB sube siempre; lo más grande, solo con Wi-Fi o si el usuario dijo «Subir ahora».
const bigFileBytes = 25 * 1024 * 1024;

bool canAutoUpload(FileUploadRow row, {required bool wifi}) => row.size <= bigFileBytes || wifi || row.allowCellular;

// Lo que espera de una foto (la del perfil o la del caballo): el archivo del teléfono, o quitarla.
@immutable
class PendingPhoto {
  const PendingPhoto({required this.id, required this.file, required this.tried});

  final String id;
  // La ruta completa en el teléfono; null si lo que espera es quitarla.
  final String? file;
  // Ya se intentó y no subió (sin señal, el servidor caído): «Sin subir».
  final bool tried;

  bool get removing => file == null;
}

// Lo que espera de la galería de un trabajo: un archivo por subir, o uno por quitar (`ref`).
@immutable
class PendingFile {
  const PendingFile({required this.row, required this.file});

  final FileUploadRow row;
  // La ruta completa en el teléfono; null si es quitar.
  final String? file;

  String get id => row.id;
  bool get removing => row.op == FileOp.remove;
  String get contentType => row.contentType ?? '';
  bool get tried => row.attempts > 0;
}

// La foto que se muestra: la que espera en el teléfono manda sobre la del servidor. Quitarla deja la vista sin foto.
String shownPhoto(String serverUrl, PendingPhoto? pending) {
  if (pending == null) return serverUrl;
  final file = pending.file;
  return file == null ? '' : Uri.file(file).toString();
}

typedef DocumentsDirectory = Future<Directory> Function();

// Un archivo ya copiado en `pendientes/` que todavía no está en la cola (lo que se recupera de la 2.3.1).
typedef StagedFile = ({String id, String path, String contentType, int size});

class FileUploads {
  FileUploads(this.db, {required this.documents, DateTime Function()? clock, String Function()? newId})
    : _clock = clock ?? DateTime.now,
      _newId = newId ?? const Uuid().v4;

  final AppDatabase db;
  final DocumentsDirectory documents;
  final DateTime Function() _clock;
  final String Function() _newId;

  static const folder = 'pendientes';
  // Donde graba la nota de voz mientras dura: al guardarla, pasa a `pendientes/`; si la app se cierra a medias, se limpia al
  // grabar la siguiente.
  static const recordingFolder = 'grabando';

  Future<String> _absolute(String relative) async => '${(await documents()).path}/$relative';

  Future<File?> fileOf(FileUploadRow row) async {
    final relative = row.path;
    if (relative == null) return null;
    final file = File(await _absolute(relative));
    return await file.exists() ? file : null;
  }

  // Una foto nueva (con [bytes]) o quitarla (sin ellos). Reemplaza lo que esperaba en ese destino: la última manda. Quitar una
  // foto que nunca subió solo la saca de la cola; si el servidor tiene una ([hasServerPhoto]), espera para quitarla allá.
  Future<void> setPhoto({
    required String idUser,
    required String purpose,
    required String target,
    Uint8List? bytes,
    String contentType = 'image/jpeg',
    required bool hasServerPhoto,
  }) async {
    final id = _newId();
    String? relative;
    if (bytes != null) {
      relative = '$folder/$id.jpg';
      final file = File(await _absolute(relative));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
    }
    final previous = await db.transaction(() async {
      final old = await _slot(idUser, purpose, target).get();
      await (db.delete(db.fileUploadTable)..where((row) => row.id.isIn([for (final row in old) row.id]))).go();
      if (bytes != null || hasServerPhoto) {
        await db
            .into(db.fileUploadTable)
            .insert(
              FileUploadTableCompanion.insert(
                id: id,
                idUser: idUser,
                purpose: purpose,
                target: target,
                op: bytes == null ? FileOp.remove : FileOp.upload,
                path: Value(relative),
                contentType: Value(bytes == null ? null : contentType),
                size: Value(bytes?.length ?? 0),
                createdAt: _clock(),
              ),
            );
      }
      return old;
    });
    for (final row in previous) {
      await _deleteFile(row);
    }
  }

  SimpleSelectStatement<$FileUploadTableTable, FileUploadRow> _slot(String idUser, String purpose, String target) =>
      db.select(db.fileUploadTable)
        ..where((row) => row.idUser.equals(idUser) & row.purpose.equals(purpose) & row.target.equals(target));

  Stream<PendingPhoto?> watchPhoto(String idUser, String purpose, String target) {
    final query = _slot(idUser, purpose, target)
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
      ..limit(1);
    return query.watchSingleOrNull().asyncMap((row) async {
      if (row == null) return null;
      final relative = row.path;
      return PendingPhoto(
        id: row.id,
        file: relative == null ? null : await _absolute(relative),
        tried: row.attempts > 0,
      );
    });
  }

  // Un archivo para la galería del trabajo: se copia a `pendientes/` (un video puede pesar cientos de MB: nunca se carga en
  // memoria). Devuelve la fila.
  Future<FileUploadRow> addFile({
    required String idUser,
    required String idWorkout,
    required File source,
    required String contentType,
    required String extension,
    required String audience,
    String? moment,
    bool move = false,
    // Ya subió en vivo: el servidor lo copia de ahí. Si no puede, sube este archivo como siempre.
    LiveFileRef? live,
  }) async {
    final id = _newId();
    final relative = '$folder/$id.$extension';
    final target = File(await _absolute(relative));
    await target.parent.create(recursive: true);
    // Lo grabado ya es de la app: se mueve. Lo elegido del teléfono se copia.
    if (move) {
      await source.rename(target.path);
    } else {
      await source.copy(target.path);
    }
    final size = await target.length();
    final row = FileUploadTableCompanion.insert(
      id: id,
      idUser: idUser,
      purpose: FilePurpose.workout,
      target: idWorkout,
      op: FileOp.upload,
      path: Value(relative),
      contentType: Value(contentType),
      size: Value(size),
      audience: Value(audience),
      moment: Value(moment),
      ref: Value(live == null ? null : jsonEncode({'idLive': live.idLive, 'key': live.key})),
      createdAt: _clock(),
    );
    await db.into(db.fileUploadTable).insert(row);
    return (db.select(db.fileUploadTable)..where((r) => r.id.equals(id))).getSingle();
  }

  // Copiar primero y anotar después: lo que se recupera de la 2.3.1 entra a la cola en una sola transacción con sus trabajos, y
  // un video no la puede detener. [id] lo da quien llama: repetir la copia cae en el mismo archivo.
  Future<StagedFile> stage(
    File source, {
    required String id,
    required String contentType,
    required String extension,
  }) async {
    final relative = '$folder/$id.$extension';
    final target = File(await _absolute(relative));
    await target.parent.create(recursive: true);
    await source.copy(target.path);
    return (id: id, path: relative, contentType: contentType, size: await target.length());
  }

  Future<void> queueStaged(
    StagedFile staged, {
    required String idUser,
    required String idWorkout,
    required String audience,
    String? moment,
  }) => db
      .into(db.fileUploadTable)
      .insert(
        FileUploadTableCompanion.insert(
          id: staged.id,
          idUser: idUser,
          purpose: FilePurpose.workout,
          target: idWorkout,
          op: FileOp.upload,
          path: Value(staged.path),
          contentType: Value(staged.contentType),
          size: Value(staged.size),
          audience: Value(audience),
          moment: Value(moment),
          createdAt: _clock(),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> dropStaged(StagedFile staged) async {
    final file = File(await _absolute(staged.path));
    if (await file.exists()) await file.delete();
  }

  // Dónde grabar una nota de voz nueva. Lo que quedó de una grabación cortada (la app se cerró) se borra antes.
  Future<String> newRecordingPath() async {
    final dir = Directory(await _absolute(recordingFolder));
    if (await dir.exists()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    return '${dir.path}/${_newId()}.m4a';
  }

  // Las notas de voz del cronómetro (fase 4) esperan aquí hasta que se guarda el trabajo: todavía no hay trabajo al que
  // ponerlas en la cola. El borrador guarda su ruta relativa (la carpeta de documentos cambia de ruta al actualizar en iOS).
  static const chronoFolder = 'cronometro';

  // Pasa la nota recién grabada a la espera del cronómetro. Devuelve su ruta relativa.
  Future<String> holdChronoNote(String recorded) => holdChronoFile(recorded, extension: 'm4a', move: true);

  // Un archivo del cronómetro a la espera (la nota, la foto de la cámara; fase 5): se mueve si ya es de la app, si no se copia.
  Future<String> holdChronoFile(String source, {required String extension, bool move = false}) async {
    final relative = '$chronoFolder/${_newId()}.$extension';
    final target = File(await _absolute(relative));
    await target.parent.create(recursive: true);
    if (move) {
      await File(source).rename(target.path);
    } else {
      await File(source).copy(target.path);
    }
    return relative;
  }

  // Un archivo de la espera, para subirlo en vivo sin sacarlo de ahí; null si ya no está.
  Future<File?> heldFile(String relative) async {
    final file = File(await _absolute(relative));
    return await file.exists() && await file.length() > 0 ? file : null;
  }

  // La carpeta de la espera, completa: el video de la cámara se graba directo ahí. [chronoRelative] da la ruta que se guarda.
  Future<Directory> chronoDirectory() async {
    final dir = Directory(await _absolute(chronoFolder));
    await dir.create(recursive: true);
    return dir;
  }

  String chronoRelative(String fileName) => '$chronoFolder/$fileName';

  // Al guardar (fase 5): cada foto y video del cronómetro va a la cola de cada trabajo de la sesión, públicos como en la
  // 2.3.1 (inventario 02: fotos y videos `public`). Después se borran de la espera.
  Future<int> queueChronoMedia({
    required String idUser,
    required List<String> idWorkouts,
    required List<({String path, String contentType, bool cellular})> media,
    Map<String, LiveFileRef> live = const {},
  }) async {
    var queued = 0;
    for (final item in media) {
      final held = File(await _absolute(item.path));
      if (!await held.exists() || await held.length() == 0) continue;
      final extension = item.path.substring(item.path.lastIndexOf('.') + 1);
      for (final idWorkout in idWorkouts) {
        final row = await addFile(
          idUser: idUser,
          idWorkout: idWorkout,
          source: held,
          contentType: item.contentType,
          extension: extension,
          audience: 'public',
          live: live[item.path],
        );
        // El video grande que se aprobó subir con datos («Subir ahora» al terminar de grabar).
        if (item.cellular) await allowCellular(row.id);
      }
      await held.delete();
      queued++;
    }
    return queued;
  }

  // Al guardar: cada nota va a la cola de cada trabajo de la sesión, como «durante» (la 2.3.1 las guardaba como `team`; el
  // API 2.0 hace esa equivalencia). Después se borran de la espera. Lo que ya no está en el teléfono se salta.
  Future<int> queueChronoNotes({
    required String idUser,
    required List<String> idWorkouts,
    required List<String> notes,
    Map<String, LiveFileRef> live = const {},
  }) async {
    var queued = 0;
    for (final relative in notes) {
      final held = File(await _absolute(relative));
      if (!await held.exists() || await held.length() == 0) continue;
      for (final idWorkout in idWorkouts) {
        await addFile(
          idUser: idUser,
          idWorkout: idWorkout,
          source: held,
          contentType: 'audio/mp4',
          extension: 'm4a',
          audience: 'team',
          moment: 'during',
          live: live[relative],
        );
      }
      await held.delete();
      queued++;
    }
    return queued;
  }

  // Descartar el trabajo: sus notas, fotos y videos se borran.
  Future<void> dropChronoFiles(List<String> files) async {
    for (final relative in files) {
      final held = File(await _absolute(relative));
      if (await held.exists()) await held.delete();
    }
  }

  // Quitar un archivo del trabajo: lo que espera se olvida con su archivo; lo que ya está en la nube espera la red para
  // quitarse allá (`ref`: su clave o su URL).
  Future<void> removeWorkoutFile({
    required String idUser,
    required String idWorkout,
    String? pendingId,
    String? ref,
  }) async {
    if (pendingId != null) {
      final row = await (db.select(db.fileUploadTable)..where((r) => r.id.equals(pendingId))).getSingleOrNull();
      if (row != null) await finish(row);
      return;
    }
    if (ref == null || ref.isEmpty) return;
    await db
        .into(db.fileUploadTable)
        .insert(
          FileUploadTableCompanion.insert(
            id: _newId(),
            idUser: idUser,
            purpose: FilePurpose.workout,
            target: idWorkout,
            op: FileOp.remove,
            ref: Value(ref),
            createdAt: _clock(),
          ),
        );
  }

  // «Subir ahora»: el archivo grande sale con datos móviles.
  Future<void> allowCellular(String id) => (db.update(db.fileUploadTable)..where((row) => row.id.equals(id))).write(
    const FileUploadTableCompanion(allowCellular: Value(true), nextAttemptAt: Value(null)),
  );

  // Lo que espera de un trabajo, con la ruta completa de cada archivo.
  Stream<List<PendingFile>> watchWorkout(String idUser, String idWorkout) {
    final query = db.select(db.fileUploadTable)
      ..where(
        (row) => row.idUser.equals(idUser) & row.purpose.equals(FilePurpose.workout) & row.target.equals(idWorkout),
      )
      ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]);
    return query.watch().asyncMap(
      (rows) async => [
        for (final row in rows) PendingFile(row: row, file: row.path == null ? null : await _absolute(row.path!)),
      ],
    );
  }

  // ¿La cuenta ya bajó todo lo suyo? Si en medio entró otra, sus trabajos salieron del teléfono y vuelven con la próxima bajada: que
  // ahora no estén no quiere decir que los borraran. Lo que espera por ellos, espera (13-Dic: la foto se perdía).
  Future<bool> downloaded(String idUser) async =>
      (await (db.select(
        db.syncStateTable,
      )..where((row) => row.idUser.equals(idUser))).getSingleOrNull())?.initialSyncCompleted ??
      false;

  // Lo que puede salir ya, primero lo más viejo.
  Future<List<FileUploadRow>> ready(String idUser) {
    final now = _clock();
    return (db.select(db.fileUploadTable)
          ..where(
            (row) =>
                row.idUser.equals(idUser) & (row.nextAttemptAt.isNull() | row.nextAttemptAt.isSmallerOrEqualValue(now)),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .get();
  }

  Future<DateTime?> nextAttempt(String idUser) async {
    final row =
        await (db.select(db.fileUploadTable)
              ..where((row) => row.idUser.equals(idUser) & row.nextAttemptAt.isNotNull())
              ..orderBy([(row) => OrderingTerm.asc(row.nextAttemptAt)])
              ..limit(1))
            .getSingleOrNull();
    return row?.nextAttemptAt;
  }

  Future<void> saveTicket(String id, String ticket) => (db.update(
    db.fileUploadTable,
  )..where((row) => row.id.equals(id))).write(FileUploadTableCompanion(ticket: Value(ticket)));

  // La copia en vivo no sirvió: desde ahora es una subida normal.
  Future<void> forgetLive(String id) => (db.update(
    db.fileUploadTable,
  )..where((row) => row.id.equals(id))).write(const FileUploadTableCompanion(ref: Value(null)));

  // Espera creciente, la misma de la cola de salida.
  Future<void> backoff(String id, String code) async {
    final current = await (db.select(db.fileUploadTable)..where((row) => row.id.equals(id))).getSingleOrNull();
    if (current == null) return;
    final attempts = current.attempts + 1;
    await (db.update(db.fileUploadTable)..where((row) => row.id.equals(id))).write(
      FileUploadTableCompanion(
        attempts: Value(attempts),
        nextAttemptAt: Value(_clock().add(backoffFor(attempts))),
        lastCode: Value(code),
      ),
    );
  }

  // Volvió la red: lo que esperaba por ella sale ya.
  Future<void> retryNetwork(String idUser) =>
      (db.update(db.fileUploadTable)
            ..where((row) => row.idUser.equals(idUser) & row.lastCode.equals(SyncCodes.network)))
          .write(const FileUploadTableCompanion(nextAttemptAt: Value(null)));

  // Subió (o el API lo rechazó para siempre): sale de la cola y su archivo del teléfono.
  Future<void> finish(FileUploadRow row) async {
    await (db.delete(db.fileUploadTable)..where((r) => r.id.equals(row.id))).go();
    await _deleteFile(row);
  }

  // La cuenta se borró: todo lo que esperaba, con sus archivos. Aquí un archivo que no se deja borrar sí es un fallo: su fila se
  // queda, para intentarlo en el próximo arranque.
  Future<void> forgetAccount(String idUser) async {
    final rows = await (db.select(db.fileUploadTable)..where((row) => row.idUser.equals(idUser))).get();
    for (final row in rows) {
      final file = await fileOf(row);
      if (file != null) await file.delete();
      await (db.delete(db.fileUploadTable)..where((r) => r.id.equals(row.id))).go();
    }
  }

  // Lo que quedó de una grabación a medias.
  Future<void> forgetRecording() async {
    final dir = Directory(await _absolute(recordingFolder));
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  Future<void> _deleteFile(FileUploadRow row) async {
    try {
      final file = await fileOf(row);
      if (file != null) await file.delete();
    } catch (error) {
      debugPrint('FileUploads.deleteFile => $error');
    }
  }
}

class FlushReport {
  const FlushReport({this.sent = 0, this.stopped = false});

  final int sent;
  // Sin red, 401 o 426: no se sigue.
  final bool stopped;
}

// Sube lo que espera, uno por uno. No sabe de pantallas: cada destino aplica su respuesta con su función.
class FileUploadEngine {
  FileUploadEngine({
    required this.queue,
    required this.api,
    required this.horses,
    required this.workouts,
    required this.onWifi,
    required this.avatarUploaded,
    required this.avatarRemove,
  });

  final FileUploads queue;
  final FilesApi api;
  final HorsesRepository horses;
  final WorkoutsRepository workouts;
  final Future<bool> Function() onWifi;
  // La foto del perfil subió: el `profileMedia` nuevo, para la sesión.
  final Future<void> Function(Object? profileMedia) avatarUploaded;
  // Quitar la foto del perfil (`PUT /me`).
  final Future<void> Function() avatarRemove;

  static const _stopCodes = {
    ApiFailure.unauthorized,
    ApiFailure.tokenExpired,
    ApiFailure.sessionKicked,
    ApiFailure.invalidRefreshToken,
    ApiFailure.updateRequired,
    ApiFailure.accountDisabled,
  };

  // [onProgress]: la fila que sube y su avance (0 a 1); null cuando terminó, bien o mal.
  Future<FlushReport> flush(String idUser, {void Function(String id, double? progress)? onProgress}) async {
    var sent = 0;
    for (final row in await queue.ready(idUser)) {
      if (row.purpose == FilePurpose.workout) {
        final workout = await workouts.workoutRow(row.target);
        // El trabajo ya no está en el teléfono (lo borraron, o ya no lo ves): no tiene a dónde ir.
        if (workout == null) {
          if (!await queue.downloaded(idUser)) continue;
          await queue.finish(row);
          continue;
        }
        // Un trabajo que todavía no sube: el archivo espera a que exista en la nube.
        if (workout.version == 0) continue;
        // Un agendado recién cronometrado: hasta que suban sus lapsos, para el servidor es de quien lo agendó y rechazaría el archivo.
        if (decodeDirty(workout.dirtyFields).contains(WorkoutsRepository.lapsField)) continue;
      }
      if (row.purpose == FilePurpose.horse) {
        final horse = await horses.horseRow(row.target);
        // El caballo ya no está en el teléfono (te lo quitaron o lo borraron): no tiene a dónde ir.
        if (horse == null) {
          if (!await queue.downloaded(idUser)) continue;
          await queue.finish(row);
          continue;
        }
        // Un caballo nuevo que todavía no sube: la foto espera a que exista en la nube.
        if (horse.version == 0) continue;
      }
      onProgress?.call(row.id, 0);
      try {
        await _send(idUser, row, (value) => onProgress?.call(row.id, value));
        await queue.finish(row);
        sent++;
      } on _Skip {
        // Espera el Wi-Fi: no cuenta como intento.
      } on ApiFailure catch (failure) {
        if (SyncEngine.isNetwork(failure)) {
          await queue.backoff(row.id, SyncCodes.network);
          return FlushReport(sent: sent, stopped: true);
        }
        if (failure.status == 401 || failure.status == 426 || _stopCodes.contains(failure.code)) {
          return FlushReport(sent: sent, stopped: true);
        }
        // 400, 403, 404, 409 o 422: el API no lo va a aceptar nunca. Sale de la cola; la causa queda en la consola.
        debugPrint('FileUploadEngine ${row.purpose}/${row.target} => rechazado: ${failure.status} ${failure.code}');
        await queue.finish(row);
      } catch (error) {
        // Un fallo del teléfono: espera, nunca se pierde nada.
        debugPrint('FileUploadEngine ${row.purpose}/${row.target} => $error');
        await queue.backoff(row.id, 'UNKNOWN');
      } finally {
        onProgress?.call(row.id, null);
      }
    }
    return FlushReport(sent: sent);
  }

  Future<void> _send(String idUser, FileUploadRow row, void Function(double progress) onProgress) async {
    if (row.op == FileOp.remove) {
      if (row.purpose == FilePurpose.avatar) return avatarRemove();
      if (row.purpose == FilePurpose.workout) {
        return workouts.applyMedia(idUser, await api.removeWorkoutFile(row.target, row.ref ?? ''));
      }
      return horses.applyPhoto(idUser, await api.removeHorsePhoto(row.target));
    }
    if (row.purpose == FilePurpose.workout && await _fromLive(idUser, row)) return;
    final file = await queue.fileOf(row);
    // El archivo ya no está en el teléfono: no hay nada que subir.
    if (file == null) throw const ApiFailure(FailureKind.api, status: 404, code: 'FILE_MISSING');
    if (!canAutoUpload(row, wifi: await onWifi())) throw const _Skip();
    final done = await api.upload(
      body: {
        'purpose': row.purpose,
        'contentType': row.contentType ?? 'image/jpeg',
        'size': row.size,
        if (row.purpose == FilePurpose.horse) 'idHorse': row.target,
        if (row.purpose == FilePurpose.workout) 'idWorkout': row.target,
      },
      size: row.size,
      open: file.openRead,
      saved: row.ticket,
      onRequest: (request) => queue.saveTicket(row.id, request),
      complete: {'audience': ?row.audience, 'moment': ?row.moment},
      onProgress: onProgress,
    );
    if (row.purpose == FilePurpose.avatar) return avatarUploaded(done['profileMedia']);
    if (row.purpose == FilePurpose.workout) return workouts.applyMedia(idUser, done);
    await horses.applyPhoto(idUser, done);
  }

  // Lo que ya subió en vivo se copia en el servidor (09-EN_VIVO, 2.4). Si la transmisión se descartó o el archivo ya no está ahí,
  // devuelve false y sube como siempre. Sin red, el error sigue de largo y la fila espera.
  Future<bool> _fromLive(String idUser, FileUploadRow row) async {
    final ref = row.ref;
    if (ref == null || ref.isEmpty) return false;
    try {
      final live = jsonDecode(ref) as Map<String, dynamic>;
      final body = {
        'idLive': '${live['idLive']}',
        'key': '${live['key']}',
        'audience': ?row.audience,
        'moment': ?row.moment,
      };
      await workouts.applyMedia(idUser, await api.attachFromLive(row.target, body));
      return true;
    } on ApiFailure catch (failure) {
      if (!const {'FILE_NOT_FOUND', 'LIVE_NOT_FOUND', 'LIVE_ENDED'}.contains(failure.code)) rethrow;
      debugPrint('FileUploadEngine.fromLive => ${failure.code}: sube como siempre');
      await queue.forgetLive(row.id);
      return false;
    }
  }
}

class _Skip implements Exception {
  const _Skip();
}

// ------------------------------------------------------------------------------------------------------------- Proveedores

final documentsDirectoryProvider = Provider<DocumentsDirectory>((ref) => getApplicationDocumentsDirectory);

final fileUploadsProvider = Provider<FileUploads>(
  (ref) => FileUploads(ref.watch(appDatabaseProvider), documents: ref.watch(documentsDirectoryProvider)),
);

// Lo que espera de una foto: (destino, a qué va). Para la del perfil, el destino es `avatar` y el id de la cuenta.
final pendingPhotoProvider = StreamProvider.family<PendingPhoto?, (String, String)>((ref, slot) {
  final idUser = ref.watch(sessionProvider.select((session) => session.user?.id));
  if (idUser == null) return Stream.value(null);
  return ref.watch(fileUploadsProvider).watchPhoto(idUser, slot.$1, slot.$2);
});

// Cuándo sube (como la sincronía): al entrar, al terminar cada vuelta de la sincronía (un caballo nuevo ya está arriba), al
// volver la señal, al volver a la app, al elegir una foto y, si algo quedó esperando, a la hora de su próximo intento. Una
// sola vuelta a la vez. El estado son las filas que suben en este momento, con su avance: «Subiendo…» y el anillo.
class FileUploadController extends Notifier<Map<String, double>> {
  Future<void>? _running;
  bool _again = false;
  Timer? _retry;

  @override
  Map<String, double> build() {
    ref.listen<SessionStatus>(sessionProvider.select((session) => session.status), (previous, next) {
      if (next == SessionStatus.signedIn && previous != SessionStatus.signedIn) kick();
    });
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (NetworkStatus.recovered(previous, next)) unawaited(_recovered());
    });
    ref.listen<SyncStatus>(syncControllerProvider, (previous, next) {
      if ((previous?.running ?? false) && !next.running) kick();
    });
    final lifecycle = AppLifecycleListener(onResume: kick);
    // Llegó el Wi-Fi: los archivos grandes que lo esperaban salen.
    final wifi = ref
        .read(networkProbeProvider)
        .wifiChanges()
        .listen(
          (on) => on ? kick() : null,
          onError: (Object error) => debugPrint('FileUploadController.wifi => $error'),
        );
    ref.onDispose(() {
      _retry?.cancel();
      lifecycle.dispose();
      wifi.cancel();
    });
    if (ref.read(sessionProvider).isSignedIn) scheduleMicrotask(kick);
    return const {};
  }

  FileUploadEngine get _engine {
    final session = ref.read(sessionProvider.notifier);
    return FileUploadEngine(
      queue: ref.read(fileUploadsProvider),
      api: ref.read(filesApiProvider),
      horses: ref.read(horsesRepositoryProvider),
      workouts: ref.read(workoutsRepositoryProvider),
      onWifi: ref.read(networkProbeProvider).onWifi,
      avatarUploaded: (media) async {
        final user = ref.read(sessionProvider).user;
        if (user != null) await session.updateUser(user.copyWith(profileMedia: media));
      },
      avatarRemove: () async => session.updateUser(await ref.read(meApiProvider).updateProfile({'profileMedia': null})),
    );
  }

  Future<void> _recovered() async {
    final idUser = ref.read(sessionProvider).user?.id;
    if (idUser == null) return;
    await ref.read(fileUploadsProvider).retryNetwork(idUser);
    kick();
  }

  void kick() => unawaited(flush());

  // «Subir ahora» en un archivo grande sin Wi-Fi.
  Future<void> uploadNow(String id) async {
    await ref.read(fileUploadsProvider).allowCellular(id);
    kick();
  }

  Future<void> flush() {
    if (_running != null) _again = true;
    return _running ??= _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      if (!ref.mounted) return;
      final session = ref.read(sessionProvider);
      final idUser = session.user?.id;
      if (!session.isSignedIn || idUser == null) return;
      try {
        await _engine.flush(
          idUser,
          onProgress: (id, progress) {
            if (!ref.mounted) return;
            state = progress == null ? ({...state}..remove(id)) : {...state, id: progress};
          },
        );
      } catch (error) {
        debugPrint('FileUploadController.flush => $error');
      }
      await _scheduleRetry(idUser);
    } while (_again && ref.mounted);
  }

  Future<void> _scheduleRetry(String idUser) async {
    _retry?.cancel();
    if (!ref.mounted) return;
    final next = await ref.read(fileUploadsProvider).nextAttempt(idUser);
    if (next == null || !ref.mounted) return;
    final wait = next.difference(DateTime.now());
    _retry = Timer(wait.isNegative ? Duration.zero : wait, kick);
  }
}

final fileUploadControllerProvider = NotifierProvider<FileUploadController, Map<String, double>>(
  FileUploadController.new,
);

// Lo que espera de la galería de un trabajo.
final pendingWorkoutFilesProvider = StreamProvider.family<List<PendingFile>, String>((ref, idWorkout) {
  final idUser = ref.watch(sessionProvider.select((session) => session.user?.id));
  if (idUser == null) return Stream.value(const []);
  return ref.watch(fileUploadsProvider).watchWorkout(idUser, idWorkout);
});

// Si hay Wi-Fi ahora: los archivos grandes lo esperan (cuadro 7).
final onWifiProvider = StreamProvider<bool>((ref) async* {
  final probe = ref.watch(networkProbeProvider);
  yield await probe.onWifi();
  yield* probe.wifiChanges();
});
