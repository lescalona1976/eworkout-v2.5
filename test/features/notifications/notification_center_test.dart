import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/design/widgets/app_sheet.dart';
import 'package:eworkout/features/notifications/notification_center_screen.dart';
import 'package:eworkout/features/notifications/notifications_providers.dart';
import 'package:eworkout/features/notifications/push_service.dart';
import 'package:eworkout/features/workouts/screens/workouts_screen.dart';
import 'package:eworkout/features/workouts/workout_labels.dart';
import 'package:eworkout/features/workouts/workouts_providers.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// La bandeja «Notificaciones» (tramo 3c; 360_BANDEJA_20261211 y su maqueta, aprobada el 11-Dic), como las pruebas del centro de
// avisos de eAuction 2.0: el número en Más, la lista en español, marcar todas, tocar, deslizar con «Deshacer», Archivadas,
// cargar al bajar y sin red.
void main() {
  final l10n = AppLocalizationsEs();

  String at(DateTime day, int hour) =>
      '${day.toIso8601String().substring(0, 10)}T${hour.toString().padLeft(2, '0')}:00:00';

  Map<String, Object?> notice(
    String id, {
    String type = PushType.executed,
    String workoutId = 'w5',
    bool read = false,
    String title = 'Workout Completed',
    String body = '',
    String? photoUrl,
  }) {
    final data = switch (type) {
      PushType.executed => {
        'typeElement': type,
        'workoutId': workoutId,
        'idHorse': 'h1',
        'horseName': 'Luna Tormenta',
        'executedByName': 'Iván Solís',
        'executedDate': '2026-12-09 07:10:00',
      },
      PushType.scheduled => {
        'typeElement': type,
        'workoutId': workoutId,
        'idHorse': 'h1',
        'horseName': 'Luna Tormenta',
        'scheduledByName': 'Karla Mora',
        'scheduledDate': '2026-12-12 06:30:00',
      },
      _ => {'type': 'manual_notification', 'sentBy': 'office'},
    };
    return {
      'id': id,
      'type': type == PushType.executed || type == PushType.scheduled ? type : 'general',
      'title': title,
      'body': body,
      'photoUrl': photoUrl,
      'data': data,
      'sentAt': DateTime.now().toUtc().toIso8601String(),
      'read': read,
      'archived': false,
    };
  }

  Map<String, Object?> page(List<Map<String, Object?>> items, {int? total, int unread = 0, int number = 1}) => {
    'total': total ?? items.length,
    'unread': unread,
    'page': number,
    'pageSize': 50,
    'data': items,
  };

  // Con sesión y los trabajos del teléfono: h1 Luna Tormenta, w3 agendado dentro de 40 días y w5 hecho ayer.
  Future<TestPhone> open(WidgetTester tester, {void Function(TestPhone phone)? prepare, String? route}) async {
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
          horseChange(id: 'h1', name: 'Luna Tormenta'),
          workoutChange(id: 'w3', date: at(today.add(const Duration(days: 40)), 7), isCalendar: 1, laps: const []),
          workoutChange(id: 'w5', date: at(today.subtract(const Duration(days: 1)), 9)),
        ]),
      ),
    ]);
    prepare?.call(phone);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    if (route != null) {
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first)).read(routerProvider).go(route);
      await tester.pumpAndSettle();
    }
    return phone;
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

  // Las llamadas al API van con tiempo real: se les da un momento.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Finder unreadDots() => find.byKey(const ValueKey('notif-unread-dot'));

  testWidgets('Más: la sección Avisos con el número en la fila y en la pestaña', (tester) async {
    await open(
      tester,
      prepare: (phone) => phone.api.on('GET /notifications/unread-count', [
        const FakeReply(200, {'unread': 3}),
      ]),
      route: AppRoutes.more,
    );
    expect(find.text(l10n.moreSectionNotices.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.notifTitle), findsOneWidget);
    expect(find.text(l10n.notifRowHint), findsOneWidget);
    // En la fila y sobre la pestaña.
    expect(find.text('3'), findsNWidgets(2));
    expect(find.descendant(of: find.byType(AppNavBar), matching: find.text('3')), findsOneWidget);
  });

  testWidgets('el número tiene tope «99+»; sin red no hay número', (tester) async {
    expect(unreadBadgeText(150), '99+');
    expect(unreadBadgeText(99), '99');
    expect(unreadBadgeText(0), isNull);
    expect(unreadBadgeText(null), isNull);
    final phone = await open(
      tester,
      prepare: (phone) => phone.api.replies.remove('GET /notifications/unread-count'),
      route: AppRoutes.more,
    );
    expect(phone.api.calls('GET /notifications/unread-count'), isNotEmpty);
    expect(container(tester).read(unreadNotificationsProvider).value, isNull);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('la lista: el texto en español, el caballo, la fecha, la distancia del trabajo y lo no leído', (
    tester,
  ) async {
    await open(
      tester,
      prepare: (phone) => phone.api.on('GET /notifications', [
        FakeReply(
          200,
          page([
            notice('n1'),
            notice('n2', type: PushType.scheduled, workoutId: 'w3'),
            notice(
              'n3',
              type: 'general',
              title: 'Track closed',
              body: 'The dirt track is closed on Monday.',
              read: true,
            ),
          ], unread: 2),
        ),
      ]),
      route: AppRoutes.moreNotifications,
    );
    expect(find.byType(NotificationCenterScreen), findsOneWidget);
    expect(find.text(l10n.notifUnread(2)), findsOneWidget);
    expect(find.text('Iván Solís terminó un trabajo'), findsOneWidget);
    expect(find.text('Karla Mora agendó un trabajo'), findsOneWidget);
    expect(find.text('Track closed'), findsOneWidget);
    expect(find.text('The dirt track is closed on Monday.'), findsOneWidget);
    // La distancia sale del trabajo que ya está en el teléfono.
    final w5 = (container(tester).read(calendarProvider).value ?? const []).firstWhere((item) => item.id == 'w5');
    expect(find.textContaining('Luna Tormenta · '), findsNWidgets(2));
    expect(find.textContaining(' · ${workoutStart(w5)}'), findsOneWidget);
    expect(unreadDots(), findsNWidgets(2));
  });

  testWidgets('«Marcar todas» las deja leídas, confirma y se apaga', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) {
        phone.api.on('GET /notifications', [
          FakeReply(200, page([notice('n1'), notice('n2')], unread: 2)),
        ]);
        phone.api.on('POST /notifications/read-all', [const FakeReply(204, <String, Object>{})]);
      },
      route: AppRoutes.moreNotifications,
    );
    await tester.tap(find.bySemanticsLabel(l10n.notifReadAll));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(phone.api.calls('POST /notifications/read-all'), hasLength(1));
    expect(unreadDots(), findsNothing);
    expect(find.text(l10n.notifAllRead), findsOneWidget);
    expect(find.text(l10n.notifUnread(0)), findsOneWidget);
    final button = tester.widget<OutlinedButton>(
      find.descendant(of: find.bySemanticsLabel(l10n.notifReadAll), matching: find.byType(OutlinedButton)),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('tocar «terminó» la marca leída y abre el trabajo en el carrusel', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) {
        phone.api.on('GET /notifications', [
          FakeReply(200, page([notice('n1')], unread: 1)),
        ]);
        phone.api.on('POST /notifications/n1/read', [const FakeReply(204, <String, Object>{})]);
      },
      route: AppRoutes.moreNotifications,
    );
    await tester.tap(find.text('Iván Solís terminó un trabajo'));
    await tester.pump();
    await settle(tester);
    expect(phone.api.calls('POST /notifications/n1/read'), hasLength(1));
    final screen = tester.widget<WorkoutsScreen>(find.byType(WorkoutsScreen));
    expect((screen.idHorse, screen.initialId), ('h1', 'w5'));
  });

  testWidgets('un aviso del panel abre la hoja con el texto completo y «Cerrar»', (tester) async {
    await open(
      tester,
      prepare: (phone) => phone.api.on('GET /notifications', [
        FakeReply(
          200,
          page([notice('n9', type: 'general', title: 'Track closed', body: 'The dirt track is closed on Monday.')]),
        ),
      ]),
      route: AppRoutes.moreNotifications,
    );
    await tester.tap(find.text('Track closed'));
    await tester.pumpAndSettle();
    expect(find.byType(AppSheetBody), findsOneWidget);
    expect(find.descendant(of: find.byType(AppSheetBody), matching: find.text('Track closed')), findsOneWidget);
    await tester.tap(find.text(l10n.close));
    await tester.pumpAndSettle();
    expect(find.byType(AppSheetBody), findsNothing);
  });

  testWidgets('deslizar archiva; «Deshacer» la recupera', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) {
        phone.api.on('GET /notifications', [
          FakeReply(200, page([notice('n1'), notice('n2', read: true)], unread: 1)),
          FakeReply(200, page([notice('n1'), notice('n2', read: true)], unread: 1)),
        ]);
        phone.api.on('DELETE /notifications/n1', [const FakeReply(204, <String, Object>{})]);
        phone.api.on('POST /notifications/n1/restore', [const FakeReply(204, <String, Object>{})]);
      },
      route: AppRoutes.moreNotifications,
    );
    await tester.drag(find.text('Iván Solís terminó un trabajo').first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(phone.api.calls('DELETE /notifications/n1'), hasLength(1));
    expect(find.text(l10n.notifArchivedDone), findsOneWidget);
    expect(find.text(l10n.notifUnread(0)), findsOneWidget);
    await tester.tap(find.text(l10n.notifUndo));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(phone.api.calls('POST /notifications/n1/restore'), hasLength(1));
    expect(find.text('Iván Solís terminó un trabajo'), findsNWidgets(2));
  });

  testWidgets('Archivadas: pide las archivadas, sin «Marcar todas», y deslizar recupera', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) {
        phone.api.handle(
          'GET /notifications',
          (request) => request.queryParameters['archived'] == 'true'
              ? FakeReply(200, page([notice('a1', read: true)]))
              : FakeReply(200, page(const [])),
        );
        phone.api.on('POST /notifications/a1/restore', [const FakeReply(204, <String, Object>{})]);
      },
      route: AppRoutes.moreNotifications,
    );
    expect(find.text(l10n.notifEmpty), findsOneWidget);
    await tester.tap(find.text(l10n.notifArchivedTab));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(l10n.notifReadAll), findsNothing);
    expect(find.text('Iván Solís terminó un trabajo'), findsOneWidget);
    await tester.drag(find.text('Iván Solís terminó un trabajo'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(phone.api.calls('POST /notifications/a1/restore'), hasLength(1));
    expect(find.text(l10n.notifRestored), findsOneWidget);
    expect(find.text(l10n.notifEmptyArchived), findsOneWidget);
  });

  testWidgets('al bajar, pide la página siguiente de 50', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) => phone.api.handle('GET /notifications', (request) {
        final number = int.parse('${request.queryParameters['page']}');
        final items = [for (var i = 0; i < (number == 1 ? 50 : 10); i++) notice('p$number-$i', read: true)];
        return FakeReply(200, page(items, total: 60, number: number));
      }),
      route: AppRoutes.moreNotifications,
    );
    expect(phone.api.calls('GET /notifications'), hasLength(1));
    await tester.fling(find.byType(Scrollable).first, const Offset(0, -6000), 3000);
    await tester.pumpAndSettle();
    final pages = phone.api.calls('GET /notifications').map((request) => request.queryParameters['page']).toList();
    expect(pages, ['1', '2']);
  });

  testWidgets('sin red: el mensaje de Mis dispositivos, y al volver la red se vuelve a pedir', (tester) async {
    final phone = await open(tester);
    // Sin red y sin respuesta para la lista.
    phone.network.server = false;
    phone.network.setInterface(false);
    await tester.pumpAndSettle();
    container(tester).read(routerProvider).go(AppRoutes.moreNotifications);
    await tester.pumpAndSettle();
    expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
    expect(find.text(l10n.stateOfflineBody), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
    expect(find.text(l10n.errorNoConnection), findsNothing);
    phone.api.on('GET /notifications', [
      FakeReply(200, page([notice('n1')], unread: 1)),
    ]);
    phone.network.server = true;
    phone.network.setInterface(true);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Iván Solís terminó un trabajo'), findsOneWidget);
  });

  testWidgets('al salir de la cuenta el número vuelve a nada', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) => phone.api.on('GET /notifications/unread-count', [
        const FakeReply(200, {'unread': 4}),
      ]),
      route: AppRoutes.more,
    );
    expect(container(tester).read(unreadNotificationsProvider).value, 4);
    phone.api.on('POST /auth/logout', [
      const FakeReply(200, {'ok': true}),
    ]);
    final scope = container(tester);
    // «Cerrar sesión», como en `more_test`: al fondo de Más.
    await tester.scrollUntilVisible(find.text(l10n.signOut), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text(l10n.signOut));
    await tester.pumpAndSettle();
    expect(scope.read(sessionProvider).isSignedIn, isFalse);
    expect(scope.read(unreadNotificationsProvider).value, isNull);
  });
}
