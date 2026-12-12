import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/calendar/reminders/reminder_plan.dart';
import 'package:eworkout/features/calendar/reminders/reminders_controller.dart';
import 'package:eworkout/features/chronometer/widgets/chrono_scheduled.dart';
import 'package:eworkout/features/notifications/app_icon_badge.dart';
import 'package:eworkout/features/notifications/push_service.dart';
import 'package:eworkout/features/workouts/screens/workouts_screen.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// El push del servidor (fase 6, tramo 3b; 360_PUSH_20261211 y su maqueta, aprobada el 11-Dic): el FID con el permiso dado (el token de
// la 2.3.1 lo borra el API), el aviso corto con la app abierta y el toque que abre el agendado o el trabajo.
void main() {
  final l10n = AppLocalizationsEs();

  String at(DateTime day, int hour) =>
      '${day.toIso8601String().substring(0, 10)}T${hour.toString().padLeft(2, '0')}:00:00';

  // w3: un agendado de Luna Tormenta dentro de 40 días a las 7:00; w5: un trabajo hecho ayer.
  Future<TestPhone> open(
    WidgetTester tester, {
    PushPermission permission = PushPermission.granted,
    Map<String, Object> preferences = const {},
    void Function(TestPhone phone)? prepare,
    AppIconBadge? badge,
  }) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.push.current = permission;
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([
          horseChange(id: 'h1', name: 'Luna Tormenta'),
          workoutChange(id: 'w3', date: at(today.add(const Duration(days: 40)), 7), isCalendar: 1, laps: const []),
          workoutChange(id: 'w5', date: at(today.subtract(const Duration(days: 1)), 9)),
        ]),
      ),
    ]);
    prepare?.call(phone);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, ...preferences},
      extraOverrides: [if (badge != null) appIconBadgeProvider.overrideWithValue(badge)],
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() async {
      await container(tester).read(remindersControllerProvider).settled;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
  }

  PushMessage message(String type, String id, {String date = '2026-12-12 06:30:00', String? idNotification}) =>
      PushMessage.fromData({
        'typeElement': type,
        'idNotification': ?idNotification,
        'workoutId': id,
        'idHorse': 'h1',
        'horseName': 'Luna Tormenta',
        type == PushType.scheduled ? 'scheduledByName' : 'executedByName': 'Karla Mora',
        type == PushType.scheduled ? 'scheduledDate' : 'executedDate': date,
      }, title: 'Workout Scheduled');

  String location(WidgetTester tester) =>
      container(tester).read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

  testWidgets('con el permiso dado: registra el teléfono y guarda el FID', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    expect(phone.push.registers, 1);
    final saved = phone.api.calls('PUT /me/push-token');
    expect(saved, hasLength(1));
    expect(saved.single.data, {'fcmToken': phone.push.fid});
    // Firebase lo renueva: se guarda otra vez.
    phone.push.refresh.add('zYxWvUtSrQpOnMlKjIhGfE');
    await settle(tester);
    expect(phone.api.calls('PUT /me/push-token'), hasLength(2));
  });

  testWidgets('sin permiso no registra; «Permitir» en la hoja única lo registra', (tester) async {
    final phone = await open(tester, permission: PushPermission.unknown, preferences: {'ew2_remindersAsked': false});
    await settle(tester);
    expect(phone.push.registers, 0);
    expect(find.text(l10n.reminderAskTitle), findsOneWidget);
    expect(find.text(l10n.reminderAskBody), findsOneWidget);
    // El sistema concede: el mismo permiso sirve para los dos.
    phone.push.current = PushPermission.granted;
    await tester.tap(find.text(l10n.reminderAskAllow));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(phone.reminders.requests, 1);
    expect(phone.push.registers, 1);
    expect(phone.api.calls('PUT /me/push-token'), hasLength(1));
  });

  testWidgets('con la app abierta: sincroniza y muestra el aviso corto en español con «Abrir»', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    final pulls = phone.api.calls('GET /sync/changes').length;
    phone.push.foregroundMessages.add(message(PushType.scheduled, 'w3'));
    await tester.pump();
    await settle(tester);
    expect(phone.api.calls('GET /sync/changes').length, greaterThan(pulls));
    expect(find.textContaining('Karla Mora agendó un trabajo · Luna Tormenta'), findsOneWidget);
    expect(find.text(l10n.reminderOpen), findsOneWidget);
  });

  testWidgets('tocar «Workout Scheduled» abre el Calendario: lo agendó otro (Luis, 12-Dic)', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    phone.push.openedMessages.add(message(PushType.scheduled, 'w3'));
    await tester.pump();
    await settle(tester);
    expect(location(tester), startsWith(AppRoutes.calendar));
    expect(find.byType(ChronoScheduledBand), findsNothing);
  });

  testWidgets('tocar «Workout Completed» abre ese trabajo en el carrusel', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    phone.push.openedMessages.add(message(PushType.executed, 'w5'));
    await tester.pump();
    await settle(tester);
    final screen = tester.widget<WorkoutsScreen>(find.byType(WorkoutsScreen));
    expect((screen.idHorse, screen.initialId), ('h1', 'w5'));
  });

  testWidgets('un aviso que no es de un trabajo: el texto del API, sin «Abrir» y sin navegar', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    final before = location(tester);
    phone.push.foregroundMessages.add(
      PushMessage.fromData({'type': 'manual_notification'}, title: 'Hello riders', body: 'New season'),
    );
    await tester.pump();
    await settle(tester);
    expect(find.text('Hello riders · New season'), findsOneWidget);
    expect(find.text(l10n.reminderOpen), findsNothing);
    phone.push.openedMessages.add(PushMessage.fromData({'type': 'manual_notification'}));
    await tester.pump();
    await settle(tester);
    expect(location(tester), before);
  });

  test('el canal de la 2.5 va en la firma del recordatorio: los del canal viejo se reprograman', () {
    expect(reminderChannelId, 'equitime_avisos');
    expect(legacyReminderChannels, contains('equitime_chronometer_id'));
  });

  testWidgets('el canal se prepara al conciliar, con su nombre en el idioma de la app', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    expect(phone.reminders.channels, isNotEmpty);
    expect(phone.reminders.channels.first, l10n.reminderChannel);
  });

  testWidgets('el payload del API: «Unassigned» no se muestra y la fecha es la del lugar', (tester) async {
    final parsed = PushMessage.fromData({
      'typeElement': PushType.executed,
      'workoutId': 'w9',
      'horseName': 'Unassigned',
      'executedByName': 'Iván Solís',
      'executedDate': '2026-12-11 09:20:00',
    });
    expect(parsed.known, isTrue);
    expect(parsed.horseName, isEmpty);
    expect(parsed.byName, 'Iván Solís');
    expect(parsed.date, DateTime(2026, 12, 11, 9, 20));
    expect(PushMessage.fromData({'typeElement': 'stream_start', 'workoutId': 'w1'}).known, isFalse);
  });

  testWidgets('tocar el push marca leída su fila de la bandeja (tramo 3c) y recuenta', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) {
        phone.api.on('POST /notifications/notif_abc/read', [const FakeReply(204, <String, Object>{})]);
      },
    );
    await settle(tester);
    final counts = phone.api.calls('GET /notifications/unread-count').length;
    phone.push.openedMessages.add(message(PushType.executed, 'w5', idNotification: 'notif_abc'));
    await tester.pump();
    await settle(tester);
    expect(phone.api.calls('POST /notifications/notif_abc/read'), hasLength(1));
    expect(phone.api.calls('GET /notifications/unread-count').length, greaterThan(counts));
    // Y abre lo mismo que antes.
    expect(find.byType(WorkoutsScreen), findsOneWidget);
  });

  testWidgets('sin `idNotification` (un aviso del API 1) no marca nada', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    phone.push.openedMessages.add(message(PushType.executed, 'w5'));
    await tester.pump();
    await settle(tester);
    expect(phone.api.requests.where((request) => request.path.endsWith('/read')), isEmpty);
  });

  testWidgets('con la app abierta, el aviso recuenta el número de Más', (tester) async {
    final phone = await open(tester);
    await settle(tester);
    final counts = phone.api.calls('GET /notifications/unread-count').length;
    phone.push.foregroundMessages.add(message(PushType.scheduled, 'w3'));
    await tester.pump();
    await settle(tester);
    expect(phone.api.calls('GET /notifications/unread-count').length, greaterThan(counts));
  });

  testWidgets('el número del ícono es el de avisos sin leer: cero si no hay, y sin respuesta no se toca', (tester) async {
    final badge = _FakeBadge();
    final phone = await open(
      tester,
      badge: badge,
      prepare: (phone) => phone.api.on('GET /notifications/unread-count', [
        FakeReply(200, {'unread': 0}),
        FakeReply(200, {'unread': 2}),
        FakeReply.error(500, 'INTERNAL_ERROR'),
      ]),
    );
    await settle(tester);
    expect(badge.values, [0], reason: 'el «1» pegado del iPhone de Luis, 12-Dic');
    phone.push.foregroundMessages.add(message(PushType.executed, 'w5'));
    await tester.pump();
    await settle(tester);
    expect(badge.values.last, 2);
    phone.push.foregroundMessages.add(message(PushType.executed, 'w5'));
    await tester.pump();
    await settle(tester);
    expect(badge.values.last, 2);
  });
}

class _FakeBadge extends AppIconBadge {
  final values = <int>[];

  @override
  Future<void> set(int count) async => values.add(count);
}
