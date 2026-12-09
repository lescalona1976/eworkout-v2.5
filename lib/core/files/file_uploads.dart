import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../features/horses/horses_repository.dart';
import '../../features/more/me_api.dart';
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
}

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

// La foto que se muestra: la que espera en el teléfono manda sobre la del servidor. Quitarla deja la vista sin foto.
String shownPhoto(String serverUrl, PendingPhoto? pending) {
  if (pending == null) return serverUrl;
  final file = pending.file;
  return file == null ? '' : Uri.file(file).toString();
}

typedef DocumentsDirectory = Future<Directory> Function();

class FileUploads {
  FileUploads(this.db, {required this.documents, DateTime Function()? clock, String Function()? newId})
    : _clock = clock ?? DateTime.now,
      _newId = newId ?? const Uuid().v4;

  final AppDatabase db;
  final DocumentsDirectory documents;
  final DateTime Function() _clock;
  final String Function() _newId;

  static const folder = 'pendientes';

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
    required this.onWifi,
    required this.avatarUploaded,
    required this.avatarRemove,
  });

  final FileUploads queue;
  final FilesApi api;
  final HorsesRepository horses;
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

  Future<FlushReport> flush(String idUser, {void Function(String id, bool busy)? onBusy}) async {
    var sent = 0;
    for (final row in await queue.ready(idUser)) {
      // La galería del trabajo llega con su paso.
      if (row.purpose == FilePurpose.workout) continue;
      if (row.purpose == FilePurpose.horse) {
        final horse = await horses.horseRow(row.target);
        // El caballo ya no está en el teléfono (te lo quitaron o lo borraron): no tiene a dónde ir.
        if (horse == null) {
          await queue.finish(row);
          continue;
        }
        // Un caballo nuevo que todavía no sube: la foto espera a que exista en la nube.
        if (horse.version == 0) continue;
      }
      onBusy?.call(row.id, true);
      try {
        await _send(idUser, row);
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
        onBusy?.call(row.id, false);
      }
    }
    return FlushReport(sent: sent);
  }

  Future<void> _send(String idUser, FileUploadRow row) async {
    if (row.op == FileOp.remove) {
      if (row.purpose == FilePurpose.avatar) return avatarRemove();
      return horses.applyPhoto(idUser, await api.removeHorsePhoto(row.target));
    }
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
      },
      size: row.size,
      open: file.openRead,
      saved: row.ticket,
      onRequest: (request) => queue.saveTicket(row.id, request),
    );
    if (row.purpose == FilePurpose.avatar) return avatarUploaded(done['profileMedia']);
    await horses.applyPhoto(idUser, done);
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
// sola vuelta a la vez. El estado son las filas que suben en este momento: «Subiendo…».
class FileUploadController extends Notifier<Set<String>> {
  Future<void>? _running;
  bool _again = false;
  Timer? _retry;

  @override
  Set<String> build() {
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
    ref.onDispose(() {
      _retry?.cancel();
      lifecycle.dispose();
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
          onBusy: (id, busy) {
            if (ref.mounted) state = busy ? {...state, id} : ({...state}..remove(id));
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

final fileUploadControllerProvider = NotifierProvider<FileUploadController, Set<String>>(FileUploadController.new);
