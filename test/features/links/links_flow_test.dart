import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../support/app_harness.dart';
import '../../support/fake_video.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';

// El enlace de compartir un caballo, de afuera hasta «Aceptar» (360_ENLACE_CABALLO_20261214), como `links_flow_test` de eAuction.
void main() {
  final l10n = AppLocalizationsEs();
  const host = 'https://api.echronometer.gelfensteinfarm.com';
  const token = 'hEI4-ONRpCrxEdOySY4ANg';
  const ref = '3f2b8c1e-8a4b-4c1e-9d2f-0a1b2c3d4e5f';

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  Map<String, Object?> preview() => {
    'horse': horseJson(id: 'h7', name: 'Canela'),
    'accessType': 'Trainer',
    'sharedBy': {'firstName': 'Luis', 'lastName': 'E.'},
    'expiresAt': '2026-12-17T15:00:00.000Z',
    'expired': false,
    'myAccess': null,
    'outcome': 'new',
  };

  String path(WidgetTester tester) {
    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    final last = router.routerDelegate.currentConfiguration.matches.last;
    return last is ImperativeRouteMatch ? last.matches.uri.toString() : router.routerDelegate.currentConfiguration.uri.toString();
  }

  // Un teléfono con sesión guardada, ya adentro.
  Future<TestPhone> signedIn(WidgetTester tester, {Map<String, Object> preferences = const {}}) async {
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /share-links/$token', [FakeReply(200, preview())]);
    phone.api.on('GET /share-links/legacy/$ref', [FakeReply(200, preview())]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, ...preferences});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  // Un teléfono sin sesión, en el login.
  Future<TestPhone> signedOut(WidgetTester tester, {Map<String, Object> preferences = const {}}) async {
    final phone = TestPhone();
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, ...preferences});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  testWidgets('con sesión: el enlace abre «Aceptar» del caballo, sin aceptar nada al abrir', (tester) async {
    final phone = await signedIn(tester);
    phone.links.add(Uri.parse('$host/v2/h/$token'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareReceiveTitle), findsOneWidget);
    expect(find.text(l10n.shareReceiveAs(l10n.accessTrainer)), findsOneWidget);
    expect(path(tester), '/h/$token');
    expect(phone.api.calls('POST /share-links/$token/accept'), isEmpty);
    expect(phone.preferences.pendingLink, isNull);
  });

  testWidgets('el enlace viejo de la 2.3.1 abre la misma pantalla por su ruta', (tester) async {
    final phone = await signedIn(tester);
    phone.links.add(Uri.parse('$host/api/horse/share?ref=$ref'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareReceiveTitle), findsOneWidget);
    expect(phone.api.calls('GET /share-links/legacy/$ref'), hasLength(1));
  });

  testWidgets('el mismo enlace dos veces seguidas (iOS lo entrega así) abre una sola pantalla', (tester) async {
    final phone = await signedIn(tester);
    phone.links
      ..add(Uri.parse('$host/v2/h/$token'))
      ..add(Uri.parse('$host/v2/h/$token'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareReceiveTitle), findsOneWidget);
    expect(phone.api.calls('GET /share-links/$token'), hasLength(1));
  });

  testWidgets('sin sesión: avisa que hay que entrar y guarda el enlace, sin llamar al API', (tester) async {
    final phone = await signedOut(tester);
    phone.links.add(Uri.parse('$host/v2/h/$token'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.linkSignInToReceive), findsOneWidget);
    expect(phone.api.calls('GET /share-links/$token'), isEmpty);
    expect((jsonDecode(phone.preferences.pendingLink!) as Map)['uri'], '$host/v2/h/$token');
  });

  testWidgets('un enlace guardado sin sesión se abre al entrar', (tester) async {
    final saved = jsonEncode({'uri': '$host/v2/h/$token', 'at': DateTime.now().toIso8601String()});
    final phone = await signedIn(tester, preferences: {'ew2_pendingLink': saved});
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareReceiveTitle), findsOneWidget);
    expect(phone.preferences.pendingLink, isNull);
  });

  testWidgets('un enlace guardado hace más de 72 horas se descarta', (tester) async {
    final old = DateTime.now().subtract(const Duration(hours: 73)).toIso8601String();
    final phone = await signedIn(tester, preferences: {'ew2_pendingLink': jsonEncode({'uri': '$host/v2/h/$token', 'at': old})});
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareReceiveTitle), findsNothing);
    expect(phone.api.calls('GET /share-links/$token'), isEmpty);
    expect(phone.preferences.pendingLink, isNull);
  });
}
