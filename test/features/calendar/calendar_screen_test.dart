import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/design/widgets/app_month_calendar.dart';
import 'package:eworkout/features/calendar/calendar_screen.dart';
import 'package:eworkout/features/calendar/scheduled_widgets.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// La pestaña Calendario (fase 6; maqueta del programado, entrega 2): los filtros con su número, el día de hoy con el agendado
// y el hecho, Mes / Semana que se recuerda, y el Guest sin «Agendar».
void main() {
  final l10n = AppLocalizationsEs();

  String at(DateTime day, int hour) =>
      '${day.toIso8601String().substring(0, 10)}T${hour.toString().padLeft(2, '0')}:00:00';

  Future<TestPhone> open(WidgetTester tester, {String accessType = 'Owner', bool asked = true}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([
          horseChange(id: 'h1', name: 'Luna Tormenta', accessType: accessType),
          workoutChange(id: 'w1', date: at(today, 6)),
          workoutChange(id: 'w2', date: at(today, 19), isCalendar: 1, laps: const []),
          workoutChange(id: 'w3', date: at(today.add(const Duration(days: 40)), 7), isCalendar: 1, laps: const []),
        ]),
      ),
    ]);
    // La hoja de los recordatorios ya salió (se prueba aparte, en recordatorios).
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, 'ew2_remindersAsked': asked});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navCalendar).last);
    await tester.pumpAndSettle();
    return phone;
  }

  testWidgets('hoy: el agendado punteado y el hecho con su tiempo; los filtros cuentan y filtran', (tester) async {
    await open(tester);
    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.text(l10n.calendarFilterAll(3)), findsOneWidget);
    expect(find.text(l10n.calendarFilterDone(1)), findsOneWidget);
    expect(find.text(l10n.calendarFilterScheduled(2)), findsOneWidget);
    expect(find.text(l10n.calendarDayCount(2)), findsOneWidget);
    expect(find.byType(ScheduledCard), findsOneWidget);
    expect(find.text(l10n.horseWorkoutTotal.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.scheduleAction), findsOneWidget);

    await tester.tap(find.text(l10n.calendarFilterScheduled(2)));
    await tester.pumpAndSettle();
    expect(find.byType(ScheduledCard), findsOneWidget);
    expect(find.text(l10n.horseWorkoutTotal.toUpperCase()), findsNothing);
    expect(find.text(l10n.calendarDayCount(1)), findsOneWidget);

    await tester.tap(find.text(l10n.calendarFilterDone(1)));
    await tester.pumpAndSettle();
    expect(find.byType(ScheduledCard), findsNothing);
    expect(find.text(l10n.horseWorkoutTotal.toUpperCase()), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mes / Semana cambia el formato y se recuerda', (tester) async {
    final phone = await open(tester);
    AppMonthCalendar calendar() => tester.widget(find.byType(AppMonthCalendar));
    expect(calendar().week, isFalse);
    await tester.tap(find.text(l10n.calendarMonth));
    await tester.pumpAndSettle();
    expect(calendar().week, isTrue);
    expect(phone.preferences.calendarWeek, isTrue);
  });

  testWidgets('el Guest ve el calendario de sus caballos, sin «Agendar» ni el botón al cronómetro', (tester) async {
    await open(tester, accessType: 'Guest');
    expect(find.byType(ScheduledCard), findsOneWidget);
    expect(find.text(l10n.scheduleAction), findsNothing);
    expect(find.bySemanticsLabel(RegExp(l10n.scheduledRun)), findsNothing);
  });
}
