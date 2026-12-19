import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/files/file_uploads.dart';
import 'package:eworkout/core/sync/outbox.dart';
import 'package:eworkout/features/horses/horses_repository.dart';
import 'package:eworkout/features/legacy/legacy_database.dart';
import 'package:eworkout/features/legacy/legacy_import.dart';
import 'package:eworkout/features/legacy/legacy_values.dart';
import 'package:eworkout/features/workouts/workout_models.dart';
import 'package:eworkout/features/workouts/workouts_repository.dart';
import 'package:eworkout/features/workouts/workouts_sync.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/legacy_v231_db.dart';
import '../../support/workouts_fixtures.dart';

// Lo que la 2.3.1 dejó sin subir (360_DATOS_231_20261212, § 2): un caso por cada fila de la tabla, sobre una base v13 de verdad.

const w1 = '11111111-1111-4111-8111-111111111111';
const w2 = '22222222-2222-4222-8222-222222222222';
const h1 = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const h2 = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0, 0, 0, 0, 0];

void main() {
  late LegacyPhone phone;
  late AppDatabase db;
  late HorsesRepository horses;
  late WorkoutsRepository workouts;
  late FileUploads files;
  late Directory documents;
  var now = DateTime(2026, 12, 13, 10);

  LegacyImporter importer() =>
      LegacyImporter(db: db, horses: horses, workouts: workouts, files: files, source: phone.source, clock: () => now);

  setUp(() {
    now = DateTime(2026, 12, 13, 10);
    phone = LegacyPhone()..user('u1');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    horses = HorsesRepository(db, clock: () => now);
    workouts = WorkoutsRepository(db, clock: () => now, utcOffset: () => -360);
    documents = Directory.systemTemp.createTempSync('eworkout_25_');
    files = FileUploads(db, documents: () async => documents, clock: () => now);
  });

  tearDown(() async {
    await db.close();
    phone.dispose();
    documents.deleteSync(recursive: true);
  });

  Future<List<OutboxRow>> outbox() => db.select(db.outboxTable).get();
  Future<List<FileUploadRow>> uploads() => db.select(db.fileUploadTable).get();

  // Lo que ya bajó de la nube.
  Future<void> cloudHorse({String id = h1, String updatedAt = '2026-11-01T12:00:00.000Z'}) => horses.applyServer(
    'u1',
    {
      'id': id,
      'name': 'Relámpago',
      'gender': 'mare',
      'color': 'CH',
      'sire': 'Trueno',
      'status': 1,
      'createdBy': 'u1',
      'version': 2,
      'updatedAt': updatedAt,
    },
    {'id': 'a-$id', 'accessType': 'Owner', 'isNew': 0, 'isFavorite': 0, 'version': 1},
  );

  Future<void> cloudWorkout({
    String id = w1,
    String? horse = h1,
    String by = 'u1',
    List<Map<String, Object?>> laps = sampleLaps,
    int isCalendar = 0,
    String comments = '',
    String updatedAt = '2026-11-20T10:00:00.000Z',
    List<Object> media = const [],
  }) {
    final view = workoutView(
      id: id,
      idHorse: horse,
      createdBy: by,
      laps: laps,
      isCalendar: isCalendar,
      comments: comments,
    );
    (view['workout']! as Map)
      ..['updatedAt'] = updatedAt
      ..['media'] = media;
    return workouts.applyServer('u1', jsonDecode(jsonEncode(view)) as Map<String, dynamic>);
  }

  group('lo que falta en la nube', () {
    test('un trabajo mío que nunca subió se recupera con su id, sus lapsos en orden y sus datos como los pide el API', () async {
      final row = phone.workout(w1, more: {'customColor': '4294198070', 'comments': 'Muy bien', 'sessionId': 'x'});
      // Repetido y desordenado, como los dejaba la bajada vieja.
      phone
        ..laps(w1, ['00:00:24.40', '00:00:12.30'])
        ..db.execute(
          "INSERT INTO workouttime_local (id, idWorkout, lap, time, total) VALUES ('r', '$w1', 'Lap nº 01', '00:00:12.30', '00:00:12.30')",
        )
        ..queue('workout', w1, 'CREATE', row);
      final result = await importer().run('u1');
      expect(result!.workouts, 1);

      final saved = (await workouts.workoutRow(w1))!;
      expect(decodeLaps(saved.laps).map((lap) => lap.totalMs), [12300, 24400]);
      final body = WorkoutSyncHandler.bodyFor(saved, decodeDirty(saved.dirtyFields));
      expect(body['baseVersion'], 0);
      expect(body['laps'], [12.3, 24.4]);
      expect(body['date'], '2026-11-20T06:42:10');
      expect(body['surface'], 'Artificial');
      expect(body['workoutType'], 'Breezing');
      expect(body['distance'], '02 Furlongs Plus');
      expect(body['comments'], 'Muy bien');
      // Ni zona inventada, ni sesión rara, ni caballo.
      expect(body.keys, isNot(containsAll(['utcOffset'])));
      expect(body.keys, isNot(contains('sessionId')));
      expect(body.keys, isNot(contains('idHorse')));
      expect((await outbox()).single.entityId, w1);
    });

    test('también si la cola vieja no lo tiene, y un agendado sigue agendado', () async {
      phone.workout(w1, more: {'isCalendar': 1, 'date': '2026-12-20 06:00:00.000'});
      expect((await importer().run('u1'))!.workouts, 1);
      final saved = (await workouts.workoutRow(w1))!;
      expect(saved.isCalendar, isTrue);
      expect(saved.laps, '[]');
    });

    test('uno sin lapsos ni marca de agendado se guarda, pero no se cuenta: no se ve en la app', () async {
      phone.workout(w1);
      final result = (await importer().run('u1'))!;
      expect((result.workouts, result.changes), (0, 1));
      expect(await outbox(), hasLength(1));
    });

    test('un caballo mío que nunca subió, con su trabajo', () async {
      phone
        ..horse(h1)
        ..workout(w1, horse: h1)
        ..laps(w1, ['00:00:12.30']);
      final result = (await importer().run('u1'))!;
      expect((result.horses, result.workouts), (1, 1));
      final horse = (await horses.horseRow(h1))!;
      expect((horse.gender, horse.dob, horse.weight), ('mare', '2022-03-14', 450.0));
      expect((await horses.accessRow('u1', h1))!.accessType, 'Owner');
      expect((await workouts.workoutRow(w1))!.idHorse, h1);
    });

    test('lo que ya había subido y no está, lo borraron: no vuelve', () async {
      final row = phone.workout(w1);
      phone.queue('workout', w1, 'CREATE', row, synced: true);
      // Este lo trajo la bajada.
      phone.workout(w2, syncStatus: 1);
      phone.horse(h1, syncStatus: 1);
      expect(await importer().run('u1'), isNull);
      expect(await outbox(), isEmpty);
    });

    test('el de otra persona nunca sube como mío, ni el que borré, ni los lapsos sueltos', () async {
      final theirs = phone.workout(w1, by: 'u9');
      phone.queue('workout', w1, 'CREATE', theirs);
      final mine = phone.workout(w2);
      phone
        ..queue('workout', w2, 'CREATE', mine)
        ..queue('workout', w2, 'DELETE', {'id': w2})
        ..laps('33333333-3333-4333-8333-333333333333', ['00:00:12.30']);
      expect(await importer().run('u1'), isNull);
      expect(await outbox(), isEmpty);
    });

    test('los de la cuenta que entró, no los de otra: esa los recupera cuando entre', () async {
      phone
        ..user('u2')
        ..workout(w1)
        ..laps(w1, ['00:00:12.30'])
        ..workout(w2, by: 'u2')
        ..laps(w2, ['00:00:12.30']);
      expect((await importer().run('u1'))!.workouts, 1);
      expect(await workouts.workoutRow(w2), isNull);
      expect((await importer().run('u2'))!.workouts, 1);
      expect((await db.outboxFor(WorkoutEntity.workout, w2, 'u2')), isNotNull);
    });
  });

  group('lo que ya está en la nube', () {
    test('sin sus lapsos: los recibe del teléfono, aunque solo estén en la cola vieja', () async {
      await cloudHorse();
      await cloudWorkout(laps: const [], isCalendar: 1);
      final row = phone.workout(w1, horse: h1);
      phone
        ..queue('workout', w1, 'CREATE', row, synced: true, createdAt: '2026-11-20T03:00:00.000')
        ..queue('workouttime', 't1', 'CREATE', {'id': 't1', 'idWorkout': w1, 'total': '00:00:12.30'});
      expect((await importer().run('u1'))!.workouts, 1);
      final saved = (await workouts.workoutRow(w1))!;
      expect(decodeLaps(saved.laps).single.totalMs, 12300);
      expect(saved.isCalendar, isFalse);
      final body = WorkoutSyncHandler.bodyFor(saved, decodeDirty(saved.dirtyFields));
      expect(body['laps'], [12.3]);
    });

    test('con los mismos datos no se toca nada', () async {
      await cloudHorse();
      await cloudWorkout();
      phone
        ..workout(w1, horse: h1, syncStatus: 1)
        ..laps(w1, ['00:00:12.30', '00:00:24.40']);
      expect(await importer().run('u1'), isNull);
      expect(await outbox(), isEmpty);
    });

    test('mi cambio sin subir se aplica, solo en lo que cambió; si otro lo cambió después, gana la nube', () async {
      await cloudHorse();
      await cloudWorkout(comments: 'De la nube');
      await cloudWorkout(id: w2, updatedAt: '2026-12-10T10:00:00.000Z');
      for (final id in [w1, w2]) {
        phone.workout(id, horse: h1, syncStatus: 1);
        phone.queue(
          'workout',
          id,
          'UPDATE',
          LegacyPhone.workoutRow(
            id,
            horse: h1,
            // Sin caballo en la copia: nunca lo quita. Una superficie que no existe, tampoco borra la de la nube.
            more: {
              'idHorse': '',
              'trainer': 'Pedro',
              'surface': 'lava',
              'distance': '05 Furlongs',
              'comments': 'De la nube',
              'date': '2026-12-07T06:42:10',
            },
          ),
          createdAt: '2026-12-01T08:00:00.000',
        );
      }
      final result = (await importer().run('u1'))!;
      expect((result.workouts, result.changes), (0, 1));
      final saved = (await workouts.workoutRow(w1))!;
      expect((saved.trainer, saved.surface, saved.idHorse, saved.comments), ('Pedro', 'Dirt', h1, 'De la nube'));
      expect(decodeDirty(saved.dirtyFields), {'trainer'});
      expect((await workouts.workoutRow(w2))!.trainer, '');
    });

    test('el cambio de solo fotos no es un cambio de datos', () async {
      await cloudHorse();
      await cloudWorkout();
      phone
        ..workout(w1, horse: h1, syncStatus: 1)
        ..queue('workout', w1, 'UPDATE', {'id': w1, 'media': <Object>[]}, createdAt: '2026-12-01T08:00:00.000');
      expect(await importer().run('u1'), isNull);
    });

    test('mi borrado sin subir se hace; con dos cuentas en el teléfono, el de un trabajo ajeno no', () async {
      await cloudHorse();
      await cloudWorkout();
      await cloudWorkout(id: w2, by: 'u9');
      phone
        ..user('u2')
        ..workout(w1, horse: h1, syncStatus: 1)
        ..workout(w2, by: 'u9', horse: h1, syncStatus: 1)
        ..queue('workout', w1, 'DELETE', {'id': w1}, createdAt: '2026-12-01T08:00:00.000')
        ..queue('workout', w2, 'DELETE', {'id': w2}, createdAt: '2026-12-01T08:00:00.000');
      expect((await importer().run('u1'))!.changes, 1);
      final row = (await outbox()).single;
      expect((row.entityId, row.op), (w1, OutboxOp.delete));
    });

    test('un caballo: el cambio se aplica sin borrar lo demás, y el borrado solo lo quita de mi lista', () async {
      await cloudHorse();
      await cloudHorse(id: h2);
      final edited = phone.horse(h1, syncStatus: 1);
      phone
        ..horse(h2, syncStatus: 1)
        ..queue('horse', h1, 'UPDATE', {...edited, 'name': 'Centella'}, createdAt: '2026-12-01T08:00:00.000')
        ..queue('horse', h2, 'DELETE', {'id': h2}, createdAt: '2026-12-01T08:00:00.000');
      expect((await importer().run('u1'))!.changes, 2);
      final horse = (await horses.horseRow(h1))!;
      expect((horse.name, horse.sire, horse.gender), ('Centella', 'Trueno', 'mare'));
      final removal = (await outbox()).firstWhere((row) => row.entityId == h2);
      expect((removal.entity, removal.op), (OutboxEntity.access, OutboxOp.delete));
    });

    test('la última estrella sin subir', () async {
      await cloudHorse();
      await cloudWorkout();
      phone
        ..workout(w1, horse: h1, syncStatus: 1)
        ..queue('userhorseworkout', 'm1', 'UPDATE', {'idUser': 'u1', 'idWorkout': w1, 'isFavorite': 0})
        ..queue('userhorseworkout', 'm1', 'UPDATE', {'idUser': 'u1', 'idWorkout': w1, 'isFavorite': 1})
        ..queue('userhorse', 'x1', 'UPDATE', {'idUser': 'u1', 'idHorse': h1, 'isFavorite': true})
        ..queue('userhorse', 'x2', 'UPDATE', {'idUser': 'u9', 'idHorse': h1, 'isFavorite': false});
      expect((await importer().run('u1'))!.changes, 2);
      expect((await workouts.markRow('u1', w1))!.isFavorite, isTrue);
      expect((await horses.accessRow('u1', h1))!.isFavorite, isTrue);
    });
  });

  group('los archivos', () {
    test('la foto y la nota que no subieron van a la cola, buscadas por su nombre; las originales se quedan', () async {
      final photo = phone.media('f_1.jpg', jpeg);
      final note = phone.media('n_1.m4a', [1, 2, 3]);
      final media = jsonEncode([
        legacyMedia(photo),
        legacyMedia(note, type: 'audio/mp4', visibility: 'team'),
        legacyMedia(phone.media('n_2.m4a', [1, 2, 3]), type: 'audio/mp4', visibility: 'additional'),
        // Ajena, la que ya subió, la que no está y la que el API no acepta.
        legacyMedia(phone.media('z.jpg', jpeg), by: 'u9'),
        legacyMedia('https://eworkoutspace.sfo3.digitaloceanspaces.com:443/s.jpg'),
        legacyMedia('/vieja/no-esta.jpg'),
        legacyMedia(phone.media('raro.jpg', [1, 2, 3])),
      ]);
      phone
        ..workout(w1, more: {'media': media})
        ..laps(w1, ['00:00:12.30']);
      expect((await importer().run('u1'))!.files, 3);
      final rows = await uploads();
      expect(rows.map((row) => (row.contentType, row.audience, row.moment)).toSet(), {
        ('image/jpeg', 'public', null),
        ('audio/mp4', 'team', 'during'),
        ('audio/mp4', 'team', 'after'),
      });
      expect(rows.every((row) => row.target == w1 && File('${documents.path}/${row.path}').existsSync()), isTrue);
      expect(File('${phone.documents.path}/f_1.jpg').existsSync(), isTrue);
    });

    test(
      'un video que la 2.3.1 anotó como .mov y guardó como .mp4 se encuentra y va a la cola (Luis, 18-Dic)',
      () async {
        // Así quedó en el iPhone: la fila dice `.mov` y el grabador dejó un `.mp4` con el mismo nombre.
        final mp4 = [0, 0, 0, 0x20, ...'ftypisom'.codeUnits, 0, 0, 2, 0];
        phone.media('v_1.mp4', mp4);
        final media = jsonEncode([
          legacyMedia('/var/mobile/Containers/Data/Application/VIEJA/Documents/v_1.mov', type: 'video/mp4'),
        ]);
        phone
          ..workout(w1, more: {'media': media})
          ..laps(w1, ['00:00:12.30']);
        expect((await importer().run('u1'))!.files, 1);
        final rows = await uploads();
        expect(rows.single.contentType, 'video/mp4');
        expect(rows.single.target, w1);
      },
    );

    test('un video de Android con la fecha que agrega el grabador se encuentra (360_DATOS_231 § 10)', () async {
      final mp4 = [0, 0, 0, 0x20, ...'ftypisom'.codeUnits, 0, 0, 2, 0];
      phone.media('v_2-2026-12-18-21-06-20.mp4', mp4);
      final media = jsonEncode([
        legacyMedia('/data/user/0/com.stelliscorp.eworkout/app_flutter/v_2.mp4', type: 'video/mp4'),
      ]);
      phone
        ..workout(w1, more: {'media': media})
        ..laps(w1, ['00:00:12.30']);
      expect((await importer().run('u1'))!.files, 1);
      expect((await uploads()).single.contentType, 'video/mp4');
    });

    test('el mismo video solo es el mismo nombre: con la otra terminación o con la fecha del grabador', () {
      expect(LegacySource.videoBase('v_1.MOV'), 'v_1');
      expect(LegacySource.videoBase('f_1.jpg'), isNull);
      expect(LegacySource.videoBase('sin_punto'), isNull);
      expect(LegacySource.videoMatches('v_1', 'v_1.mp4'), isTrue);
      expect(LegacySource.videoMatches('v_1', 'v_1.mov'), isTrue);
      expect(LegacySource.videoMatches('v_1', 'v_1-2026-12-18-21-06-20.mp4'), isTrue);
      expect(LegacySource.videoMatches('v_1', 'v_10.mp4'), isFalse);
      expect(LegacySource.videoMatches('v_1', 'v_1-copia.mp4'), isFalse);
      expect(LegacySource.videoMatches('v_1', 'v_1.jpg'), isFalse);
    });

    test(
      'manda la copia de la cola: la bajada pisa los archivos de la fila. Lo que ya está en la nube no se repite',
      () async {
        await cloudHorse();
        await cloudWorkout(
          media: [
            {'type': 'image/jpeg', 'filename': 'https://eworkoutspace.sfo3.digitaloceanspaces.com:443/ya.jpg'},
          ],
        );
        final media = jsonEncode([legacyMedia(phone.media('f_1.jpg', jpeg)), legacyMedia(phone.media('ya.jpg', jpeg))]);
        phone
          ..workout(w1, horse: h1, syncStatus: 1)
          ..queue('workout', w1, 'UPDATE', {'id': w1, 'media': media}, synced: true);
        expect((await importer().run('u1'))!.files, 1);
        expect((await uploads()).single.size, jpeg.length);
      },
    );

    test('sin su trabajo, el archivo no entra ni deja copia', () async {
      phone.workout(
        w1,
        syncStatus: 1,
        more: {
          'media': jsonEncode([legacyMedia(phone.media('f_1.jpg', jpeg))]),
        },
      );
      expect(await importer().run('u1'), isNull);
      expect(await uploads(), isEmpty);
      expect(Directory('${documents.path}/${FileUploads.folder}').listSync(), isEmpty);
    });
  });

  group('una sola vez, sin tocar lo viejo', () {
    test('importar dos veces no duplica, tampoco al reabrir la app', () async {
      phone
        ..workout(
          w1,
          more: {
            'media': jsonEncode([legacyMedia(phone.media('f_1.jpg', jpeg))]),
          },
        )
        ..laps(w1, ['00:00:12.30']);
      final before = phone.file.readAsBytesSync();
      expect(await importer().run('u1'), isNotNull);
      expect(await importer().run('u1'), isNull);
      // Y si se cortó antes de quedar anotado, los ids son los mismos.
      await db.delete(db.legacyImportTable).go();
      await importer().run('u1');
      expect(await db.select(db.workoutTable).get(), hasLength(1));
      expect(await outbox(), hasLength(1));
      expect(await uploads(), hasLength(1));
      expect(phone.file.readAsBytesSync(), before);
    });

    test('sin base vieja no hay nada que hacer', () async {
      phone.file.deleteSync();
      expect(await importer().run('u1'), isNull);
      expect(await db.select(db.legacyImportTable).get(), isEmpty);
    });

    test('una base dañada no rompe nada: se intenta al reabrir la app', () async {
      phone.file.writeAsStringSync('esto no es una base de datos, ni se le parece en nada');
      expect(await importer().run('u1'), isNull);
      expect(await db.select(db.legacyImportTable).get(), isEmpty);
      expect(phone.file.existsSync(), isTrue);
    });

    test('la contraseña de la cola vieja no se lee nunca', () async {
      phone.queue('user', 'u1', 'UPDATE', {'password': 'secreta'});
      final old = (await phone.source.read())!;
      expect(old.queue, isEmpty);
    });

    test('el archivo viejo se borra 90 días después de que todo subió, y nunca si otra cuenta dejó algo', () async {
      phone
        ..user('u2')
        ..workout(w1)
        ..workout(w2, by: 'u2');
      await importer().run('u1');
      now = now.add(const Duration(days: 100));
      // Todavía espera: el plazo no corre.
      await importer().run('u1');
      expect((await db.select(db.legacyImportTable).getSingle()).uploadedAt, isNull);
      await db.delete(db.outboxTable).go();
      await importer().run('u1');
      expect((await db.select(db.legacyImportTable).getSingle()).uploadedAt, now);
      now = now.add(const Duration(days: 91));
      await importer().run('u1');
      expect(phone.file.existsSync(), isTrue, reason: 'u2 tiene un trabajo sin subir');
      phone.db.execute("DELETE FROM workout_local WHERE id = '$w2'");
      await importer().run('u1');
      expect(phone.file.existsSync(), isFalse);
    });
  });

  test('los relojes y las fechas de la 2.3.1', () {
    expect(legacyClock('00:01:01.20'), 61200);
    expect(legacyClock('01:01.20'), 61200);
    expect(legacyClock('12.3'), 12300);
    expect(legacyClock('--'), isNull);
    expect(legacyDate('2026-11-20 06:42:10.123456'), '2026-11-20T06:42:10');
    expect(legacyDate('2026-11-20T12:42:10.000Z'), isNull);
    expect(isLegacyId('00000000-0000-0000-0000-000000000000'), isFalse);
  });
}
