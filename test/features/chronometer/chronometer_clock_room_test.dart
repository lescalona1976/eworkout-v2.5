import 'dart:async';
import 'dart:convert';

import 'package:eworkout/core/api/api_failure.dart';
import 'package:eworkout/core/network/connectivity_controller.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/track_tokens.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/chronometer/chrono_request.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/track/track_view.dart';
import 'package:eworkout/features/chronometer/widgets/chrono_scheduled.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/features/live/live_widgets.dart';
import 'package:eworkout/features/workouts/workouts_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/live_fixtures.dart';
import '../../support/text_problems.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// El reloj nunca pierde su lugar (maqueta del reloj, 13-Dic): con agendados de hoy, con el agendado cargado y con alguien en vivo, en
// un teléfono angosto, en uno chico y en el del iPhone, con los 8 lapsos a la vista y con la letra grande.
void main() {
  late FakeClock clock;

  Future<void> settle(WidgetTester tester, [int steps = 20]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ChronometerHomeScreen)));

  Future<void> open(
    WidgetTester tester,
    Size size, {
    int today = 0,
    bool live = false,
    double text = 1,
    String? lang,
    bool online = true,
  }) async {
    clock = FakeClock();
    final phone = TestPhone(
      secure: {
        SecureStore.refreshTokenKey: 'refresh-token-0123456789',
        SecureStore.userKey: jsonEncode(authResultJson()['user']),
      },
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    if (live) {
      phone.api.on('GET /live', [
        FakeReply(200, {
          'data': [liveJson()],
        }),
      ]);
    }
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([
          horseChange(id: 'h1', name: 'Luna Tormenta'),
          horseChange(id: 'h2', name: 'Rayo del Bajío'),
          horseChange(id: 'h3', name: 'Golden Trail'),
        ]),
      ),
    ]);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, 'ew2_language': ?lang},
      extraOverrides: [
        chronoClockProvider.overrideWithValue((_) => clock),
        if (online) connectivityProvider.overrideWith(_Online.new),
      ],
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    // La barra de estado y la de gestos del teléfono.
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 28, bottom: 24);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    await tester.pump(AppDuration.splashMinimum);
    await settle(tester);
    final now = DateTime.now();
    for (var i = 0; i < today; i++) {
      unawaited(
        container(tester)
            .read(workoutsActionsProvider)
            .schedule(
              at: DateTime(now.year, now.month, now.day, 6 + i, 30),
              horses: ['h${i + 1}'],
              distance: '05 Furlongs',
              comment: '',
            ),
      );
      await settle(tester);
    }
  }

  void act(WidgetTester tester) => tester
      .widget<GestureDetector>(
        find.byWidgetPredicate((widget) => widget is GestureDetector && widget.onVerticalDragEnd != null).first,
      )
      .onTap!();

  // El tamaño con que se pinta la cifra del reloj.
  double clockSize(WidgetTester tester) => [
    for (final element in find.textContaining(RegExp(r'^\d+:\d\d\.\d\d$')).evaluate())
      if ((element.widget as Text).style?.fontSize == ChronoText.clock.fontSize)
        (element.renderObject! as RenderParagraph).textScaler.scale(ChronoText.clock.fontSize!) *
            element.renderObject!.getTransformTo(null).entry(0, 0),
  ].single;

  double tableScale(WidgetTester tester) =>
      tester.renderObject(find.byType(LapsTable)).getTransformTo(null).entry(0, 0);

  // Nada encima de nada: el reparto es propio y no avisa solo si algo se monta.
  void ordered(WidgetTester tester, {bool laps = false}) {
    final track = tester.getRect(find.byType(TrackView));
    final strip = tester.getRect(find.byType(GestureStrip));
    final digits = tester.getRect(
      find.byWidgetPredicate((widget) => widget is Text && widget.style?.fontSize == ChronoText.clock.fontSize),
    );
    expect(digits.top, greaterThan(track.bottom));
    if (laps) {
      final table = tester.getRect(find.byType(LapsTable));
      expect(table.top, greaterThanOrEqualTo(digits.bottom));
      expect(table.bottom, lessThanOrEqualTo(strip.top));
    } else {
      expect(digits.bottom, lessThan(strip.top));
    }
    expect(tester.takeException(), isNull);
  }

  final full = ChronoText.clock.fontSize! - 0.1;

  for (final size in const [Size(360, 640), Size(360, 780), Size(390, 844)]) {
    final name = '${size.width.round()} × ${size.height.round()}';

    testWidgets('$name: en reposo, con 3 agendados de hoy y alguien en vivo, el reloj va completo', (tester) async {
      await open(tester, size, today: 3, live: true);
      expect(find.byType(ChronoTodayChip), findsOneWidget);
      expect(find.byType(LiveNowChip), findsOneWidget);
      expect(clockSize(tester), greaterThanOrEqualTo(full));
      ordered(tester);
      await tester.pumpWidget(const SizedBox());
      await settle(tester, 3);
    });

    testWidgets('$name: con el agendado cargado, el reloj va completo y la pista no cambia con cada lapso', (
      tester,
    ) async {
      await open(tester, size, today: 1);
      container(tester)
          .read(chronoRequestProvider.notifier)
          .send(ChronoRequest(scheduled: container(tester).read(todayScheduledProvider).single));
      await settle(tester);
      expect(find.byType(ChronoScheduledChip), findsOneWidget);
      expect(clockSize(tester), greaterThanOrEqualTo(full));
      ordered(tester);

      act(tester);
      await tester.pump();
      final track = tester.getSize(find.byType(TrackView));
      for (var lap = 0; lap < 7; lap++) {
        clock.advance(12340);
        act(tester);
        await tester.pump();
        expect(tester.getSize(find.byType(TrackView)), track);
        expect(clockSize(tester), greaterThanOrEqualTo(full));
        ordered(tester, laps: true);
      }
      if (size.height > 700) expect(tableScale(tester), greaterThan(0.6));
      await tester.pumpWidget(const SizedBox());
      await settle(tester, 3);
    });
  }

  testWidgets('sin comunicación, con su franja arriba, el reloj también va completo', (tester) async {
    await open(tester, const Size(360, 780), today: 3, live: true, online: false);
    expect(container(tester).read(connectivityProvider).isDown, isTrue);
    expect(clockSize(tester), greaterThanOrEqualTo(full));
    ordered(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await settle(tester);
    await tester.pumpWidget(const SizedBox());
    await settle(tester, 3);
  });

  testWidgets('en los dos idiomas y con la letra grande, ningún texto de la pantalla ni de sus hojas se corta', (
    tester,
  ) async {
    for (final lang in ['es', 'en']) {
      for (final text in [1.0, 1.3, 2.0]) {
        await open(tester, const Size(360, 780), today: 3, live: true, text: text, lang: lang);
        ordered(tester);
        expect(clockSize(tester), greaterThanOrEqualTo(full), reason: '$lang $text');
        for (final (chip, sheet) in [(ChronoTodayChip, ChronoTodaySheet), (LiveNowChip, LiveNowSheet)]) {
          expect(textProblems(tester, find.byType(chip)), isEmpty, reason: '$lang $text');
          await tester.tap(find.byType(chip));
          await settle(tester);
          expect(textProblems(tester, find.byType(sheet)), isEmpty, reason: '$lang $text');
          expect(tester.takeException(), isNull, reason: '$lang $text');
          Navigator.of(tester.element(find.byType(sheet))).pop();
          await settle(tester);
        }
        await tester.pumpWidget(const SizedBox());
        await settle(tester, 3);
      }
    }
  });
}

// Siempre con conexión: la subida de los agendados no tiene respuesta aquí, y la franja de «sin comunicación» tiene su propia prueba.
class _Online extends ConnectivityController {
  @override
  NetworkStatus build() => NetworkStatus.online;

  @override
  void reportFailure(ApiFailure failure) {}
}
