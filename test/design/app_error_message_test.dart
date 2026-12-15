import 'package:eworkout/design/theme.dart';
import 'package:eworkout/design/widgets/app_error_message.dart';
import 'package:eworkout/design/widgets/app_message.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// El error junto al botón (Luis, 14-Dic): sin red o sin servidor, la versión compacta del mensaje de «Mis dispositivos»; lo
// demás, el aviso rojo de siempre.
void main() {
  final l10n = AppLocalizationsEs();

  Future<void> pump(WidgetTester tester, String text) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.build(Brightness.light),
      home: Scaffold(body: AppErrorMessage(text: text)),
    ),
  );

  testWidgets('sin red: el ícono y el título de Mis dispositivos, y volver a intentar', (tester) async {
    await pump(tester, l10n.errorNoConnection);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
    expect(find.text(l10n.stateActionOfflineBody), findsOneWidget);
    expect(find.byType(AppMessage), findsNothing);
  });

  testWidgets('servidor caído o lento: la nube tachada y «El servidor no responde»', (tester) async {
    for (final text in [l10n.errorServer, l10n.errorTimeout]) {
      await pump(tester, text);
      expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
      expect(find.text(l10n.stateServerDownTitle), findsOneWidget);
      expect(find.text(l10n.stateActionServerDownBody), findsOneWidget);
    }
  });

  testWidgets('cualquier otro error: el aviso rojo con su texto', (tester) async {
    await pump(tester, l10n.passwordWrong);
    expect(find.byType(AppMessage), findsOneWidget);
    expect(find.text(l10n.passwordWrong), findsOneWidget);
    expect(find.text(l10n.stateOfflineTitle), findsNothing);
  });
}
