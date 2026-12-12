import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/config.dart';
import '../../../app/router.dart';
import '../../../core/db/app_database.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/storage/preferences.dart';
import '../../../core/sync/outbox.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_avatar.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/widgets/app_logo.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../design/widgets/app_segmented.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_switch.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';
import '../../notifications/notifications_providers.dart';
import '../chronometer_preferences.dart';
import '../../photos/photo_actions.dart';
import '../more_actions.dart';
import 'about_screen.dart';

// «Más» (tramo 2; 360 `sesiones/360_MAS_20261208.md`; maqueta `maqueta_mas_entrega1_20261208.html`, cuadro 1): la de eAuction
// 2.0 (`more_screen.dart`, su decisión 46), una sola lista por secciones en lugar de las dos pestañas de la 2.3.1 (Perfil y
// Configuraciones), con todas sus funciones. La tarjeta de tu perfil arriba; Tu cuenta, Cronómetro, La app e Información;
// Cerrar sesión con contorno y Borrar cuenta en rojo. Sin invitado: sin sesión, la guardia ya lleva al login.
//
// Avisos → Notificaciones llegó con el tramo 3c (la bandeja), con el número de no leídas. Lo que llega con su tramo (360):
// Sincronizar ahora (sincronización). Retirados por Luis el 8-Dic: la
// Galería de Arte y el interruptor de Novedades.
final cacheSizeProvider = FutureProvider.autoDispose<int>((ref) => cacheBytes());

