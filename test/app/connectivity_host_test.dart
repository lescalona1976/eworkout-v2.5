import 'package:eworkout/app/app.dart';
import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/api/api_failure.dart';
import 'package:eworkout/core/network/connectivity_controller.dart';
import 'package:eworkout/design/theme.dart';
import 'package:eworkout/design/widgets/app_async_view.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

// Las pruebas de la franja y de `AppAsyncView`, las de eAuction 2.0 (`test/app/connectivity_host_test.dart`) con su mismo guion.
void main() {
  testWidgets('la franja se queda mientras dura la falla y avisa la vuelta un momento', (tester) async {
    final phone = TestPhone();
    await phone.pump(tester, initialLocation: AppRoutes.login);
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(EworkoutApp)));
    expect(find.text('Sin conexión a internet'), findsNothing);

    // Un corte de verdad: sin interfaz y sin respuesta del API (con solo la interfaz, el aviso del sistema podría ser falso).
    phone.network.server = false;
    phone.network.setInterface(false);
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión a internet'), findsOneWidget);

    // No se cierra sola a los 5 s, como la barra de la 1.0.
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Sin conexión a internet'), findsOneWidget);

    phone.network.server = true;
    phone.network.setInterface(true);
    await tester.pumpAndSettle();
    expect(find.text('Conexión restablecida'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Conexión restablecida'), findsNothing);

    container.read(connectivityProvider.notifier).reportFailure(const ApiFailure(FailureKind.server, status: 502));
    await tester.pumpAndSettle();
    expect(find.text('No hay comunicación con el servidor. Reintentando…'), findsOneWidget);
    container.read(connectivityProvider.notifier).reportReachable();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('AppAsyncView: sin red sin datos se distingue de vacío y ofrece reintentar', (tester) async {
    var retries = 0;
    Widget view(AppLoadState state) => MaterialApp(
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.build(Brightness.light),
      home: Scaffold(
        body: AppAsyncView(
          state: state,
          emptyMessage: 'No hay caballos con estos filtros',
          onRetry: () => retries++,
          builder: (_) => const Text('datos'),
        ),
      ),
    );

    await tester.pumpWidget(view(AppLoadState.empty));
    expect(find.text('No hay caballos con estos filtros'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);

    await tester.pumpWidget(view(AppLoadState.offline));
    expect(find.text('Sin conexión'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(retries, 1);

    await tester.pumpWidget(view(AppLoadState.data));
    expect(find.text('datos'), findsOneWidget);
  });
}
