import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/files/file_uploads.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../support/app_harness.dart';
import '../../support/fake_video.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// La galería del trabajo (maqueta 2.1, cuadro 5; maqueta de fotos y archivos, cuadro 7): «Agregar» solo para quien edita, la
// hoja con sus tres caminos y «Público» o «Equipo» (sin «Privado», P12), y lo que espera subir se ve y se quita sin red.
void main() {
  final l10n = AppLocalizationsEs();

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  Future<TestPhone> openGallery(
    WidgetTester tester, {
    String access = 'Owner',
    void Function(TestPhone)? prepare,
  }) async {
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(id: 'h1', name: 'Luna Tormenta', accessType: access), workoutChange()])),
    ]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.workoutsOf(idHorse: 'h1', id: 'w1'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Galería'));
    await tester.pumpAndSettle();
    return phone;
  }

  testWidgets(
    'el Owner ve «Agregar» y abre la hoja: tres caminos, y quién lo ve con «Equipo» marcado y sin «Privado»',
    (tester) async {
      await openGallery(tester);
      expect(find.widgetWithText(AppButton, l10n.galleryAdd), findsOneWidget);
      expect(find.text(l10n.galleryEmpty), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, l10n.galleryAdd));
      await tester.pumpAndSettle();
      expect(find.text(l10n.galleryTakePhoto), findsOneWidget);
      expect(find.text(l10n.galleryRecordVideo), findsOneWidget);
      expect(find.text(l10n.galleryFromPhone), findsOneWidget);
      expect(find.text(l10n.audiencePublic), findsOneWidget);
      expect(find.text(l10n.audienceTeam), findsOneWidget);
      expect(find.text(l10n.audiencePrivate), findsNothing);
    },
  );

  testWidgets('el Guest ve la galería sin «Agregar»', (tester) async {
    await openGallery(tester, access: 'Guest');
    expect(find.widgetWithText(AppButton, l10n.galleryAdd), findsNothing);
    expect(find.text(l10n.galleryEmpty), findsOneWidget);
  });

  testWidgets('lo agregado sin red se ve con «Sin subir» y su cuenta arriba; quitarlo lo olvida sin llamar al API', (
    tester,
  ) async {
    final phone = await openGallery(tester);
    final file = File('${phone.documents.path}/pendientes/p1.mp4')..createSync(recursive: true);
    file.writeAsBytesSync(List.filled(300, 1));
    await tester.runAsync(
      () => phone.database
          .into(phone.database.fileUploadTable)
          .insert(
            FileUploadTableCompanion.insert(
              id: 'p1',
              idUser: 'user-1',
              purpose: FilePurpose.workout,
              target: 'w1',
              op: FileOp.upload,
              path: const Value('pendientes/p1.mp4'),
              contentType: const Value('video/mp4'),
              size: const Value(300),
              audience: const Value('team'),
              attempts: const Value(1),
              createdAt: DateTime.utc(2026, 12, 9),
            ),
          ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.galleryQueue(1)), findsOneWidget);
    expect(find.text(l10n.galleryNotUploaded), findsOneWidget);
    expect(find.text(l10n.galleryVideos(1)), findsOneWidget);

    final trash = find.byIcon(Icons.delete_outline_rounded);
    await tester.ensureVisible(trash);
    await tester.pumpAndSettle();
    await tester.tap(trash);
    await tester.pumpAndSettle();
    expect(find.text(l10n.galleryDeleteTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, l10n.galleryDelete));
    await tester.pumpAndSettle();
    expect(find.text(l10n.galleryRemoved), findsOneWidget);
    expect(find.text(l10n.galleryNotUploaded), findsNothing);
    expect(await tester.runAsync(() => phone.database.select(phone.database.fileUploadTable).get()), isEmpty);
    expect(phone.api.calls('DELETE /workouts/w1/files'), isEmpty);
  });
}