class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
  bool _busy = false;

  // Cerrar sesión, como eAuction: sin confirmación, salvo que algo haya quedado sin subir a la cuenta (local primero). Antes se
  // intenta subirlo; si sigue sin subir, se avisa.
  Future<void> _signOut() async {
    setState(() => _busy = true);
    final preferences = ref.read(chronometerPreferencesProvider.notifier);
    if (preferences.pending) await preferences.sync();
    // La cola de Caballos (y de lo que venga): se intenta subir antes de salir (360 de Caballos, § 5.6).
    final idUser = ref.read(sessionProvider).user?.id;
    final database = ref.read(appDatabaseProvider);
    Future<bool> queued() async => idUser != null && await database.outboxCount(idUser) > 0;
    if (await queued()) await ref.read(syncControllerProvider.notifier).sync();
    if (!mounted) return;
    if (preferences.pending || await queued()) {
      if (!mounted) return;
      // Mientras se pregunta, el botón no gira.
      setState(() => _busy = false);
      if (!await confirmSignOutWithPending(context) || !mounted) return;
      setState(() => _busy = true);
    }
    await ref.read(sessionProvider.notifier).signOut();
    // Cerrar sesión a propósito es como estrenar la app: vuelve la bienvenida (eAuction, maqueta 5).
    if (mounted) context.go(AppRoutes.welcome);
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final deleted = await showDeleteAccountSheet(context);
    if (!deleted || !mounted) return;
    showAppToast(context, l10n.deleteAccountDone, long: true);
    context.go(AppRoutes.welcome);
  }

  Future<void> _clearCache() async {
    final l10n = AppLocalizations.of(context);
    final freed = await clearCache();
    ref.invalidate(cacheSizeProvider);
    if (mounted) showAppToast(context, l10n.moreCacheCleared(readableBytes(freed)));
  }

  // La apariencia, en una hoja (toda selección va en hoja): se aplica al tocarla.
  Future<void> _pickTheme() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<ThemeMode>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: l10n.moreAppearanceTitle,
        leading: const AppSheetIcon(Icons.contrast_rounded),
        message: l10n.moreAppearanceHint,
        children: [
          AppSegmented<ThemeMode>(
            options: [
              (ThemeMode.system, Icons.brightness_auto_outlined, l10n.moreAppearanceSystem),
              (ThemeMode.light, Icons.light_mode_outlined, l10n.moreAppearanceLight),
              (ThemeMode.dark, Icons.dark_mode_outlined, l10n.moreAppearanceDark),
            ],
            value: ref.read(themeModeProvider),
            onChanged: (mode) => Navigator.of(sheetContext).pop(mode),
          ),
        ],
      ),
    );
    if (picked != null) await ref.read(themeModeProvider.notifier).select(picked);
  }

  // El idioma, en su hoja de dos opciones, cada una en su idioma (eAuction, decisión 29).
  Future<void> _pickLanguage() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<String>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: l10n.languageLabel,
        leading: const AppSheetIcon(Icons.translate_rounded),
        message: l10n.moreLanguageHint,
        children: [
          AppSegmented<String>(
            options: [
              ('es', Icons.translate_rounded, l10n.languageSpanish),
              ('en', Icons.translate_rounded, l10n.languageEnglish),
            ],
            value: ref.read(localeProvider).languageCode,
            onChanged: (code) => Navigator.of(sheetContext).pop(code),
          ),
        ],
      ),
    );
    if (picked != null) await ref.read(localeProvider.notifier).select(picked);
  }

  void _openWeb(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(localeProvider).languageCode;
    final user = ref.watch(sessionProvider).user;
    final cache = ref.watch(cacheSizeProvider).value;
    final welcome = ref.watch(onboardingEnabledProvider);
    // Sin red o sin sesión, null: ni número ni cero.
    final unread = ref.watch(unreadNotificationsProvider).value;

    return Scaffold(
      backgroundColor: colors.screen,
      appBar: AppBar(
        backgroundColor: colors.card,
        surfaceTintColor: colors.card,
        automaticallyImplyLeading: false,
        // Las esquinas de abajo redondeadas, como todas las barras de arriba de eAuction.
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.bar)),
        ),
        // La barra de las pestañas de eAuction (decisión 32): el logo de 38 y el título; a la derecha, la ayuda.
        title: Row(
          children: [
            const AppHeaderLogo(),
            const SizedBox(width: AppSpace.s),
            Flexible(
              child: Semantics(
                header: true,
                child: Text(l10n.navMore, style: AppText.barTitle.copyWith(color: colors.ink)),
              ),
            ),
          ],
        ),
        actions: [
          AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.settings)),
          const SizedBox(width: AppSpace.l),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.l),
              children: [
                _ProfileCard(
                  name: '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim(),
                  email: user?.email ?? '',
                  initials: initialsOf(user?.firstName, user?.lastName),
                  photoUrl: watchAvatar(ref, user).url,
                  onTap: () => context.push(AppRoutes.moreProfile),
                ),
                const SizedBox(height: AppSpace.l),
                AppMenuGroup(
                  title: l10n.moreSectionAccount,
                  children: [
                    AppMenuRow(
                      icon: Icons.key_rounded,
                      label: l10n.moreChangePassword,
                      onTap: () => showChangePasswordSheet(context),
                    ),
                    AppMenuRow(
                      icon: Icons.smartphone_rounded,
                      label: l10n.moreDevices,
                      onTap: () => context.push(AppRoutes.moreDevices),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.l),
                // La bandeja, entre la cuenta y el cronómetro (maqueta del 11-Dic, cuadro 1).
                AppMenuGroup(
                  title: l10n.moreSectionNotices,
                  children: [
                    AppMenuRow(
                      icon: Icons.notifications_none_rounded,
                      label: l10n.notifTitle,
                      subtitle: l10n.notifRowHint,
                      badge: unreadBadgeText(unread),
                      onTap: () => context.push(AppRoutes.moreNotifications),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.l),
                AppMenuGroup(
                  title: l10n.moreSectionChronometer,
                  children: [
                    AppMenuRow(
                      icon: Icons.timer_outlined,
                      // El cronómetro de Karelis (CLAUDE.md, Diseño: no se negocia).
                      glyph: const AppKarelisIcon(AppNavIcons.chronometer, size: AppSize.iconTileGlyph),
                      label: l10n.moreChronometer,
                      subtitle: l10n.moreChronometerHint,
                      onTap: () => context.push(AppRoutes.moreChronometer),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.l),
                AppMenuGroup(
                  title: l10n.moreSectionApp,
                  children: [
                    AppMenuRow(
                      icon: Icons.contrast_rounded,
                      label: l10n.moreAppearanceTitle,
                      value: switch (themeMode) {
                        ThemeMode.system => l10n.moreAppearanceSystem,
                        ThemeMode.light => l10n.moreAppearanceLight,
                        ThemeMode.dark => l10n.moreAppearanceDark,
                      },
                      onTap: _pickTheme,
                    ),
                    AppMenuRow(
                      icon: Icons.translate_rounded,
                      label: l10n.languageLabel,
                      value: language == 'en' ? l10n.languageEnglish : l10n.languageSpanish,
                      onTap: _pickLanguage,
                    ),
                    AppMenuRow(
                      icon: Icons.verified_user_outlined,
                      label: l10n.morePermissions,
                      onTap: () => context.push(AppRoutes.morePermissions),
                    ),
                    AppMenuRow(
                      icon: Icons.play_circle_outline_rounded,
                      label: l10n.moreWelcome,
                      trailing: AppSwitch(
                        value: welcome,
                        onChanged: (value) => ref.read(onboardingEnabledProvider.notifier).set(value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.l),
                AppMenuGroup(
                  title: l10n.moreSectionInfo,
                  children: [
                    AppMenuRow(
                      icon: Icons.info_outline_rounded,
                      label: l10n.moreAbout,
                      value: AboutScreen.version,
                      onTap: () => context.push(AppRoutes.moreAbout),
                    ),
                    AppMenuRow(
                      icon: Icons.support_agent_rounded,
                      label: l10n.moreSupport,
                      onTap: () => context.push(AppRoutes.moreSupport),
                    ),
                    AppMenuRow(
                      icon: Icons.privacy_tip_outlined,
                      label: l10n.morePrivacy,
                      onTap: () => _openWeb(AppConfig.privacyUrl),
                    ),
                    AppMenuRow(
                      icon: Icons.gavel_rounded,
                      label: l10n.moreTerms,
                      onTap: () => _openWeb(AppConfig.termsUrl),
                    ),
                    AppMenuRow(
                      icon: Icons.cleaning_services_outlined,
                      label: l10n.moreClearCache,
                      value: cache == null ? null : readableBytes(cache),
                      onTap: _clearCache,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xl),
                AppButton(
                  label: l10n.signOut,
                  icon: Icons.logout_rounded,
                  variant: AppButtonVariant.outline,
                  loading: _busy,
                  onPressed: _signOut,
                ),
                const SizedBox(height: AppSpace.s),
                AppButton(
                  label: l10n.moreDeleteAccount,
                  icon: Icons.delete_forever_rounded,
                  variant: AppButtonVariant.dangerOutline,
                  onPressed: _busy ? null : _deleteAccount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// La tarjeta de arriba: tu foto (o tus iniciales), tu nombre y tu correo, que abre el perfil.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.initials,
    required this.photoUrl,
    required this.onTap,
  });

  final String name;
  final String email;
  final String initials;
  final String photoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        side: BorderSide(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.m),
          child: Row(
            children: [
              AppAvatar(photoUrl: photoUrl, initials: initials, size: AppSize.avatarCard),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.title.copyWith(color: colors.ink)),
                    Text(email, style: AppText.small.copyWith(color: colors.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.muted, size: AppSize.iconXl),
            ],
          ),
        ),
      ),
    );
  }
}
