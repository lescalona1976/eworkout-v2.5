import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      // El idioma, como eAuction (Luis, 7-Dic): el del teléfono si es español; inglés en cualquier otro caso.
      // Con el tramo del acceso llega el selector ES · EN, que guarda la elección y manda sobre esto. Al
      // actualizar desde la 2.3.1 se toma su `wa_language`.
      locale: Locale(PlatformDispatcher.instance.locale.languageCode == 'es' ? 'es' : 'en'),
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
