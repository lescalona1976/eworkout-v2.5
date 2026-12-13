import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/config.dart';
import '../../../app/router.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/failure_messages.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../core/session/biometrics.dart';
import '../../../core/storage/preferences.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/widgets/app_link_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_switch.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';
import '../auth_providers.dart';
import '../auth_rules.dart';
import 'biometric_method.dart';

// Crear cuenta (maqueta 5 del acceso, cuadro 5), de eAuction `register_screen.dart`. Los datos que pide el API: nombre,
// apellido, correo, clave y teléfono opcional; los del aparato se envían solos. No entra directo: el API manda un código de 6
// cifras y se verifica antes de entrar (Luis, 7-Dic).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()..onTap = () => _open(AppConfig.termsUrl);
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()..onTap = () => _open(AppConfig.privacyUrl);
  bool _accepted = false;
  bool _biometric = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_firstName, _lastName, _email, _password, _phone]) {
      controller.dispose();
    }
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final valid = _form.currentState!.validate();
    if (!_accepted) {
      setState(() => _error = l10n.acceptTermsRequired);
      return;
    }
    if (!valid) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pending = await ref
          .read(authActionsProvider)
          .register(
            firstName: _firstName.text,
            lastName: _lastName.text,
            email: _email.text,
            password: _password.text,
            phoneNumber: _phone.text,
          );
      // La preferencia queda puesta; vale desde que la sesión se abra al verificar.
      await ref.read(biometricEnabledProvider.notifier).set(_biometric);
      // Reemplaza esta página: «volver» desde verificar lleva al login, no a un formulario ya enviado.
      if (mounted) context.pushReplacement(AppRoutes.verifyEmail, extra: pending);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failureMessage(l10n, failure, network: ref.read(connectivityProvider));
      });
    }
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final kind = ref.watch(biometricKindProvider).value ?? BiometricKind.none;
    final linkStyle = AppText.small.copyWith(color: colors.primary, fontWeight: FontWeight.w600);

    return AppFormPage(
      title: l10n.createAccount,
      subtitle: l10n.registerSubtitle,
      titleInBody: true,
      backLabel: l10n.back,
      onBack: _back,
      action: AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.register)),
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: l10n.firstName,
                        controller: _firstName,
                        kind: AppFieldKind.name,
                        enabled: !_busy,
                        validator: (value) => AuthRules.required(l10n, value),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: AppTextField(
                        label: l10n.lastName,
                        controller: _lastName,
                        kind: AppFieldKind.name,
                        enabled: !_busy,
                        validator: (value) => AuthRules.required(l10n, value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.m),
                AppTextField(
                  label: l10n.email,
                  controller: _email,
                  kind: AppFieldKind.email,
                  enabled: !_busy,
                  validator: (value) => AuthRules.email(l10n, value),
                ),
                const SizedBox(height: AppSpace.m),
                AppTextField(
                  label: l10n.passwordWithRule,
                  controller: _password,
                  kind: AppFieldKind.password,
                  newPassword: true,
                  enabled: !_busy,
                  validator: (value) => AuthRules.password(l10n, value),
                ),
                const SizedBox(height: AppSpace.m),
                AppTextField(
                  label: l10n.phoneOptional,
                  controller: _phone,
                  kind: AppFieldKind.phone,
                  enabled: !_busy,
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s),
        MergeSemantics(
          child: Row(
            children: [
              Checkbox(
                value: _accepted,
                activeColor: colors.primary,
                side: BorderSide(color: colors.muted, width: AppSize.borderWidth),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xs)),
                onChanged: _busy ? null : (value) => setState(() => _accepted = value ?? false),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppText.small.copyWith(color: colors.ink),
                    children: [
                      TextSpan(text: l10n.acceptTermsPrefix),
                      TextSpan(text: l10n.termsLink, style: linkStyle, recognizer: _termsTap),
                      TextSpan(text: l10n.acceptTermsMiddle),
                      TextSpan(text: l10n.privacyLink, style: linkStyle, recognizer: _privacyTap),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (kind != BiometricKind.none)
          AppSwitchRow(
            label: l10n.biometricNextTime(biometricMethodName(l10n, kind)),
            value: _biometric,
            onChanged: _busy ? null : (value) => setState(() => _biometric = value),
          ),
        const SizedBox(height: AppSpace.m),
        if (_error != null) ...[
          AppMessage(text: _error!, kind: AppMessageKind.error),
          const SizedBox(height: AppSpace.m),
        ],
        AppButton(
          label: l10n.createAccount,
          icon: Icons.person_add_alt_1_outlined,
          loading: _busy,
          onPressed: _register,
        ),
        const SizedBox(height: AppSpace.s),
        Text(
          l10n.registerCodeNote,
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppSpace.s),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.alreadyHaveAccount, style: AppText.small.copyWith(color: colors.muted)),
            AppLinkButton(label: l10n.signInLink, onPressed: _busy ? null : _back),
          ],
        ),
      ],
    );
  }
}
