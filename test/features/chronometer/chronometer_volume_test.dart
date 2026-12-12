import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/features/more/chronometer_preferences.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:volume_keys/volume_keys.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// La fase 3 del cronómetro (maqueta del volumen, entrega 1 corregida; Luis, 10-Dic): subir es tocar; bajar, deslizar. Escuchan
// solo con la preferencia, la cámara cerrada y el cronómetro a la vista; el primer segundo no cuenta (eAuction, 14-Nov). La
// franja dice el botón (propuesta B).
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;

  Future<TestPhone> open(WidgetTester tester, {Map<String, Object> chronometer = const {}}) async {
    clock = FakeClock();
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    await phone.pump(
      tester,
      preferenceValues: {
        'ew2_onboarding': false,
        'ew2_cameraIntroShown': true,
        'ew2_locationAsked': true,
        if (chronometer.isNotEmpty) 'ew2_chronometer': jsonEncode(chronometer),
      },
      extraOverrides: [chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset))],
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  // El primer segundo de escuchar no cuenta: se deja pasar de verdad, como en eAuction.
  Future<void> pastSettle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1100)));
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, TestPhone phone, VolumeKey key) async {
    phone.volume.add(key);
    // El flujo entrega la pulsación en una microtarea: un cuadro la recibe y el siguiente la pinta.
    await tester.pump();
    await tester.pump();
  }

  // Al final: el aviso de guardado y la sincronía al volver dejan relojes y trabajo pendiente; se dejan terminar.
  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(seconds: 10));
    }
  }

  Future<void> settle(WidgetTester tester, [int steps = 20]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  testWidgets('subir arranca y marca el lapso; bajar detiene y, detenido, guarda', (tester) async {
    final phone = await open(tester);
    expect(phone.volume.hasListener, isTrue, reason: 'de entrada, encendidos (la 2.3.1)');
    await pastSettle(tester);

    await press(tester, phone, VolumeKey.up);
    expect(find.text('Lapso 1 de 8'), findsOneWidget);
    expect(phone.sounds.calls, contains('started'));

    clock.advance(12400);
    await press(tester, phone, VolumeKey.up);
    expect(find.text('Lapso 2 de 8'), findsOneWidget);
    expect(find.byType(LapsTable), findsOneWidget);

    clock.advance(12000);
    await press(tester, phone, VolumeKey.down);
    expect(find.text(l10n.chronoGestureSave), findsOneWidget, reason: 'detenido: la franja dice «Guardar»');
    expect(find.text(l10n.chronoGestureVolumeDown), findsOneWidget);

    await press(tester, phone, VolumeKey.down);
    await settle(tester);
    // Terminado: con 2 lapsos y la salida en 5F, pregunta la distancia (como al deslizar) y ya no escucha.
    expect(find.text(l10n.chronoDistanceTitle), findsOneWidget);
    expect(phone.volume.hasListener, isFalse);
  });

  testWidgets('el primer segundo no arranca el trabajo', (tester) async {
    final phone = await open(tester);
    await press(tester, phone, VolumeKey.up);
    expect(find.text('0:00.00'), findsOneWidget);
    expect(phone.sounds.calls, isNot(contains('started')));
  });

  testWidgets('con «Guardar al detener», bajar guarda de una vez', (tester) async {
    final phone = await open(tester, chronometer: {'isSaveOnStop': true});
    await pastSettle(tester);
    await press(tester, phone, VolumeKey.up);
    clock.advance(12400);
    await press(tester, phone, VolumeKey.down);
    await settle(tester);
    expect(find.text(l10n.chronoDistanceTitle), findsOneWidget, reason: 'terminado sin pasar por «Detenido»');
    expect(phone.volume.hasListener, isFalse);
  });

  testWidgets('la franja dice el botón solo con la preferencia encendida', (tester) async {
    final phone = await open(tester);
    expect(find.text(l10n.chronoGestureTap), findsOneWidget);
    expect(find.text(l10n.chronoGestureVolumeUp), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final off = await open(tester, chronometer: {'useVolumeButtons': false});
    expect(find.text(l10n.chronoGestureTap), findsOneWidget);
    expect(find.text(l10n.chronoGestureVolumeUp), findsNothing);
    expect(off.volume.hasListener, isFalse, reason: 'apagada, no escucha');
    expect(phone, isNot(same(off)));
  });

  testWidgets('con la cámara abierta no escucha; al cerrarla, vuelve', (tester) async {
    final phone = await open(tester);
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text(l10n.chronometerToolCamera)));
    await tester.pumpAndSettle();
    await settle(tester, 5);
    expect(phone.volume.hasListener, isFalse);

    await tester.tap(find.bySemanticsLabel(l10n.chronoCameraClose));
    await tester.pumpAndSettle();
    await settle(tester, 5);
    expect(phone.volume.hasListener, isTrue);
  });

  testWidgets('en otra pestaña no escucha (la pestaña del cronómetro sigue viva)', (tester) async {
    final phone = await open(tester);
    expect(phone.volume.hasListener, isTrue);
    GoRouter.of(tester.element(find.byType(ChronometerHomeScreen))).go(AppRoutes.horses);
    await tester.pumpAndSettle();
    expect(phone.volume.hasListener, isFalse);

    GoRouter.of(tester.element(find.byType(ChronometerHomeScreen, skipOffstage: false))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(phone.volume.hasListener, isTrue);
  });

  testWidgets('con una hoja encima, la pulsación no cuenta', (tester) async {
    final phone = await open(tester);
    await pastSettle(tester);
    await tester.tap(find.text(l10n.chronoTraceLabel));
    await tester.pumpAndSettle();
    await press(tester, phone, VolumeKey.up);
    expect(phone.sounds.calls, isNot(contains('started')));
  });

  // 360 (10-Dic): lo que el trabajo con los botones toca alrededor.

  testWidgets('guardado sin preguntar, queda limpio y vuelve a escuchar para el siguiente', (tester) async {
    final phone = await open(tester);
    await pastSettle(tester);
    // Salida 5F: arranca y marca hasta la raya (5 lapsos); bajar marca el sexto y detiene; bajar otra vez guarda.
    await press(tester, phone, VolumeKey.up);
    for (var lap = 0; lap < 5; lap++) {
      clock.advance(12000);
      await press(tester, phone, VolumeKey.up);
    }
    clock.advance(12000);
    await press(tester, phone, VolumeKey.down);
    await press(tester, phone, VolumeKey.down);
    await settle(tester, 40);
    expect(find.text(l10n.chronoDistanceTitle), findsNothing);
    expect(find.text('0:00.00'), findsOneWidget, reason: 'limpio para el siguiente');
    expect(phone.volume.hasListener, isTrue, reason: 'vuelve a escuchar');

    // Y el primer segundo del siguiente tampoco cuenta.
    await press(tester, phone, VolumeKey.up);
    expect(find.text('0:00.00'), findsOneWidget);
    await drain(tester);
  });

  testWidgets('en segundo plano no escucha; al volver, sí', (tester) async {
    final phone = await open(tester);
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(phone.volume.hasListener, isFalse);
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(phone.volume.hasListener, isTrue);
    await drain(tester);
  });

  testWidgets('apagar la preferencia con el cronómetro abierto deja de escuchar al instante', (tester) async {
    final phone = await open(tester);
    expect(phone.volume.hasListener, isTrue);
    final container = ProviderScope.containerOf(tester.element(find.byType(ChronometerHomeScreen)));
    final prefs = container.read(chronometerPreferencesProvider);
    await tester.runAsync(
      () => container.read(chronometerPreferencesProvider.notifier).change(prefs.copyWith(useVolumeButtons: false)),
    );
    await tester.pump();
    expect(phone.volume.hasListener, isFalse);
    expect(find.text(l10n.chronoGestureVolumeUp), findsNothing);
    // El cambio sube a la cuenta: se deja terminar.
    await drain(tester);
  });

  // El desborde en horizontal (Luis, 10-Dic, opción A): sin la cámara, el cronómetro queda en vertical; con la cámara gira libre; en
  // otra pestaña, libre para el resto de la app.
  testWidgets('vertical sin la cámara; libre con la cámara y en otra pestaña', (tester) async {
    final orientations = <List<Object?>>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') orientations.add(call.arguments as List<Object?>);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await open(tester);
    expect(orientations.last, ['DeviceOrientation.portraitUp']);

    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text(l10n.chronometerToolCamera)));
    await tester.pumpAndSettle();
    await settle(tester, 5);
    expect(orientations.last, isEmpty, reason: 'con la cámara, gira libre');

    await tester.tap(find.bySemanticsLabel(l10n.chronoCameraClose));
    await tester.pumpAndSettle();
    await settle(tester, 5);
    expect(orientations.last, ['DeviceOrientation.portraitUp']);

    GoRouter.of(tester.element(find.byType(ChronometerHomeScreen))).go(AppRoutes.horses);
    await tester.pumpAndSettle();
    expect(orientations.last, isEmpty, reason: 'el resto de la app, como hasta hoy');
  });
  // El instante en horizontal (Luis, 10-Dic, iPhone 16e: 17 puntos de desborde al cerrar la cámara girado): mientras el teléfono
  // vuelve a vertical, el cuerpo queda vacío y no se desborda.
  testWidgets('en horizontal sin la cámara, el cuerpo queda vacío sin desbordar', (tester) async {
    await open(tester);
    expect(find.byType(LapsTable), findsWidgets);

    tester.view.physicalSize = const Size(2532, 1170);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(LapsTable), findsNothing);

    tester.view.physicalSize = const Size(1170, 2532);
    await tester.pump();
    expect(find.byType(LapsTable), findsWidgets);
    // «En vivo ahora» vuelve a consultar al quedar a la vista: su respuesta termina de llegar.
    await tester.pump(const Duration(milliseconds: 100));
  });
}
