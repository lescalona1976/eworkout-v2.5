import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/design/widgets/app_message.dart';
import 'package:eworkout/features/horses/widgets/horse_widgets.dart';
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

// Recibir un trabajo por enlace (04-TRABAJOS 4.7b; maqueta del 14-Dic, aprobada con «pantalla» y «abrir directo»): quien ya lo
// ve entra directo; los demás ven «Te compartieron un trabajo» y «Agregar». El Guest de antes de su entrada lo agrega con su aviso;
// el bloqueado no puede. En Trabajos, la píldora azul y el «⋯» con la estrella y «Quitar de mi cuenta».
void main() {
  final l10n = AppLocalizationsEs();
  const code = 'tok123';

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  Map<String, Object?> preview(String outcome, {String? horse = 'Luna Dorada', String id = 'w9'}) => {
    'outcome': outcome,
    'idWorkout': id,
    'horse': horse == null ? null : {'name': horse},
    'workout': {
      'date': '2026-12-05T06:42:10',
      'utcOffset': null,
      'distance': '05 Furlongs',
      'actualDistanceFurlongs': null,
      'workoutTime': '00:01:01.60',
    },
    'sharedBy': {'firstName': 'Ana', 'lastName': 'Rojas'},
    'options': {'photos': true, 'videos': false, 'audios': false, 'details': true},
  };

  // Con sesión, en el cronómetro; el enlace abre la pantalla.
  Future<TestPhone> open(
    WidgetTester tester, {
    required FakeReply reply,
    void Function(TestPhone phone)? prepare,
  }) async {
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Owner'), workoutChange(id: 'w1')]),
      ),
    ]);
    phone.api.on('GET /share-links/workout/$code/me', [reply]);
    prepare?.call(phone);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push('/w/$code');
    await tester.pumpAndSettle();
    return phone;
  }

  Uri location(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).last)).routerDelegate.currentConfiguration.uri;

  AppButton button(WidgetTester tester, String label) =>
      tester.widget<AppButton>(find.ancestor(of: find.text(label), matching: find.byType(AppButton)));

  testWidgets('sin el caballo: lo que verá y «Agregar»; al agregar, Trabajos en ese trabajo con la píldora', (
    tester,
  ) async {
    final phone = await open(
      tester,
      reply: FakeReply(200, preview('new')),
      prepare: (phone) {
        phone.api.on('POST /share-links/workout/$code/accept', [
          FakeReply(200, {'outcome': 'added', 'received': receivedJson(id: 'w9')}),
        ]);
        // La vuelta de la sincronía que sigue ya lo trae en la lista.
        phone.api.on('GET /workouts/received', [
          FakeReply(200, {
            'received': [receivedJson(id: 'w9')],
          }),
        ]);
      },
    );
    expect(find.text(l10n.workoutReceiveTitle), findsWidgets);
    expect(find.text(l10n.shareReceiveFrom('Ana Rojas')), findsOneWidget);
    expect(find.text('Luna Dorada'), findsOneWidget);
    expect(find.textContaining('5F en 1:01.60'), findsOneWidget);
    expect(find.text(l10n.workoutReceiveChose('Ana Rojas', 'parciales, «Más información» y fotos')), findsOneWidget);
    expect(find.text(l10n.workoutReceiveReadOnly), findsOneWidget);
    expect(find.text(l10n.workoutReceiveNoAccess), findsOneWidget);
    // Nada se agrega al abrir.
    expect(phone.api.calls('POST /share-links/workout/$code/accept'), isEmpty);
    await tester.tap(find.text(l10n.workoutReceiveAdd));
    await tester.pumpAndSettle();
    expect(phone.api.calls('POST /share-links/workout/$code/accept'), hasLength(1));
    expect(find.text(l10n.workoutReceiveAdded), findsOneWidget);
    expect(location(tester).path, '/workouts');
    expect(location(tester).queryParameters['id'], 'w9');
    expect(find.text(l10n.workoutReceivedPill('Ana Rojas')), findsOneWidget);
    // Solo lectura: sin compartir; el «⋯» en su lugar.
    expect(find.byIcon(Icons.share_outlined), findsNothing);
    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
  });

  testWidgets('ya lo veo: abre el trabajo directo, sin pantalla ni «Agregar»', (tester) async {
    final phone = await open(
      tester,
      reply: FakeReply(200, preview('open', horse: 'Luna Tormenta', id: 'w1')),
    );
    expect(location(tester).path, '/workouts');
    expect(location(tester).queryParameters['id'], 'w1');
    expect(find.text(l10n.workoutReceiveAdd), findsNothing);
    expect(phone.api.calls('POST /share-links/workout/$code/accept'), isEmpty);
  });

  testWidgets('Guest, de antes de su entrada: el aviso dice por qué no lo veía, y se puede agregar', (tester) async {
    await open(tester, reply: FakeReply(200, preview('before')));
    expect(find.text(l10n.workoutReceiveBefore('Luna Dorada')), findsOneWidget);
    expect(button(tester, l10n.workoutReceiveAdd).onPressed, isNotNull);
  });

  testWidgets('bloqueado: aviso en rojo y «Agregar» apagado', (tester) async {
    final phone = await open(tester, reply: FakeReply(200, preview('blocked')));
    final notice = tester.widget<AppMessage>(
      find.ancestor(of: find.text(l10n.workoutReceiveBlocked('Luna Dorada')), matching: find.byType(AppMessage)),
    );
    expect(notice.kind, AppMessageKind.error);
    expect(button(tester, l10n.workoutReceiveAdd).onPressed, isNull);
    await tester.tap(find.text(l10n.workoutReceiveAdd));
    await tester.pumpAndSettle();
    expect(phone.api.calls('POST /share-links/workout/$code/accept'), isEmpty);
  });

  testWidgets('el enlace ya no sirve: «No encontramos este trabajo»', (tester) async {
    await open(
      tester,
      reply: const FakeReply(404, {
        'error': {'code': 'SHARE_LINK_NOT_FOUND', 'message': 'Share link not found.'},
      }),
    );
    expect(find.text(l10n.workoutReceiveNotFound), findsOneWidget);
    expect(find.text(l10n.workoutReceiveNotFoundBody), findsOneWidget);
    expect(find.text(l10n.workoutReceiveAdd), findsNothing);
  });

  testWidgets('en Trabajos: sin comentarios; el «⋯» marca favorito y «Quitar de mi cuenta» lo quita con su aviso', (
    tester,
  ) async {
    final phone = await open(
      tester,
      reply: FakeReply(200, preview('open', id: 'w9')),
      prepare: (phone) => phone.api.on('GET /workouts/received', [
        FakeReply(200, {
          'received': [receivedJson(id: 'w9', date: '2026-12-09T06:42:10')],
        }),
      ]),
    );
    expect(find.text(l10n.workoutReceivedPill('Ana Rojas')), findsOneWidget);
    // La pestaña Datos: sin comentarios.
    await tester.tap(find.text(l10n.workoutTabData));
    await tester.pumpAndSettle();
    expect(find.text(l10n.commentsTitle.toUpperCase()), findsNothing);
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horseFavoriteAdd));
    await tester.pumpAndSettle();
    final favorite = await phone.database.select(phone.database.workoutReceivedTable).getSingle();
    expect(favorite.isFavorite, isTrue);
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    expect(find.text(l10n.horseFavoriteRemove), findsOneWidget);
    await tester.tap(find.text(l10n.workoutReceivedRemove));
    await tester.pumpAndSettle();
    expect(find.text(l10n.workoutReceivedRemoved), findsOneWidget);
    expect(find.text(l10n.workoutReceivedPill('Ana Rojas')), findsNothing);
    expect(find.byType(HorseTag), findsNothing);
  });
}
