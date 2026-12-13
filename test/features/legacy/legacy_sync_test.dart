import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/session/session_models.dart';
import 'package:eworkout/core/sync/sync_controller.dart';
import 'package:eworkout/core/files/file_uploads.dart';
import 'package:eworkout/features/horses/horses_repository.dart';
import 'package:eworkout/features/legacy/legacy_import.dart';
import 'package:eworkout/features/legacy/legacy_notice.dart';
import 'package:eworkout/features/workouts/workouts_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/legacy_v231_db.dart';
import '../../support/workouts_fixtures.dart';

// El enganche: al entrar, baja la nube, recupera lo de la 2.3.1 y lo sube en la vuelta siguiente, sin que nadie toque nada.
const _id = '11111111-1111-4111-8111-111111111111';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(TestPhone, ProviderContainer, LegacyPhone)> phones() async {
    final old = LegacyPhone()
      ..user('user-1')
      ..workout(_id, by: 'user-1')
      ..laps(_id, ['00:00:12.30']);
    final phone = TestPhone();
    final container = ProviderContainer(
      overrides: [
        ...await phone.overrides(),
        // El mismo del teléfono, pero leyendo la base vieja de la prueba.
        legacyImporterProvider.overrideWith(
          (ref) => LegacyImporter(
            db: phone.database,
            horses: ref.watch(horsesRepositoryProvider),
            workouts: ref.watch(workoutsRepositoryProvider),
            files: ref.watch(fileUploadsProvider),
            source: old.source,
          ),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await phone.database.close();
      old.dispose();
    });
    await container.read(sessionProvider.notifier).establish(AuthResult.fromJson(authResultJson()));
    return (phone, container, old);
  }

  test('baja, recupera y sube en la misma vuelta; la siguiente ya no hace nada', () async {
    final (phone, container, _) = await phones();
    phone.api.on('PUT /workouts/$_id', [
      FakeReply(200, workoutView(id: _id, idHorse: null, createdBy: 'user-1', version: 1)),
    ]);
    await container.read(syncControllerProvider.notifier).sync();
    expect(phone.api.calls('PUT /workouts/$_id'), hasLength(1));
    expect(await phone.database.select(phone.database.outboxTable).get(), isEmpty);
    // Y queda anunciado, con el que abre «Ver».
    final notice = container.read(legacyNoticeProvider)!;
    expect((notice.workouts, notice.latestId), (1, _id));
    await container.read(syncControllerProvider.notifier).sync();
    expect(phone.api.calls('PUT /workouts/$_id'), hasLength(1));
  });

  test('sin haber bajado la nube no recupera nada: no se sabe qué falta allá', () async {
    final (phone, container, old) = await phones();
    phone.api.replies.remove('GET /sync/changes');
    await container.read(syncControllerProvider.notifier).sync();
    expect(await phone.database.select(phone.database.outboxTable).get(), isEmpty);
    expect(await phone.database.select(phone.database.legacyImportTable).get(), isEmpty);
    expect(await old.source.exists(), isTrue);
  });
}
