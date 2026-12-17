import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/features/calendar/calendar_screen.dart';
import 'package:eworkout/features/calendar/reminders/reminder_plan.dart';
import 'package:eworkout/features/calendar/reminders/reminder_scheduler.dart';
import 'package:eworkout/features/calendar/reminders/reminders_controller.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/chrono_scheduled.dart';
import 'package:eworkout/features/workouts/workouts_providers.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// Los recordatorios del agendado (fase 6; 360_RECORDATORIOS_20261210 y su maqueta, aprobada el 10-Dic): 5 minutos antes y a la
// hora para toda la gente del caballo (Luis, 12-Dic), conciliados con lo que tiene el sistema; la hoja previa una vez; tocar abre el cronómetro a quien
// agendó y el Calendario a los demás.
void main() {
  final l10n = AppLocalizationsEs();

  String at(DateTime day, int hour) =>
      '${day.toIso8601String().substring(0, 10)}T${hour.toString().padLeft(2, '0')}:00:00';

  // w3: un agendado dentro de 40 días a las 7:00; w4: uno de ayer, que ya no se recuerda.
  Future<TestPhone> open(
    WidgetTester tester, {
    String accessType = 'Owner',
    bool asked = true,
    String createdBy = 'user-1',
    List<Map<String, Object?>> more = const [],
    void Function(TestPhone phone)? prepare,
  }) async {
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
          workoutChange(
            id: 'w3',
            date: at(today.add(const Duration(days: 40)), 7),
            createdBy: createdBy,
            isCalendar: 1,
            laps: const [],
          ),
          workoutChange(id: 'w4', date: at(today.subtract(const Duration(days: 1)), 7), isCalendar: 1, laps: const []),
          ...more,
        ]),
      ),
    ]);
    prepare?.call(phone);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, 'ew2_remindersAsked': asked});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ChronometerHomeScreen)));

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => container(tester).read(remindersControllerProvider).settled);
    await tester.pumpAndSettle();
  }

  Future<void> goCalendar(WidgetTester tester) async {
    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navCalendar).last);
    await tester.pumpAndSettle();
  }

  test('el id es estable y el payload lleva la llave del agendado', () {
    expect(reminderId('w3', ReminderKind.soon), reminderId('w3', ReminderKind.soon));
    expect(reminderId('w3', ReminderKind.soon), isNot(reminderId('w3', ReminderKind.now)));
    expect(reminderId('w3', ReminderKind.now), greaterThanOrEqualTo(0));
    final reminder = PlannedReminder(
      id: 1,
      key: 'sesion-1',
      kind: ReminderKind.now,
      at: DateTime.utc(2026, 12, 11, 12),
      title: 't',
      body: 'b',
      exact: false,
    );
    expect(PlannedReminder.keyOf(reminder.payload), 'sesion-1');
    expect(PlannedReminder.keyOf('otro|w3'), isNull, reason: 'lo que no es nuestro no se toca');
  });

  testWidgets('el Owner: 5 minutos antes y a la hora del agendado futuro; el de ayer, nada', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    final scheduled = phone.reminders.scheduled.values.toList()..sort((a, b) => a.at.compareTo(b.at));
    expect(scheduled, hasLength(2));
    expect({for (final reminder in scheduled) reminder.key}, {'w3'});
    expect(scheduled.first.kind, ReminderKind.soon);
    expect(scheduled.first.title, l10n.reminderSoonTitle);
    expect(scheduled.last.title, l10n.reminderNowTitle);
    expect(scheduled.last.at.difference(scheduled.first.at), reminderLead);
    expect(scheduled.first.body, contains('Luna Tormenta'));
  });

  testWidgets('borrar el agendado cancela sus avisos', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    expect(phone.reminders.scheduled, hasLength(2));
    await tester.runAsync(() => container(tester).read(workoutsActionsProvider).delete('w3'));
    await tester.pump();
    await settle(tester);
    expect(phone.reminders.scheduled, isEmpty);
    expect(phone.reminders.cancelled, hasLength(2));
    // Que termine la subida del borrado.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('el Guest también los recibe (Luis, 12-Dic); el bloqueado, no', (tester) async {
    final phone = await open(tester, accessType: 'Guest', createdBy: 'u9');
    await settle(tester);
    expect(phone.reminders.scheduled, hasLength(2));
    expect(phone.reminders.scheduled.values.first.body, contains('Luna Tormenta'));
  });

  testWidgets('sin acceso activo al caballo, ningún recordatorio', (tester) async {
    final phone = await open(tester, accessType: 'Blocked', createdBy: 'u9');
    await settle(tester);
    expect(phone.reminders.scheduled, isEmpty);
  });

  testWidgets('tocar el aviso de uno que agendó otro abre el Calendario, no el cronómetro', (tester) async {
    final phone = await open(tester, createdBy: 'u9');
    await settle(tester);
    phone.reminders.onTap!(phone.reminders.scheduled.values.first.payload);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.byType(ChronoScheduledChip), findsNothing);

    // Antes de su hora no se cronometra (la regla del agendador con la hora, Luis 16-Dic): se ve, sin botón, con la línea.
    final waits = l10n.scheduledWaits('Ana Rojas', '');
    expect(find.textContaining(waits.substring(0, waits.indexOf('.') + 1)), findsOneWidget);
    await tester.tap(find.textContaining('Luna Tormenta').last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.scheduledRunTitle), findsNothing);
    expect(find.byType(CalendarScreen), findsOneWidget);
  });

  testWidgets('uno que agendó otro, ya pasada su hora: pregunta, dice que pasó la hora, y «Sí, cronometrar» lo abre', (
    tester,
  ) async {
    final today = DateUtils.dateOnly(DateTime.now());
    await open(
      tester,
      more: [
        // Hoy a las 0:00: su hora ya pasó y sigue siendo de hoy.
        workoutChange(id: 'w5', date: at(today, 0), createdBy: 'u9', isCalendar: 1, laps: const []),
      ],
    );
    await settle(tester);
    await goCalendar(tester);
    expect(find.textContaining(l10n.scheduledWaits('Ana Rojas', '').split('.').first), findsNothing);
    // Tocarlo pregunta; «Cancelar» no hace nada y «Sí, cronometrar» lo abre.
    await tester.tap(find.textContaining('Luna Tormenta').last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.scheduledRunTitle), findsOneWidget);
    expect(find.textContaining(l10n.scheduledRunBy('Ana Rojas')), findsOneWidget);
    expect(find.textContaining(l10n.scheduledLate('Ana Rojas')), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarScreen), findsOneWidget);
    await tester.tap(find.textContaining('Luna Tormenta').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.scheduledRunConfirm));
    await tester.pumpAndSettle();
    expect(find.byType(ChronoScheduledChip), findsOneWidget);
  });

  testWidgets('quien no agenda: la hoja sale una vez, con el cronómetro en reposo; «Permitir» pide el permiso', (
    tester,
  ) async {
    final phone = await open(tester, asked: false);
    await settle(tester);
    expect(find.text(l10n.reminderAskTitle), findsOneWidget);
    await tester.tap(find.text(l10n.reminderAskAllow));
    await tester.pumpAndSettle();
    expect(phone.reminders.requests, 1);
    expect(phone.preferences.remindersAsked, isTrue);
    expect(find.text(l10n.reminderAskTitle), findsNothing);
    // En el Calendario ya no vuelve a salir.
    await goCalendar(tester);
    expect(find.text(l10n.reminderAskTitle), findsNothing);
  });

  testWidgets('con el permiso ya dado, la hoja no sale', (tester) async {
    final phone = await open(
      tester,
      asked: false,
      prepare: (phone) => phone.reminders.accessValue = ReminderAccess.granted,
    );
    await settle(tester);
    await goCalendar(tester);
    expect(find.text(l10n.reminderAskTitle), findsNothing);
    expect(phone.reminders.requests, 0);
  });

  testWidgets('tocar el aviso del que agendé yo abre el cronómetro con el agendado', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    await goCalendar(tester);
    final payload = phone.reminders.scheduled.values.first.payload;
    phone.reminders.onTap!(payload);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.byType(ChronometerHomeScreen), findsOneWidget);
    expect(find.byType(ChronoScheduledChip), findsOneWidget);
  });
}
