import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/failure_messages.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_sheet.dart';
import '../auth_providers.dart';
import '../auth_rules.dart';

// ¿Olvidaste tu clave? (maqueta 4, cuadros 3 y 4), de eAuction `forgot_password_screen.dart`: un paso; el API manda una clave
// temporal de 24 horas. La misma página muestra el aviso verde y «Volver a iniciar sesión».
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  String? _sentTo;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authActionsProvider).forgotPassword(email);
      if (mounted) setState(() => _sentTo = email);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      final network = ref.read(connectivityProvider);
      setState(() => _error = failureMessage(AppLocalizations.of(context), failure, network: network));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sent = _sentTo != null;

    return AppFormPage(
      title: l10n.forgotPassword,
      subtitle: l10n.forgotBody,
      backLabel: l10n.back,
      onBack: _back,
      action: AppHelpButton(semanticLabel: l10n.help, onPressed: () => showHelpSheet(context, l10n.helpForgot)),
      children: [
        Form(
          key: _form,
          child: AppTextField(
            label: l10n.email,
            controller: _email,
            kind: AppFieldKind.email,
            autofocus: widget.initialEmail.isEmpty,
            enabled: !_busy && !sent,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            validator: (value) => AuthRules.email(l10n, value),
          ),
        ),
        const SizedBox(height: AppSpace.l),
        if (_error != null) ...[
          AppMessage(text: _error!, kind: AppMessageKind.error),
          const SizedBox(height: AppSpace.m),
        ],
        if (sent) ...[
          AppMessage(text: l10n.forgotSent(_sentTo!), kind: AppMessageKind.success),
          const SizedBox(height: AppSpace.m),
          AppButton(
            label: l10n.backToSignIn,
            icon: Icons.login_rounded,
            variant: AppButtonVariant.outline,
            onPressed: _back,
          ),
        ] else
          AppButton(label: l10n.send, icon: Icons.send_rounded, loading: _busy, onPressed: _send),
      ],
    );
  }
}
