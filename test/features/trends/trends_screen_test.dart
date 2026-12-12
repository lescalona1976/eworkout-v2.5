import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/design/widgets/charts/app_lap_bar.dart';
import 'package:eworkout/features/trends/horse_trends_tab.dart';
import 'package:eworkout/features/trends/trends_screen.dart';
import 'package:eworkout/features/trends/trends_widgets.dart';
import 'package:eworkout/features/workouts/screens/workouts_screen.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// Las dos pantallas de Tendencias (maqueta del 12-Dic): el periodo que se recuerda, tocar un tiempo, los vacíos, la ficha y quién ve qué.
void main() {
  final l10n = AppLocalizationsEs();

  List<Map<String, Object?>> laps(List<double> seconds) {
    var total = 0;
    return [
      for (final (index, value) in seconds.indexed)
        {
          'lap': index + 1,
          'timeMs': (value * 1000).round(),
          'totalMs': total += (value * 1000).round(),
          'speedMph': null,
        },
    ];
  }

  String ago(int days) => DateTime.now().subtract(Duration(days: days, hours: 1)).toIso8601String().substring(0, 19);

  final fast = laps([13, 12.5, 12.25, 12, 11.75, 14]);
  final slow = laps([14, 13, 13, 13, 13]);
  final broken = laps([0.2, 12, 12, 12, 12]);

  List<Map<String, Object?>> works() => [
    workoutChange(id: 'w1', date: ago(2), laps: slow),
    workoutChange(id: 'w2', date: ago(20), laps: fast),
    workoutChange(id: 'w3', date: ago(25), laps: broken),
    workoutChange(id: 'w4', date: ago(3), idHorse: null, createdBy: 'user-1', laps: laps([12.9, 13, 13, 13, 13])),
    workoutChange(id: 'w5', date: ago(-2), isCalendar: 1, laps: const []),
  ];

  Future<TestPhone> start(
    WidgetTester tester, {
    String accessType = 'Owner',
    List<Map<String, Object?>>? changes,
    String? period,
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([horseChange(id: 'h1', name: 'Luna Tormenta', accessType: accessType), ...changes ?? works()]),
      ),
    ]);
    await phone.pump(
      tester,
      brightness: brightness,
      preferenceValues: {'ew2_onboarding': false, 'ew2_trendPeriod': ?period},
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  Future<void> openTab(WidgetTester tester) async {
    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navTrends).last);
    await tester.pumpAndSettle();
    expect(find.byType(TrendsScreen), findsOneWidget);
  }

  Future<void> openHorse(WidgetTester tester) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.horseDetail('h1', tab: 'trends'));
    await tester.pumpAndSettle();
    expect(find.byType(HorseTrendsTab), findsOneWidget);
  }

  Finder screen(String text) => find.descendant(of: find.byType(TrendsScreen), matching: find.text(text));
  Finder ficha(String text) => find.descendant(of: find.byType(HorseTrendsTab), matching: find.text(text));

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('abre en 90 días: los mejores tiempos, los que no cuentan y el agendado del resumen', (tester) async {
    await start(tester);
    await openTab(tester);
    expect(screen(l10n.trendsWorkoutCount(4)), findsOneWidget);
    // Primeros 200: 12.90, del trabajo sin caballo; el de 0.2 no cuenta.
    expect(screen('12.90'), findsOneWidget);
    expect(screen(l10n.workoutNoHorse), findsOneWidget);
    expect(screen('11.75'), findsOneWidget);
    expect(screen(l10n.trendsIgnored(1)), findsOneWidget);
    // 4 trabajos, 1 caballo, 1 agendado de hoy en adelante y 1 activo.
    expect(screen('1'), findsWidgets);

    await tapOn(tester, screen(l10n.trendsWhy));
    expect(find.text(l10n.trendsWhyLapTitle), findsOneWidget);
    await tester.tap(find.text(l10n.trendsGotIt));
    await tester.pumpAndSettle();
    expect(find.text(l10n.trendsWhyLapTitle), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cambiar el periodo recalcula y se recuerda', (tester) async {
    final phone = await start(tester);
    await openTab(tester);
    await tester.tap(screen(l10n.trendsPeriod7));
    await tester.pumpAndSettle();
    expect(screen(l10n.trendsWorkoutCount(2)), findsOneWidget);
    expect(screen('11.75'), findsNothing);
    expect(screen(l10n.trendsIgnored(1)), findsNothing);
    expect(phone.preferences.trendPeriod, 'days7');
  });

  testWidgets('tocar un tiempo abre ese trabajo en el carrusel', (tester) async {
    await start(tester);
    await openTab(tester);
    await tapOn(tester, screen('11.75'));
    expect(tester.widget<WorkoutsScreen>(find.byType(WorkoutsScreen)).initialId, 'w2');
    expect(tester.widget<WorkoutsScreen>(find.byType(WorkoutsScreen)).idHorse, 'h1');
  });

  testWidgets('sin trabajos en el periodo ofrece «Ver todo»', (tester) async {
    await start(
      tester,
      period: 'days7',
      changes: [workoutChange(id: 'w1', date: ago(40), laps: slow)],
    );
    await openTab(tester);
    expect(screen(l10n.trendsEmptyDays(7)), findsOneWidget);
    await tapOn(tester, screen(l10n.trendsSeeAll));
    expect(screen(l10n.trendsWorkoutCount(1)), findsOneWidget);
  });

  testWidgets('cuenta nueva: la frase y el botón al cronómetro', (tester) async {
    await start(tester, changes: const []);
    await openTab(tester);
    expect(screen(l10n.trendsNewTitle), findsOneWidget);
    expect(screen(l10n.trendsSummary), findsNothing);
    await tapOn(tester, screen(l10n.trendsChronometer));
    expect(find.byType(TrendsScreen).hitTestable(), findsNothing);
  });

  testWidgets('la ficha: el mejor, el promedio y los últimos de la distancia, cada uno con sus lapsos', (tester) async {
    await start(tester);
    await openHorse(tester);
    expect(ficha(l10n.trendsDistanceChip('5F', 3)), findsOneWidget);
    // 61.50 y 66.00: el promedio, 63.75. El de 0.2 no cuenta, pero sale en la lista con su razón.
    expect(ficha('1:03.75'), findsOneWidget);
    expect(ficha(l10n.trendsLastOf(3, '5F')), findsOneWidget);
    expect(find.byType(AppLapBar), findsNWidgets(3));
    expect(ficha(l10n.trendsTagIgnored), findsOneWidget);
    expect(ficha(l10n.trendsReasonLap(1, '0.20')), findsOneWidget);
    expect(ficha(l10n.trendsLegendLow), findsOneWidget);
    // El bloque de 0.2 s conserva el ancho en que se lee.
    expect(ficha('0.20'), findsOneWidget);
    expect(tester.getSize(ficha('0.20')).width, greaterThan(0));
    expect(ficha(l10n.trendsBestTag), findsOneWidget);
    // Los tiempos de la derecha, en columna: con la marca «Mejor» y sin ella.
    final times = find.descendant(
      of: find.ancestor(of: find.byType(AppLapBar), matching: find.byType(TrendCard)),
      matching: find.textContaining('1:0'),
    );
    expect(times, findsNWidgets(2));
    expect(tester.getTopRight(times.first).dx, tester.getTopRight(times.last).dx);
    expect(tester.takeException(), isNull);

    await tapOn(tester, find.byType(AppLapBar).at(1));
    expect(tester.widget<WorkoutsScreen>(find.byType(WorkoutsScreen)).initialId, 'w2');
  });

  testWidgets('la ficha, si ninguno cuenta: lo explica en vez de dejar los huecos', (tester) async {
    await start(
      tester,
      changes: [workoutChange(id: 'w3', date: ago(5), laps: broken)],
    );
    await openHorse(tester);
    expect(ficha(l10n.trendsNotice('5F')), findsOneWidget);
    // Lo que causó el cambio (Luis, 12-Dic): el trabajo se ve, y no quedan rayas.
    expect(find.byType(AppLapBar), findsOneWidget);
    expect(ficha(l10n.trendsTagIgnored), findsOneWidget);
    expect(ficha(l10n.horseStatNone), findsNothing);
    expect(find.byType(TrendBestTimesCard), findsNothing);
    expect(ficha(l10n.trendsWhy), findsNothing);

    await tapOn(tester, ficha(l10n.trendsWhyTitle));
    expect(find.text(l10n.trendsWhyLapTitle), findsOneWidget);
    await tester.tap(find.text(l10n.trendsGotIt));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byType(AppLapBar));
    expect(tester.widget<WorkoutsScreen>(find.byType(WorkoutsScreen)).initialId, 'w3');
  });

  testWidgets('la ficha, el que no llegó a la raya: su marca, sin tiempo, y sus primeros lapsos sí valen', (
    tester,
  ) async {
    await start(
      tester,
      changes: [
        workoutChange(id: 'w3', date: ago(5), laps: broken),
        workoutChange(id: 'w6', date: ago(6), laps: laps([12.9, 12.4, 12.6])),
      ],
    );
    await openHorse(tester);
    expect(ficha(l10n.trendsNoticeMany(2, '5F')), findsOneWidget);
    expect(ficha(l10n.trendsTagShort), findsOneWidget);
    expect(ficha(l10n.trendsReasonShort(3, 5)), findsOneWidget);
    expect(ficha('25.30'), findsOneWidget);
    expect(ficha(l10n.trendsIgnored(1)), findsOneWidget);
  });

  testWidgets('lapsos muy cortos y muchos, con la letra grande: las barras caben', (tester) async {
    await start(
      tester,
      textScale: 1.5,
      changes: [
        workoutChange(id: 'w1', date: ago(2), laps: fast),
        workoutChange(id: 'w2', date: ago(3), laps: laps([1.6, 1.5, 0, 1.2, 1.1, 1])),
        workoutChange(id: 'w3', date: ago(4), laps: laps([for (var i = 0; i < 14; i++) i.isEven ? 2 : 12])),
      ],
    );
    await openHorse(tester);
    expect(find.byType(AppLapBar), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('el Guest ve su aviso y, sin trabajos, no se le ofrece el cronómetro', (tester) async {
    await start(tester, accessType: 'Guest', changes: const []);
    await openHorse(tester);
    expect(ficha(l10n.trendsHorseNewTitle), findsOneWidget);
    expect(ficha(l10n.trendsChronometer), findsNothing);
  });

  testWidgets('el bloqueado no entra en Tendencias con ese caballo', (tester) async {
    await start(tester, accessType: 'Blocked');
    await openTab(tester);
    // Solo queda el trabajo propio sin caballo.
    expect(find.descendant(of: find.byType(TrendsScreen), matching: find.text('Luna Tormenta')), findsNothing);
  });

  testWidgets('en oscuro y con la letra grande, las dos caben', (tester) async {
    await start(tester, brightness: Brightness.dark, textScale: 1.5);
    await openTab(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await openHorse(tester);
    await tester.ensureVisible(find.byType(TrendBestTimesCard).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
