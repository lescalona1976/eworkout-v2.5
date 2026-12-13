import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/legacy/legacy_import.dart';
import 'package:eworkout/features/legacy/legacy_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// El aviso de lo recuperado de la 2.3.1 (maqueta del 13-Dic, opción A).
void main() {
  Future<ProviderContainer> open(WidgetTester tester, {String language = 'es'}) async {
    final phone = TestPhone(
      secure: {
        SecureStore.refreshTokenKey: 'refresh-token-0123456789',
        SecureStore.userKey: jsonEncode(authResultJson()['user']),
      },
    );
    phone.api
      ..on('POST /auth/refresh', [FakeReply(200, authResultJson())])
      ..on('GET /sync/changes', [
        FakeReply(200, changesPage([horseChange(), workoutChange(id: 'w1')])),
      ]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, 'ew2_language': language});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(LegacyNoticeHost)));
  }

  String top(ProviderContainer container) => topPath(container.read(routerProvider));

  testWidgets('con «Ver» abre el más reciente, y sale una sola vez', (tester) async {
    final container = await open(tester);
    container.read(legacyNoticeProvider.notifier).recovered(const LegacyImportResult(workouts: 3, latestId: 'w1'));
    await tester.pumpAndSettle();
    expect(find.text('Recuperamos 3 trabajos de este teléfono'), findsOneWidget);
    expect(container.read(legacyNoticeProvider), isNull);
    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();
    expect(top(container), AppRoutes.workouts);
  });

  testWidgets('solo agendados: «Ver» abre el Calendario; en singular y en inglés', (tester) async {
    final container = await open(tester, language: 'en');
    container
        .read(legacyNoticeProvider.notifier)
        .recovered(LegacyImportResult(workouts: 1, scheduledDay: DateTime(2026, 12, 20)));
    await tester.pumpAndSettle();
    expect(find.text('We recovered 1 workout from this phone'), findsOneWidget);
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(top(container), AppRoutes.calendar);
  });

  testWidgets('con una hoja encima espera a que se cierre', (tester) async {
    final container = await open(tester);
    final context = rootNavigatorKey.currentContext!;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const SizedBox(height: 200, child: Text('hoja')),
    );
    await tester.pumpAndSettle();
    container.read(legacyNoticeProvider.notifier).recovered(const LegacyImportResult(workouts: 3, latestId: 'w1'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('Recuperamos'), findsNothing);
    rootNavigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('Recuperamos'), findsOneWidget);
  });

  testWidgets('con el cronómetro corriendo sale arriba y sin «Ver»', (tester) async {
    final container = await open(tester);
    await tester.tapAt(const Offset(195, 600));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    container.read(legacyNoticeProvider.notifier).recovered(const LegacyImportResult(workouts: 3, latestId: 'w1'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final notice = find.text('Recuperamos 3 trabajos de este teléfono');
    expect(tester.getCenter(notice).dy, lessThan(250));
    expect(find.text('Ver'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sin trabajos recuperados no sale nada', (tester) async {
    final container = await open(tester);
    container.read(legacyNoticeProvider.notifier).recovered(const LegacyImportResult(files: 2, changes: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('Recuperamos'), findsNothing);
  });
}
