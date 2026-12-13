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
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';
import '../auth_providers.dart';
import '../auth_rules.dart';

// ¿Olvidaste tu clave? (maqueta 4, cuadros 3 y 4), de eAuction `forgot_password_screen.dart`: un paso; el API manda una clave
// temporal de 24 horas. Al enviarla, el aviso corto (con «OK», porque explica qué hacer) y de vuelta a iniciar sesión: toda
// confirmación de una acción va en aviso corto, no en un mensaje fijo en la página (Luis, 8-Dic).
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
      if (!mounted) return;
      showAppToast(context, AppLocalizations.of(context).forgotSent(email), long: true);
      _back();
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
    return AppFormPage(
      title: l10n.forgotPassword,
      subtitle: l10n.forgotBody,
      titleInBody: true,
      backLabel: l10n.back,
      onBack: _back,
      action: AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.forgot)),
      children: [
        Form(
          key: _form,
          child: AppTextField(
            label: l10n.email,
            controller: _email,
            kind: AppFieldKind.email,
            autofocus: widget.initialEmail.isEmpty,
            enabled: !_busy,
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
        AppButton(label: l10n.send, icon: Icons.send_rounded, loading: _busy, onPressed: _send),
      ],
    );
  }
}
