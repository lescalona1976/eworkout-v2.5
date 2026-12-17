import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/help/help_viewer.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/app_harness.dart';
import '../support/fake_video.dart';
import '../support/fakes.dart';
import '../support/horses_fixtures.dart';
import '../support/workouts_fixtures.dart';

// Los pendientes del 16-Dic (Luis): «Copiar» cierra la hoja de compartir para que el aviso se vea (la hoja lo tapaba), en el
// trabajo y en el caballo; y el «?» de Perfil, Usuarios del caballo y recibir un caballo abre su video (14 y 17).
void main() {
  final l10n = AppLocalizationsEs();
  const base = 'https://videos.example.invalid/help';

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  GoRouter routerOf(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).last));

  Map<String, Object?> row(int id, String file, String title) => {
    'id': id,
    'position': id,
    'titleEs': title,
    'titleEn': title,
    'descriptionEs': '',
    'descriptionEn': '',
    'fileEs': '${file}_es.mp4',
    'fileEn': '${file}_en.mp4',
  };

  Future<TestPhone> start(WidgetTester tester, {void Function(TestPhone phone)? prepare}) async {
    // El portapapeles no existe en la prueba: se simula.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([
          horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Owner'),
          workoutChange(idHorse: 'h1', createdBy: 'user-1'),
        ]),
      ),
    ]);
    phone.api.on('GET /help', [
      FakeReply(200, {
        'videoBaseUrl': base,
        'help': [
          row(11, '11_horse_function', 'Funciones para Caballos'),
          row(14, '14_profile', 'Perfil'),
          row(17, '17_horse_share', 'Compartir y Recibir Caballos'),
        ],
      }),
    ]);
    prepare?.call(phone);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  testWidgets('compartir un trabajo: «Copiar» cierra la hoja y el aviso queda a la vista', (tester) async {
    final phone = await start(
      tester,
      prepare: (phone) => phone.api.on('POST /workouts/w1/share-links', [
        const FakeReply(201, {'url': 'https://api.example.invalid/v2/w/abc123'}),
      ]),
    );
    routerOf(tester).push(AppRoutes.workoutsOf(id: 'w1'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.workoutShare).last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareCopy), findsOneWidget);
    await tester.tap(find.text(l10n.shareCopy));
    await tester.pumpAndSettle();
    expect(phone.api.calls('POST /workouts/w1/share-links'), hasLength(1));
    expect(find.text(l10n.shareCopy), findsNothing);
    expect(find.text(l10n.shareCopied), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('compartir un caballo: «Copiar» cierra la hoja y el aviso queda a la vista', (tester) async {
    final phone = await start(
      tester,
      prepare: (phone) => phone.api.on('POST /horses/h1/share-links', [
        const FakeReply(201, {'url': 'https://api.example.invalid/v2/h/xyz789', 'accessType': 'Guest'}),
      ]),
    );
    routerOf(tester).go(AppRoutes.horses);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.horseShare).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horseShareCreate));
    await tester.pumpAndSettle();
    expect(phone.api.calls('POST /horses/h1/share-links'), hasLength(1));
    await tester.tap(find.text(l10n.horseShareCopy));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(l10n.horseShareCopy), findsNothing);
    expect(find.text(l10n.horseShareCopied), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });

  for (final (route, title) in [
    (AppRoutes.moreProfile, 'Perfil'),
    (AppRoutes.horseUsers('h1'), 'Compartir y Recibir Caballos'),
  ]) {
    testWidgets('el «?» de $route abre «$title»', (tester) async {
      await start(
        tester,
        prepare: (phone) => phone.api.on('GET /horses/h1/users', [
          const FakeReply(200, {'users': []}),
        ]),
      );
      routerOf(tester).go(route);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.help_outline_rounded).last);
      await tester.pumpAndSettle();
      expect(find.byType(HelpViewer), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('el «?» de recibir un caballo abre «Compartir y Recibir Caballos»', (tester) async {
    await start(
      tester,
      prepare: (phone) => phone.api.on('GET /share-links/tok123', [
        FakeReply(200, {
          'horse': horseJson(id: 'h7', name: 'Canela'),
          'accessType': 'Trainer',
          'sharedBy': {'firstName': 'Ana', 'lastName': 'Rojas'},
          'expiresAt': '2026-12-11T15:00:00.000Z',
          'expired': false,
          'myAccess': null,
          'outcome': 'new',
        }),
      ]),
    );
    routerOf(tester).go('/h/tok123');
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareReceiveTitle), findsOneWidget);
    await tester.tap(find.byIcon(Icons.help_outline_rounded).last);
    await tester.pumpAndSettle();
    expect(find.byType(HelpViewer), findsOneWidget);
    expect(find.text('Compartir y Recibir Caballos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
