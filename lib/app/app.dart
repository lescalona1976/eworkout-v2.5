import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/preferences.dart';
import '../design/theme.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

class EworkoutApp extends ConsumerWidget {
  const EworkoutApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Equitime Chronometer',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      // El idioma, como eAuction (Luis, 7-Dic): el elegido con el selector ES · EN y guardado; si no hay, el `wa_language` de la
      // 2.3.1; si tampoco, el del teléfono (español si está en español, inglés en cualquier otro caso). `LocaleController`.
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Claro u oscuro, el del teléfono. La elección en Más llega con su tramo, como en eAuction.
      themeMode: ThemeMode.system,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      // La franja de conectividad (`ConnectivityHost`) está lista pero sin montar: el API 2.0 aún no tiene `/v2/health` (404 el
      // 7-Dic) y la franja quedaría fija en «servidor caído». Se monta aquí, como en eAuction, cuando exista.
    );
  }
}
