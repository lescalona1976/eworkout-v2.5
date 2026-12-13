import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:eworkout/core/api/api_client.dart';
import 'package:eworkout/core/api/api_failure.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/files/file_uploads.dart';
import 'package:eworkout/core/session/account_wiper.dart';
import 'package:eworkout/core/session/app_notices.dart';
import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/session/session_models.dart';
import 'package:eworkout/core/storage/preferences.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/core/sync/outbox.dart';
import 'package:eworkout/core/sync/sync_controller.dart';
import 'package:eworkout/features/horses/horses_repository.dart';
import 'package:eworkout/features/legacy/legacy_database.dart';
import 'package:eworkout/features/more/me_api.dart';
import 'package:eworkout/features/workouts/workouts_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/legacy_v231_db.dart';
import '../../support/workouts_fixtures.dart';

// La copia del teléfono al borrar la cuenta (360_PROMESAS_LEGALES_20261213, § 4).

const myHorse = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const otherHorse = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const myWorkout = '11111111-1111-4111-8111-111111111111';
const otherWorkout = '22222222-2222-4222-8222-222222222222';
const other = 'otra-cuenta';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestPhone phone;
  late ProviderContainer container;
  late String me;

  Future<void> start({LegacySource? legacy, Map<String, Object> preferences = const {}}) async {
    phone = TestPhone();
    if (legacy != null) phone.legacy = legacy;
    container = ProviderContainer(overrides: await phone.overrides(preferenceValues: preferences));
    addTearDown(container.dispose);
    await container.read(sessionProvider.notifier).establish(AuthResult.fromJson(authResultJson()));
    me = container.read(sessionProvider).user!.id;
  }

  SessionController session() => container.read(sessionProvider.notifier);
  AppDatabase db() => phone.database;
  Future<void> settle() async {
    await container.read(accountWiperProvider).run();
    await pumpEventQueue();
  }

  Future<void> horse(String idUser, String id) => container
      .read(horsesRepositoryProvider)
      .applyServer(
        idUser,
        {
          'id': id,
          'name': 'Caballo',
          'gender': 'mare',
          'status': 1,
          'createdBy': idUser,
          'version': 2,
          'updatedAt': '2026-12-01T12:00:00.000Z',
        },
        {'id': 'a-$id', 'accessType': 'Owner', 'isNew': 0, 'isFavorite': 0, 'version': 1},
      );

  Future<void> workout(String idUser, String id, String idHorse) => container
      .read(workoutsRepositoryProvider)
      .applyServer(
        idUser,
        jsonDecode(jsonEncode(workoutView(id: id, idHorse: idHorse, createdBy: idUser))) as Map<String, dynamic>,
      );

  Future<File> photo(String idUser, String idWorkout) async {
    final source = File('${phone.documents.path}/foto_$idUser.jpg')..writeAsBytesSync([1, 2, 3]);
    final row = await container
        .read(fileUploadsProvider)
        .addFile(
          idUser: idUser,
          idWorkout: idWorkout,
          source: source,
          contentType: 'image/jpeg',
          extension: 'jpg',
          audience: 'team',
        );
    return (await container.read(fileUploadsProvider).fileOf(row))!;
  }

  // Dos cuentas en el teléfono: la mía, con cosas sincronizadas y por subir, y otra que dejó un trabajo sin subir.
  Future<({File mine, File theirs})> twoAccounts() async {
    await horse(me, myHorse);
    await workout(me, myWorkout, myHorse);
    await horse(other, otherHorse);
    await workout(other, otherWorkout, otherHorse);
    final workouts = container.read(workoutsRepositoryProvider);
    await workouts.updateFields(me, myWorkout, {'trainer': 'Mío'});
    await workouts.updateFields(other, otherWorkout, {'trainer': 'Ajeno'});
    await workouts.setFavorite(me, myWorkout, true);
    await db().into(db().syncStateTable).insert(SyncStateTableCompanion.insert(idUser: me, cursor: const Value('c1')));
    await db()
        .into(db().legacyImportTable)
        .insert(LegacyImportTableCompanion.insert(idUser: me, importedAt: DateTime(2026)));
    return (mine: await photo(me, myWorkout), theirs: await photo(other, otherWorkout));
  }

  Future<void> expectMineGone() async {
    expect(await db().select(db().userHorseTable).get(), isEmpty);
    expect((await db().select(db().horseTable).get()).map((row) => row.id), isNot(contains(myHorse)));
    expect((await db().select(db().workoutTable).get()).map((row) => row.id), [otherWorkout]);
    expect((await db().select(db().workoutMarkTable).get()).where((row) => row.idUser == me), isEmpty);
    expect((await db().select(db().outboxTable).get()).map((row) => row.idUser).toSet(), {other});
    expect((await db().select(db().fileUploadTable).get()).map((row) => row.idUser), [other]);
    expect(await db().select(db().syncStateTable).get(), isEmpty);
    expect(await db().select(db().legacyImportTable).get(), isEmpty);
    expect(phone.preferences.accountsToWipe, isEmpty);
  }

  test(
    'borrar la cuenta quita todo lo suyo, también lo que faltaba por subir, y respeta lo pendiente de otra cuenta',
    () async {
      await start();
      final files = await twoAccounts();
      final note = File('${phone.documents.path}/cronometro/nota.m4a')
        ..createSync(recursive: true)
        ..writeAsBytesSync([1]);
      final recording = File('${phone.documents.path}/grabando/media.m4a')..createSync(recursive: true);
      await phone.preferences.setChronoDraftJson(
        me,
        jsonEncode({
          'horses': [],
          'owner': me,
          'notes': ['cronometro/nota.m4a'],
        }),
      );
      await phone.preferences.setChronoDraftJson(other, 'ajeno');
      await phone.preferences.setLiveJson(me, '{}');

      await session().deleteAccount(() async {});
      await settle();

      await expectMineGone();
      expect(files.mine.existsSync(), isFalse);
      expect(files.theirs.existsSync(), isTrue);
      expect((await container.read(workoutsRepositoryProvider).workoutRow(otherWorkout))!.trainer, 'Ajeno');
      expect(note.existsSync(), isFalse);
      expect(recording.existsSync(), isFalse);
      expect(phone.preferences.chronoDraftJson(me), isNull);
      expect(phone.preferences.chronoDraftJson(other), 'ajeno');
      expect(phone.preferences.liveJson(me), isNull);
      expect(container.read(sessionProvider).status, SessionStatus.signedOut);
      // Lo dice su pantalla; no hace falta el aviso.
      expect(container.read(appNoticeProvider), isNull);
    },
  );

  test('cerrar sesión, una ranura liberada y una sesión vencida no borran nada', () async {
    for (final code in ['SESSION_KICKED', 'INVALID_REFRESH_TOKEN', 'ACCOUNT_DISABLED', null]) {
      await start();
      await twoAccounts();
      if (code == null) {
        await session().signOut();
      } else {
        phone.api.on('POST /auth/refresh', [FakeReply.error(401, code)]);
        await session().refreshAccess();
      }
      await settle();
      expect(container.read(sessionProvider).status, SessionStatus.signedOut, reason: '$code');
      expect(await db().select(db().workoutTable).get(), hasLength(2), reason: '$code');
      expect(await db().outboxCount(me), greaterThan(0), reason: '$code');
      expect(await db().select(db().fileUploadTable).get(), hasLength(2), reason: '$code');
    }
  });

  test('la borraron desde otro teléfono: este se limpia al conectarse y lo dice una vez', () async {
    await start(preferences: {'ew2_onboarding': false});
    await twoAccounts();
    phone.api.on('GET /horses', [FakeReply.error(401, 'ACCOUNT_DELETED')]);
    final api = container.read(apiClientProvider);
    await Future.wait([for (var i = 0; i < 3; i++) expectLater(api.get('/horses'), throwsA(isA<ApiFailure>()))]);
    await settle();
    await expectMineGone();
    expect(container.read(appNoticeProvider), AppNotice.accountDeleted);
    expect(container.read(onboardingEnabledProvider), isTrue);
    expect(phone.store.values[SecureStore.refreshTokenKey], isNull);
  });

  test('igual con la sesión de una hora ya vencida: lo dice la renovación', () async {
    await start();
    await twoAccounts();
    phone.api.on('POST /auth/refresh', [FakeReply.error(401, 'ACCOUNT_DELETED')]);
    expect(await session().refreshAccess(), isFalse);
    await settle();
    await expectMineGone();
    expect(container.read(appNoticeProvider), AppNotice.accountDeleted);
  });

  test('la respuesta de borrar se perdió: pregunta, y con la prueba del API termina sin error', () async {
    await start();
    await twoAccounts();
    phone.api.on('POST /auth/refresh', [FakeReply.error(401, 'ACCOUNT_DELETED')]);
    // `DELETE /me` sin respuesta registrada: se cae la conexión.
    await session().deleteAccount(() => container.read(meApiProvider).deleteAccount('Clave-123'));
    await settle();
    await expectMineGone();
    expect(container.read(appNoticeProvider), isNull);
  });

  test('sin red no se borra nada y el error sale tal cual; con la clave mala, tampoco', () async {
    await start();
    await twoAccounts();
    Future<void> delete() => session().deleteAccount(() => container.read(meApiProvider).deleteAccount('Clave-123'));
    await expectLater(delete(), throwsA(isA<ApiFailure>().having((f) => f.kind, 'kind', FailureKind.noConnection)));
    phone.api.on('DELETE /me', [FakeReply.error(401, 'INVALID_CREDENTIALS')]);
    await expectLater(delete(), throwsA(isA<ApiFailure>().having((f) => f.code, 'code', 'INVALID_CREDENTIALS')));
    await settle();
    expect(container.read(sessionProvider).isSignedIn, isTrue);
    expect(await db().select(db().workoutTable).get(), hasLength(2));
    expect(phone.preferences.accountsToWipe, isEmpty);
  });

  test('una sincronía en marcha no vuelve a escribir lo borrado', () async {
    await start();
    final view = jsonDecode(jsonEncode(workoutView(id: myWorkout, createdBy: me))) as Map<String, dynamic>;
    phone.api.on('GET /sync/changes', [
      FakeReply(200, {
        'changes': [
          {'kind': 'workout', 'id': myWorkout, 'at': '2026-12-01T12:00:00.000Z', ...view},
        ],
        'nextCursor': 'c1',
        'hasMore': false,
        'serverTime': null,
      }, delay: const Duration(milliseconds: 300)),
    ]);
    final running = container.read(syncControllerProvider.notifier).sync();
    // Se borra la cuenta justo cuando la bajada ya salió y todavía no responde.
    while (phone.api.calls('GET /sync/changes').isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await session().deleteAccount(() async {});
    await running;
    await settle();
    expect(await db().select(db().workoutTable).get(), isEmpty);
    expect(await db().select(db().syncStateTable).get(), isEmpty);
  });

  test(
    'si la app se cerró a la mitad, la limpieza sigue en el próximo arranque, también con otra cuenta dentro',
    () async {
      await start(
        preferences: {
          'ew2_accountsToWipe': ['borrada'],
        },
      );
      await horse('borrada', otherHorse);
      await workout('borrada', otherWorkout, otherHorse);
      await container.read(workoutsRepositoryProvider).updateFields('borrada', otherWorkout, {'trainer': 'X'});
      await horse(me, myHorse);
      await workout(me, myWorkout, myHorse);
      await session().restore();
      await settle();
      expect((await db().select(db().workoutTable).get()).map((row) => row.id), [myWorkout]);
      expect((await db().select(db().horseTable).get()).map((row) => row.id), [myHorse]);
      expect(phone.preferences.accountsToWipe, isEmpty);
      expect(container.read(sessionProvider).isSignedIn, isTrue);
    },
  );

  group('lo que dejó la 2.3.1', () {
    late LegacyPhone old;
    late File loose;

    Future<void> withLegacy(List<String> extraUsers) async {
      old = LegacyPhone();
      addTearDown(old.dispose);
      await start(legacy: old.source);
      for (final id in [me, ...extraUsers]) {
        old.user(id);
      }
      loose = File('${old.documents.path}/vieja.jpg')..writeAsBytesSync([1, 2, 3]);
      old.workout(
        myWorkout,
        by: me,
        more: {
          'media': jsonEncode([
            {'type': 'image/jpeg', 'filename': '/viejo/Documents/vieja.jpg', 'uploadedBy': me},
          ]),
        },
      );
      await session().deleteAccount(() async {});
      await settle();
    }

    test('si solo entró esa cuenta, se borra su base con sus archivos', () async {
      await withLegacy([]);
      expect(old.file.existsSync(), isFalse);
      expect(loose.existsSync(), isFalse);
    });

    test('si entró otra cuenta, no se toca: puede tener trabajos sin subir', () async {
      await withLegacy([other]);
      expect(old.file.existsSync(), isTrue);
      expect(loose.existsSync(), isTrue);
    });
  });
}
