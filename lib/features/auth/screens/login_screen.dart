import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/failure_messages.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../core/session/biometrics.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/storage/preferences.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_backdrop.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_error_message.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/widgets/app_language_switch.dart';
import '../../../design/widgets/app_link_button.dart';
import '../../../design/widgets/app_logo.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';
import '../auth_providers.dart';
import '../auth_rules.dart';
import 'biometric_method.dart';
import 'device_limit_sheet.dart';

// Iniciar sesión (maqueta 4, cuadros 1 y 2), calcada de eAuction `login_screen.dart` sin invitado: la 2.3.1 no lo tiene. Sin
// «Recordarme»: la sesión se mantiene sola hasta cerrarla. Con la sesión guardada y bloqueada, Face ID o la huella la abren.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  // Una ilustración distinta cada vez que se abre, sin repetir la anterior (Luis, 7-Dic).
  final _background = AppBackdrop.next();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider);
    _email.text = session.user?.email ?? '';
    // Con la sesión bloqueada, Face ID se ofrece solo al abrir, una vez.
    if (session.status == SessionStatus.locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _enter() => context.go(AppRoutes.home);

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    final password = _password.text;
    try {
      await ref.read(authActionsProvider).signIn(email: email, password: password);
      if (mounted) _enter();
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() => _busy = false);
      final limit = deviceLimitOf(failure);
      if (limit != null) {
        final signedIn = await showDeviceLimitSheet(context, limit: limit, email: email, password: password);
        if (signedIn && mounted) _enter();
        return;
      }
      // Sin verificar: a la pantalla del código. El API ya mandó uno, salvo que el anterior tenga menos de 2 minutos.
      final pending = pendingVerificationOf(failure, email);
      if (pending != null) {
        context.push(AppRoutes.verifyEmail, extra: pending);
        return;
      }
      final l10n = AppLocalizations.of(context);
      // Sin señal, la primera entrada no se puede: se dice claro y lo escrito se queda (maqueta 4, cuadro 2). Solo cuando de
      // verdad no hay red: con red y el servidor sin contestar, el mensaje es el del servidor (prueba de Luis, 7-Dic).
      final network = ref.read(connectivityProvider);
      final unreachable = failure.kind == FailureKind.noConnection || failure.kind == FailureKind.timeout;
      setState(
        () => _error = unreachable && network == NetworkStatus.offline
            ? l10n.errorFirstSignInOffline
            : failureMessage(l10n, failure, network: network),
      );
    }
  }

  // Con sesión bloqueada, la abre. Sin ella, deja activado el acceso rápido para la próxima vez.
  Future<void> _biometric(BiometricKind kind) async {
    if (ref.read(sessionProvider).status == SessionStatus.locked) return _unlock();

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final method = biometricMethodName(l10n, kind);
    if (!await ref.read(biometricsProvider).authenticate(l10n.biometricEnableReason)) return;
    await ref.read(biometricEnabledProvider.notifier).set(true);
    messenger.showSnackBar(SnackBar(content: Text(l10n.biometricEnabledHint(method))));
  }

  Future<void> _unlock() async {
    final l10n = AppLocalizations.of(context);
    if (await ref.read(sessionProvider.notifier).unlock(l10n.biometricReason) && mounted) _enter();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locked = ref.watch(sessionProvider).status == SessionStatus.locked;
    final kind = ref.watch(biometricKindProvider).value ?? BiometricKind.none;
    final method = biometricMethodName(l10n, kind);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppPalette.night,
        body: AppBackdrop(
          asset: _background,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.m, AppSpace.xs, AppSpace.m, 0),
                          child: Row(
                            children: [
                              // La ayuda arriba a la izquierda (maqueta 4).
                              AppHelpButton(
                                semanticLabel: l10n.help,
                                onDark: true,
                                onPressed: () => openHelp(context, HelpTopic.login),
                              ),
                              const Spacer(),
                              AppLanguageSwitch(
                                languageCode: Localizations.localeOf(context).languageCode,
                                semanticLabel: l10n.languageLabel,
                                onDark: true,
                                onChanged: (code) => ref.read(localeProvider.notifier).select(code),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.m, AppSpace.l, AppSpace.l),
                        child: Column(
                          children: [
                            // El logo entero en su placa blanca; el nombre va en el logo y no se repite (Luis, 7-Dic).
                            const AppLogo(size: AppSize.logoHero, plate: true),
                            const SizedBox(height: AppSpace.m),
                            Text(
                              l10n.tagline,
                              textAlign: TextAlign.center,
                              style: AppText.body.copyWith(color: AppPalette.onDarkSoft),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
                        ),
                        padding: EdgeInsets.fromLTRB(
                          AppSpace.l,
                          AppSpace.l + AppSpace.xs,
                          AppSpace.l,
                          AppSpace.l + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
                            child: Form(
                              key: _form,
                              child: AutofillGroup(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(l10n.signInTitle, style: AppText.title.copyWith(color: colors.ink)),
                                    ),
                                    const SizedBox(height: AppSpace.m),
                                    if (locked && kind != BiometricKind.none) ...[
                                      AppMessage(text: l10n.sessionLocked(method)),
                                      const SizedBox(height: AppSpace.m),
                                    ],
                                    if (_error != null) ...[
                                      AppErrorMessage(text: _error!),
                                      const SizedBox(height: AppSpace.m),
                                    ],
                                    AppTextField(
                                      label: l10n.email,
                                      controller: _email,
                                      kind: AppFieldKind.email,
                                      enabled: !_busy,
                                      validator: (value) => AuthRules.email(l10n, value),
                                    ),
                                    const SizedBox(height: AppSpace.m),
                                    AppTextField(
                                      label: l10n.password,
                                      controller: _password,
                                      kind: AppFieldKind.password,
                                      enabled: !_busy,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _signIn(),
                                      validator: (value) => AuthRules.password(l10n, value),
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: AppLinkButton(
                                        label: l10n.forgotPassword,
                                        onPressed: _busy
                                            ? null
                                            : () => context.push(AppRoutes.forgotPassword, extra: _email.text.trim()),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: AppButton(
                                            label: l10n.signIn,
                                            icon: Icons.login_rounded,
                                            loading: _busy,
                                            onPressed: _signIn,
                                          ),
                                        ),
                                        if (kind != BiometricKind.none) ...[
                                          const SizedBox(width: AppSpace.ms),
                                          AppIconButton(
                                            glyph: biometricGlyph(kind),
                                            semanticLabel: method,
                                            onPressed: _busy ? null : () => _biometric(kind),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: AppSpace.m),
                                    _OrDivider(label: l10n.or),
                                    const SizedBox(height: AppSpace.xs),
                                    Center(
                                      child: AppLinkButton(
                                        label: l10n.createAccount,
                                        onPressed: _busy ? null : () => context.push(AppRoutes.register),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(child: Divider(color: colors.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
          child: Text(label, style: AppText.small.copyWith(color: colors.muted)),
        ),
        Expanded(child: Divider(color: colors.line)),
      ],
    );
  }
}
