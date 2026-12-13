import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:eworkout/core/api/api_client.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/files/file_uploads.dart';
import 'package:eworkout/core/files/files_api.dart';
import 'package:eworkout/core/sync/outbox.dart';
import 'package:eworkout/features/horses/horse_models.dart';
import 'package:eworkout/features/horses/horses_repository.dart';
import 'package:eworkout/features/workouts/workouts_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/horses_fixtures.dart';
import '../support/workouts_fixtures.dart';

// La cola de archivos (360_ARCHIVOS_20261209): la foto del perfil y la del caballo, local primero. Se prueba contra el API y el
// bucket simulados: sube en tres pasos, sin red espera, reintentar reusa la misma clave, el caballo nuevo espera a existir en
// la nube, un 4xx la saca de la cola y nunca se pisan los cambios sin subir.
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

const _bucket = 'https://bucket.test/app/k/horse/uuid.jpg';

Map<String, Object> _permit({String ticket = 'ticket-1', String url = _bucket}) => {
  'ticket': ticket,
  'key': 'app/k/horse/uuid.jpg',
  'upload': {
    'method': 'PUT',
    'url': url,
    'headers': {'Content-Type': 'image/jpeg', 'x-amz-acl': 'private'},
    'expiresAt': '2026-12-09T16:15:00.000Z',
  },
};

Map<String, Object?> _horseWithPhoto({int version = 4, String key = 'app/k/horse/uuid.jpg'}) => {
  'horse': {
    ...horseJson(version: version),
    'media': [
      {'type': 'image', 'filename': key},
    ],
  },
  'access': accessJson(),
};

