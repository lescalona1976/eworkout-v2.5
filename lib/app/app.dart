import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/files/file_uploads.dart';
import '../core/session/app_notices.dart';
import '../core/session/session_controller.dart';
import '../core/storage/preferences.dart';
import '../design/theme.dart';
import '../design/widgets/app_dialog.dart';
import '../core/sync/sync_controller.dart';
import '../features/calendar/reminders/reminders_host.dart';
import '../features/legacy/legacy_notice.dart';
import '../features/links/app_link_host.dart';
import '../features/notifications/push_host.dart';
import '../features/more/chronometer_preferences.dart';
import '../l10n/app_localizations.dart';
import 'config.dart';
import 'connectivity_host.dart';
import 'router.dart';

class EworkoutApp extends ConsumerWidget {
  const EworkoutApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Las preferencias del cronómetro viven con la app: se sincronizan solas al entrar y al volver la señal (local primero).
    ref.listen(chronometerPreferencesProvider, (_, _) {});
    // La sincronía de Caballos (y después de Trabajos) también vive con la app: sube y baja sola (360 de Caballos, § 5.3).
    ref.listen(syncControllerProvider, (_, _) {});
    // La cola de las fotos y los archivos, igual: sube sola (360_ARCHIVOS_20261209).
    ref.listen(fileUploadControllerProvider, (_, _) {});
    return MaterialApp.router(
      title: 'Equitime Chronometer',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      // El idioma, como eAuction (Luis, 7-Dic): el elegido con el selector ES · EN y guardado; si no hay, el `wa_language` de la
      // 2.3.1; si tampoco, el del teléfono (español si está en español, inglés en cualquier otro caso). `LocaleController`.
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Claro, oscuro o el del teléfono: lo que se elija en Más › Apariencia (como eAuction; Sistema por defecto).
      themeMode: ref.watch(themeModeProvider),
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      // Arriba de todo, la franja de conectividad; debajo, los avisos globales y la app (eAuction `app.dart`). Montada el 7-Dic a
      // pedido de Luis: contra el API local responde `/health`. Con la dirección del droplet, mientras el API 2.0 no esté
      // publicado, dirá «No hay comunicación con el servidor», y es verdad.
      // Dentro, los recordatorios del agendado (fase 6): el aviso tocado, el aviso corto y la hoja del permiso. Al fondo, los
      // enlaces que llegan de afuera (360_ENLACE_CABALLO_20261214).
      builder: (context, child) => ConnectivityHost(
        child: AppNoticeHost(
          child: RemindersHost(
            child: PushHost(
              child: LegacyNoticeHost(child: AppLinkHost(child: child ?? const SizedBox.shrink())),
            ),
          ),
        ),
      ),
    );
  }
}

// Los avisos globales (eAuction `app.dart`): la actualización obligatoria y la expulsión de la sesión, una sola vez y sobre toda
// la app.
class AppNoticeHost extends ConsumerWidget {
  const AppNoticeHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AppNotice?>(appNoticeProvider, (previous, next) {
      if (next == null || next == previous) return;
      unawaited(_show(ref, next));
    });
    return child;
  }

  Future<void> _show(WidgetRef ref, AppNotice notice) async {
    await _pastSplash(ref.read(routerProvider));
    if (notice != AppNotice.updateRequired) await _pastGuard(ref.read(routerProvider));
    switch (notice) {
      case AppNotice.updateRequired:
        await _showUpdate();
      case AppNotice.sessionKicked:
        await _showKicked(ref);
      case AppNotice.accountDeleted:
        await _showAccountDeleted(ref);
    }
  }

  // Un aviso que llega durante el arranque espera a que termine: la navegación del arranque reemplaza la pantalla y se llevaría
  // el diálogo con ella.
  static Future<void> _pastSplash(GoRouter router) => _waitForPath(router, (path) => path != AppRoutes.splash);

  // Igual al quedar sin sesión: la guardia cambia la pantalla un instante después, y el aviso que saliera antes se iría con ella
  // (13-Dic: el de «Sesión cerrada desde otro teléfono» no se veía estando dentro de la app).
  static Future<void> _pastGuard(GoRouter router) async {
    await _waitForPath(router, (path) => AppRoutes.guard(SessionStatus.signedOut, path) == null);
    // La ruta cambia antes que la pantalla: un cuadro más, aunque ya hubiera llegado.
    await WidgetsBinding.instance.endOfFrame;
  }

  static Future<void> _waitForPath(GoRouter router, bool Function(String path) ready) async {
    bool arrived() => ready(router.routerDelegate.currentConfiguration.uri.path);
    if (arrived()) return;
    final done = Completer<void>();
    void check() {
      if (arrived() && !done.isCompleted) done.complete();
    }

    router.routerDelegate.addListener(check);
    await done.future;
    router.routerDelegate.removeListener(check);
    // Un cuadro más, para que la pantalla nueva ya esté montada.
    await WidgetsBinding.instance.endOfFrame;
  }

  // No se puede cerrar: tras ir a la tienda y volver, aparece de nuevo.
  static Future<void> _showUpdate() async {
    while (true) {
      final context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      final l10n = AppLocalizations.of(context);
      await showAppDialog(
        context: context,
        title: l10n.updateTitle,
        message: l10n.updateBody,
        primaryLabel: l10n.updateAction,
        primaryIcon: Icons.system_update_rounded,
        dismissible: false,
      );
      final store = Uri.parse(Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl);
      await launchUrl(store, mode: LaunchMode.externalApplication);
    }
  }

  static Future<void> _showAccountDeleted(WidgetRef ref) async {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    await showAppDialog(
      context: context,
      title: l10n.accountDeletedTitle,
      message: l10n.accountDeletedBody,
      primaryLabel: l10n.accountDeletedAction,
      primaryIcon: Icons.check_rounded,
    );
    ref.read(appNoticeProvider.notifier).dismiss();
    ref.read(routerProvider).go(AppRoutes.welcome);
  }

  // Sin invitado, la guardia del router ya llevó al login: el aviso solo explica por qué.
  static Future<void> _showKicked(WidgetRef ref) async {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    await showAppDialog(
      context: context,
      title: l10n.kickedTitle,
      message: l10n.kickedBody,
      primaryLabel: l10n.signIn,
      primaryIcon: Icons.login_rounded,
    );
    ref.read(appNoticeProvider.notifier).dismiss();
    ref.read(routerProvider).go(AppRoutes.login);
  }
}