void main() {
  late AppDatabase db;
  late FakeApi api;
  late FakeApi bucket;
  late Directory documents;
  late FileUploads queue;
  late HorsesRepository horses;
  late WorkoutsRepository workouts;
  late FileUploadEngine engine;
  var wifi = true;
  Object? avatarMedia = 'sin cambio';
  var avatarRemoved = 0;
  var ids = 0;
  final now = DateTime.utc(2026, 12, 9, 16);

  setUp(() {
    db = AppDatabase.forTesting(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    api = FakeApi();
    bucket = FakeApi();
    documents = Directory.systemTemp.createTempSync('eworkout_files_');
    ids = 0;
    wifi = true;
    avatarMedia = 'sin cambio';
    avatarRemoved = 0;
    queue = FileUploads(db, documents: () async => documents, clock: () => now, newId: () => 'f${++ids}');
    horses = HorsesRepository(db, clock: () => now, newId: () => 'id-${++ids}');
    workouts = WorkoutsRepository(db, clock: () => now, newId: () => 'w-${++ids}', utcOffset: () => -360);
    engine = FileUploadEngine(
      queue: queue,
      api: FilesApi(ApiClient(dio: api.dio(), hooks: _Hooks()), bucket.dio()),
      horses: horses,
      workouts: workouts,
      onWifi: () async => wifi,
      avatarUploaded: (media) async => avatarMedia = media,
      avatarRemove: () async => avatarRemoved++,
    );
  });

  tearDown(() async {
    await db.close();
    if (documents.existsSync()) documents.deleteSync(recursive: true);
  });

  Future<List<FileUploadRow>> rows() => db.select(db.fileUploadTable).get();

  Map<String, dynamic> body(FakeApi from, String route, [int index = -1]) {
    final calls = from.calls(route);
    final call = index < 0 ? calls.last : calls[index];
    return jsonDecode(jsonEncode(call.data)) as Map<String, dynamic>;
  }

  final photo = Uint8List.fromList(List.filled(1200, 7));

  Future<void> seedHorse({int version = 3}) => horses.applyServer('u1', horseJson(version: version), accessJson());

  test('la foto del perfil sube en tres pasos, sale de la cola y su archivo se borra', () async {
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.avatar, target: 'u1', bytes: photo, hasServerPhoto: false);
    final file = File('${documents.path}/pendientes/f1.jpg');
    expect(file.existsSync(), isTrue);
    api.on('POST /files/uploads', [FakeReply(201, _permit())]);
    bucket.on('PUT $_bucket', [FakeReply(200, Uint8List(0))]);
    api.on('POST /files/uploads/complete', [
      const FakeReply(200, {
        'profileMedia': [
          {'type': 'image', 'filename': 'app/k/avatar/uuid.jpg'},
        ],
      }),
    ]);

    final report = await engine.flush('u1');

    expect(report.sent, 1);
    expect(body(api, 'POST /files/uploads'), {'purpose': 'avatar', 'contentType': 'image/jpeg', 'size': 1200});
    expect(bucket.calls('PUT $_bucket').single.headers['content-length'], 1200);
    expect(body(api, 'POST /files/uploads/complete'), {'ticket': 'ticket-1'});
    expect(avatarMedia, [
      {'type': 'image', 'filename': 'app/k/avatar/uuid.jpg'},
    ]);
    expect(await rows(), isEmpty);
    expect(file.existsSync(), isFalse);
  });

  test('sin red espera con su espera creciente; al volver la señal sale ya, y nada se pierde', () async {
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.avatar, target: 'u1', bytes: photo, hasServerPhoto: false);
    // Sin respuesta para `POST /files/uploads`: corte de red.
    final report = await engine.flush('u1');
    expect(report.stopped, isTrue);
    final waiting = (await rows()).single;
    expect(waiting.attempts, 1);
    expect(waiting.lastCode, SyncCodes.network);
    expect(waiting.nextAttemptAt?.isAtSameMomentAs(now.add(const Duration(seconds: 30))), isTrue);
    expect(File('${documents.path}/pendientes/f1.jpg').existsSync(), isTrue);
    expect(await queue.ready('u1'), isEmpty);

    await queue.retryNetwork('u1');
    expect(await queue.ready('u1'), hasLength(1));
  });

  test('reintentar reusa la misma clave: confirma con el pedido guardado y reenvía a la misma dirección', () async {
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.avatar, target: 'u1', bytes: photo, hasServerPhoto: false);
    api.on('POST /files/uploads', [FakeReply(201, _permit())]);
    // El bucket no responde: el pedido queda guardado.
    expect((await engine.flush('u1')).stopped, isTrue);
    expect(FilesApi.savedRequest((await rows()).single.ticket)?['ticket'], 'ticket-1');

    await queue.retryNetwork('u1');
    api.on('POST /files/uploads/complete', [
      FakeReply.error(400, 'VALIDATION_ERROR'),
      const FakeReply(200, {'profileMedia': <Object>[]}),
    ]);
    bucket.on('PUT $_bucket', [FakeReply(200, Uint8List(0))]);
    expect((await engine.flush('u1')).sent, 1);
    // Un solo pedido: la misma clave, sin duplicar.
    expect(api.calls('POST /files/uploads'), hasLength(1));
    expect(bucket.calls('PUT $_bucket'), hasLength(2));
    expect(await rows(), isEmpty);
  });

  test('el caballo nuevo: la foto espera a que exista en la nube y después sube con su idHorse', () async {
    final id = await horses.create('u1', const HorseDraft(name: 'Canela', gender: 'filly', color: 'Chestnut'));
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.horse, target: id, bytes: photo, hasServerPhoto: false);
    expect((await engine.flush('u1')).sent, 0);
    expect(api.requests, isEmpty);
    expect((await rows()).single.attempts, 0);

    // Ya subió el caballo (la sincronía): versión 1 y sin cambios pendientes.
    await horses.applyServer(
      'u1',
      {...horseJson(id: id, version: 1)},
      accessJson(),
      forceHorse: true,
      forceAccess: true,
    );
    api.on('POST /files/uploads', [FakeReply(201, _permit())]);
    bucket.on('PUT $_bucket', [FakeReply(200, Uint8List(0))]);
    api.on('POST /files/uploads/complete', [
      FakeReply(200, {
        'horse': {
          ...horseJson(id: id, version: 2),
          'media': [
            {'type': 'image', 'filename': 'app/k/horse/uuid.jpg'},
          ],
        },
        'access': accessJson(),
      }),
    ]);
    expect((await engine.flush('u1')).sent, 1);
    expect(body(api, 'POST /files/uploads'), {
      'purpose': 'horse',
      'contentType': 'image/jpeg',
      'size': 1200,
      'idHorse': id,
    });
    final horse = await horses.horseRow(id);
    expect(horse?.version, 2);
    expect(horse?.media, contains('app/k/horse/uuid.jpg'));
  });

  test('con cambios sin subir en el caballo, la foto solo cambia la foto: la versión y lo escrito quedan', () async {
    await seedHorse();
    await horses.update('u1', 'h1', const HorseDraft(name: 'Luna Nueva', gender: 'filly', color: 'Chestnut'));
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.horse, target: 'h1', bytes: photo, hasServerPhoto: false);
    api.on('POST /files/uploads', [FakeReply(201, _permit())]);
    bucket.on('PUT $_bucket', [FakeReply(200, Uint8List(0))]);
    api.on('POST /files/uploads/complete', [FakeReply(200, _horseWithPhoto())]);

    await engine.flush('u1');

    final horse = await horses.horseRow('h1');
    expect(horse?.name, 'Luna Nueva');
    expect(horse?.version, 3);
    expect(horse?.syncState, RowSync.pending);
    expect(horse?.media, contains('app/k/horse/uuid.jpg'));
  });

  test('quitar la foto del caballo: DELETE /horses/:id/photo, y la respuesta entra al teléfono', () async {
    await seedHorse();
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.horse, target: 'h1', hasServerPhoto: true);
    api.on('DELETE /horses/h1/photo', [
      FakeReply(200, {'horse': horseJson(version: 4), 'access': accessJson()}),
    ]);
    expect((await engine.flush('u1')).sent, 1);
    expect(api.calls('DELETE /horses/h1/photo'), hasLength(1));
    expect((await horses.horseRow('h1'))?.version, 4);
    expect(await rows(), isEmpty);
  });

  test('quitar tu foto espera la red y va por PATCH /me (la función de la sesión)', () async {
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.avatar, target: 'u1', hasServerPhoto: true);
    expect((await rows()).single.op, FileOp.remove);
    await engine.flush('u1');
    expect(avatarRemoved, 1);
    expect(await rows(), isEmpty);
  });

  test(
    'la última manda: otra foto reemplaza la que esperaba y borra su archivo; quitar una que nunca subió la olvida',
    () async {
      await queue.setPhoto(
        idUser: 'u1',
        purpose: FilePurpose.avatar,
        target: 'u1',
        bytes: photo,
        hasServerPhoto: false,
      );
      await queue.setPhoto(
        idUser: 'u1',
        purpose: FilePurpose.avatar,
        target: 'u1',
        bytes: photo,
        hasServerPhoto: false,
      );
      expect((await rows()).map((row) => row.id), ['f2']);
      expect(File('${documents.path}/pendientes/f1.jpg').existsSync(), isFalse);
      expect(File('${documents.path}/pendientes/f2.jpg').existsSync(), isTrue);

      await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.avatar, target: 'u1', hasServerPhoto: false);
      expect(await rows(), isEmpty);
      expect(File('${documents.path}/pendientes/f2.jpg').existsSync(), isFalse);
    },
  );

  test('un 403 (ya no puedes editar el caballo) la saca de la cola; un 401 la deja y para', () async {
    await seedHorse();
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.horse, target: 'h1', bytes: photo, hasServerPhoto: false);
    api.on('POST /files/uploads', [FakeReply.error(401, 'TOKEN_EXPIRED')]);
    expect((await engine.flush('u1')).stopped, isTrue);
    expect(await rows(), hasLength(1));

    api.on('POST /files/uploads', [FakeReply.error(403, 'FORBIDDEN')]);
    await engine.flush('u1');
    expect(await rows(), isEmpty);
  });

  test('lo de otra cuenta del teléfono nunca sube con esta sesión', () async {
    await queue.setPhoto(idUser: 'u2', purpose: FilePurpose.avatar, target: 'u2', bytes: photo, hasServerPhoto: false);
    await engine.flush('u1');
    expect(api.requests, isEmpty);
    expect(await rows(), hasLength(1));
  });

  test('más de 25 MB sin Wi-Fi espera, sin contar intento; con «Subir ahora» o con Wi-Fi, sale', () async {
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.avatar, target: 'u1', bytes: photo, hasServerPhoto: false);
    final big = (await rows()).single;
    expect(canAutoUpload(big.copyWith(size: bigFileBytes + 1), wifi: false), isFalse);
    expect(canAutoUpload(big.copyWith(size: bigFileBytes + 1, allowCellular: true), wifi: false), isTrue);
    expect(canAutoUpload(big.copyWith(size: bigFileBytes + 1), wifi: true), isTrue);
    expect(canAutoUpload(big, wifi: false), isTrue);
  });

  test('la vista: lo que espera manda sobre la foto del servidor; quitarla deja la vista sin foto', () async {
    const server = 'https://eworkoutspace.sfo3.digitaloceanspaces.com/a.jpg';
    expect(shownPhoto(server, null), server);
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.horse, target: 'h1', bytes: photo, hasServerPhoto: true);
    final pending = await queue.watchPhoto('u1', FilePurpose.horse, 'h1').first;
    expect(shownPhoto(server, pending), Uri.file('${documents.path}/pendientes/f1.jpg').toString());
    expect(pending?.tried, isFalse);
    await queue.setPhoto(idUser: 'u1', purpose: FilePurpose.horse, target: 'h1', hasServerPhoto: true);
    expect(shownPhoto(server, await queue.watchPhoto('u1', FilePurpose.horse, 'h1').first), '');
  });

  // ---------------------------------------------------------------------------------------------------- La galería del trabajo

  const videoKey = 'app/k/workout/uuid.mp4';
  const videoUrl = 'https://bucket.test/app/k/workout/uuid.mp4';

  Map<String, Object?> viewWithMedia(List<Map<String, Object?>> media, {int version = 4}) {
    final view = workoutView(version: version);
    return {
      ...view,
      'workout': {...(view['workout']! as Map<String, Object?>), 'media': media},
    };
  }

  Future<File> sourceFile(int bytes) async {
    final file = File('${documents.path}/fuente.mp4');
    await file.writeAsBytes(List.filled(bytes, 1));
    return file;
  }

  Future<FileUploadRow> addVideo({int bytes = 2000}) async => queue.addFile(
    idUser: 'u1',
    idWorkout: 'w1',
    source: await sourceFile(bytes),
    contentType: 'video/mp4',
    extension: 'mp4',
    audience: 'team',
  );

  test(
    'la galería: el video sube con su idWorkout, confirma con quién lo ve y el trabajo queda con su archivo',
    () async {
      await workouts.applyServer('u1', workoutView());
      final row = await addVideo();
      expect(File('${documents.path}/pendientes/${row.id}.mp4').lengthSync(), 2000);
      api.on('POST /files/uploads', [FakeReply(201, _permit(url: videoUrl))]);
      bucket.on('PUT $videoUrl', [FakeReply(200, Uint8List(0))]);
      api.on('POST /files/uploads/complete', [
        FakeReply(
          200,
          viewWithMedia([
            {'type': 'video', 'filename': videoKey, 'audience': 'team', 'uploadedBy': 'u1'},
          ]),
        ),
      ]);
      final progress = <double?>[];

      final report = await engine.flush('u1', onProgress: (_, value) => progress.add(value));

      expect(report.sent, 1);
      expect(body(api, 'POST /files/uploads'), {
        'purpose': 'workout',
        'contentType': 'video/mp4',
        'size': 2000,
        'idWorkout': 'w1',
      });
      expect(body(api, 'POST /files/uploads/complete'), {'ticket': 'ticket-1', 'audience': 'team'});
      expect(progress.first, 0);
      expect(progress.last, isNull);
      final local = await workouts.workoutRow('w1');
      expect(local?.version, 4);
      expect(local?.media, contains(videoKey));
      expect(await rows(), isEmpty);
      expect(File('${documents.path}/pendientes/${row.id}.mp4').existsSync(), isFalse);
    },
  );

  test(
    'la galería: el trabajo que todavía no sube espera; el que ya no está en el teléfono suelta su archivo',
    () async {
      await workouts.applyServer('u1', workoutView(version: 0));
      await addVideo();
      expect((await engine.flush('u1')).sent, 0);
      expect(api.requests, isEmpty);
      expect(await rows(), hasLength(1));

      // Entró otra cuenta y esta volvió: hasta bajar lo suyo no se sabe si el trabajo existe, y su archivo espera (13-Dic).
      await workouts.forget('w1');
      await engine.flush('u1');
      expect(await rows(), hasLength(1));
      expect(await queue.fileOf((await rows()).single), isNotNull);

      await db
          .into(db.syncStateTable)
          .insert(SyncStateTableCompanion.insert(idUser: 'u1', initialSyncCompleted: const Value(true)));
      await engine.flush('u1');
      expect(await rows(), isEmpty);
    },
  );

  test('el agendado de otro que acabo de cronometrar: el archivo espera a que suban los lapsos (12-Dic)', () async {
    await workouts.applyServer('u1', workoutView(createdBy: 'u9', isCalendar: 1, laps: const []));
    await workouts.execute('u1', 'w1', date: '2026-12-12T07:02:00', lapTotalsMs: const [12300]);
    await addVideo();
    expect((await engine.flush('u1')).sent, 0);
    expect(api.requests, isEmpty, reason: 'el servidor lo rechazaría: todavía es de quien lo agendó');
    expect(await rows(), hasLength(1));
  });

  test(
    'la galería: quitar lo que espera lo olvida sin red; quitar lo de la nube espera y llama al API con su clave',
    () async {
      await workouts.applyServer(
        'u1',
        viewWithMedia([
          {'type': 'video', 'filename': videoKey, 'audience': 'team', 'uploadedBy': 'u1'},
        ]),
      );
      final pending = await addVideo();
      await queue.removeWorkoutFile(idUser: 'u1', idWorkout: 'w1', pendingId: pending.id);
      expect(await rows(), isEmpty);
      expect(File('${documents.path}/pendientes/${pending.id}.mp4').existsSync(), isFalse);

      await queue.removeWorkoutFile(idUser: 'u1', idWorkout: 'w1', ref: videoKey);
      final waiting = await queue.watchWorkout('u1', 'w1').first;
      expect(waiting.single.removing, isTrue);
      api.on('DELETE /workouts/w1/files', [FakeReply(200, viewWithMedia(const [], version: 5))]);

      expect((await engine.flush('u1')).sent, 1);
      expect(api.calls('DELETE /workouts/w1/files').single.queryParameters, {'ref': videoKey});
      final local = await workouts.workoutRow('w1');
      expect(local?.version, 5);
      expect(local?.media, isNot(contains(videoKey)));
      expect(await rows(), isEmpty);
    },
  );

  test('la galería: más de 25 MB sin Wi-Fi espera; «Subir ahora» lo deja salir con datos', () async {
    await workouts.applyServer('u1', workoutView());
    final row = await addVideo(bytes: bigFileBytes + 1);
    wifi = false;
    expect((await engine.flush('u1')).sent, 0);
    expect(api.requests, isEmpty);
    expect((await rows()).single.attempts, 0);

    await queue.allowCellular(row.id);
    expect((await rows()).single.allowCellular, isTrue);
  });

  test('la nota de voz: lo grabado se mueve a la cola, y la confirmación lleva quién la ve y su momento', () async {
    await workouts.applyServer('u1', workoutView());
    final recording = File(await queue.newRecordingPath());
    expect(recording.path, contains('/grabando/'));
    await recording.writeAsBytes(List.filled(500, 2));
    await queue.addFile(
      idUser: 'u1',
      idWorkout: 'w1',
      source: recording,
      contentType: 'audio/mp4',
      extension: 'm4a',
      audience: 'public',
      moment: 'after',
      move: true,
    );
    expect(recording.existsSync(), isFalse);
    // Grabar la siguiente limpia lo que haya quedado de una grabación cortada.
    final orphan = File(await queue.newRecordingPath())..writeAsBytesSync([1]);
    await queue.newRecordingPath();
    expect(orphan.existsSync(), isFalse);

    const audioUrl = 'https://bucket.test/app/k/workout/nota.m4a';
    api.on('POST /files/uploads', [FakeReply(201, _permit(url: audioUrl))]);
    bucket.on('PUT $audioUrl', [FakeReply(200, Uint8List(0))]);
    api.on('POST /files/uploads/complete', [
      FakeReply(
        200,
        viewWithMedia([
          {'type': 'audio/mp4', 'filename': 'app/k/workout/nota.m4a', 'moment': 'after', 'audience': 'public'},
        ]),
      ),
    ]);
    expect((await engine.flush('u1')).sent, 1);
    expect(body(api, 'POST /files/uploads')['contentType'], 'audio/mp4');
    expect(body(api, 'POST /files/uploads/complete'), {'ticket': 'ticket-1', 'audience': 'public', 'moment': 'after'});
    expect(await rows(), isEmpty);
  });

  group('lo que ya subió en vivo (fase 7)', () {
    const live = (idLive: 'l1', key: 'app/k/live/foto.jpg');
    const route = 'POST /workouts/w1/files/from-live';

    Future<void> hold() async {
      File('${documents.path}/cronometro/foto.jpg')
        ..createSync(recursive: true)
        ..writeAsBytesSync(photo);
      await workouts.applyServer('u1', workoutView());
      await queue.queueChronoMedia(
        idUser: 'u1',
        idWorkouts: ['w1'],
        media: [(path: 'cronometro/foto.jpg', contentType: 'image/jpeg', cellular: false)],
        live: {'cronometro/foto.jpg': live},
      );
    }

    void normalUpload() {
      api.on('POST /files/uploads', [FakeReply(201, _permit())]);
      bucket.on('PUT $_bucket', [FakeReply(200, Uint8List(0))]);
      api.on('POST /files/uploads/complete', [FakeReply(200, workoutView(version: 4))]);
    }

    test('el servidor lo copia al trabajo, sin subirlo otra vez', () async {
      await hold();
      api.on(route, [FakeReply(200, workoutView(version: 4))]);
      final report = await engine.flush('u1');
      expect(report.sent, 1);
      expect(body(api, route), {'idLive': 'l1', 'key': 'app/k/live/foto.jpg', 'audience': 'public'});
      expect(api.calls('POST /files/uploads'), isEmpty);
      expect(await rows(), isEmpty);
    });

    test('si la copia ya no está en el servidor, sube el archivo como siempre', () async {
      await hold();
      api.on(route, [FakeReply.error(404, 'FILE_NOT_FOUND')]);
      normalUpload();
      expect((await engine.flush('u1')).sent, 1);
      expect(body(api, 'POST /files/uploads')['purpose'], 'workout');
      expect(bucket.calls('PUT $_bucket'), hasLength(1));
      expect(await rows(), isEmpty);
    });

    test('sin red espera en la cola, con su referencia y su archivo', () async {
      await hold();
      await engine.flush('u1');
      final row = (await rows()).single;
      expect(row.ref, isNotNull);
      expect(File('${documents.path}/${row.path}').existsSync(), isTrue);
    });
  });
}
