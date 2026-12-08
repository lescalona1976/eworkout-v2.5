import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/failure_messages.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_code_field.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/widgets/app_link_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_sheet.dart';
import '../auth_models.dart';
import '../auth_providers.dart';
import '../auth_rules.dart';

// Verifica tu correo (maqueta 4, cuadro 6): el código de 6 cifras que mandó el API, sin plazo de gracia (Luis, 7-Dic). El código
// correcto abre la sesión aquí. Reenviar espera lo que diga el API (2 minutos); «Cámbialo» corrige el correo con la clave.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, required this.pending});

  final PendingVerification pending;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _code = TextEditingController();
  late PendingVerification _pending = widget.pending;
  Timer? _timer;
  int _wait = 0;
  bool _busy = false;
  bool _resending = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _startWait(_pending.resendAfterSeconds);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  // La cuenta atrás de «Reenviar código».
  void _startWait(int seconds) {
    _timer?.cancel();
    setState(() => _wait = seconds);
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _wait--);
      if (_wait <= 0) timer.cancel();
    });
  }

  static String _clock(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Future<void> _verify() async {
    final code = _code.text;
    if (!AuthRules.isCode(code) || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await ref.read(authActionsProvider).verifyEmail(email: _pending.email, code: code);
      if (mounted) context.go(AppRoutes.home);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final attempts = attemptsLeftOf(failure);
      _code.clear();
      setState(() {
        _busy = false;
        _error = attempts != null
            ? l10n.verifyAttemptsLeft(attempts)
            : failureMessage(l10n, failure, network: ref.read(connectivityProvider));
      });
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
      _notice = null;
    });
    try {
      final pending = await ref.read(authActionsProvider).resendCode(_pending.email);
      if (!mounted) return;
      _code.clear();
      setState(() {
        _pending = pending;
        _notice = AppLocalizations.of(context).codeResent;
      });
      _startWait(pending.resendAfterSeconds);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(
        () => _error = failureMessage(AppLocalizations.of(context), failure, network: ref.read(connectivityProvider)),
      );
      if (retryAfterOf(failure) case final seconds?) _startWait(seconds);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _changeEmail() async {
    final pending = await showAppSheet<PendingVerification>(
      context: context,
      builder: (context) => _ChangeEmailSheet(email: _pending.email),
    );
    if (pending == null || !mounted) return;
    _code.clear();
    setState(() {
      _pending = pending;
      _error = null;
      _notice = AppLocalizations.of(context).codeResent;
    });
    _startWait(pending.resendAfterSeconds);
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final devCode = _pending.devCode;

    return AppFormPage(
      title: l10n.verifyTitle,
      subtitle: l10n.verifyBody(_pending.email),
      backLabel: l10n.back,
      onBack: _back,
      action: AppHelpButton(semanticLabel: l10n.help, onPressed: () => showHelpSheet(context, l10n.helpVerify)),
      children: [
        // Solo fuera de producción: el API manda el código en la respuesta para probar sin buzón. En producción no existe.
        if (devCode != null && !kReleaseMode) ...[
          AppMessage(text: l10n.devCodeHint(devCode)),
          const SizedBox(height: AppSpace.m),
        ],
        AppCodeField(
          controller: _code,
          semanticLabel: l10n.verifyCodeLabel,
          length: AuthRules.codeLength,
          enabled: !_busy,
          autofocus: true,
          onCompleted: (_) => _verify(),
        ),
        const SizedBox(height: AppSpace.l),
        if (_error != null) ...[
          AppMessage(text: _error!, kind: AppMessageKind.error),
          const SizedBox(height: AppSpace.m),
        ],
        if (_notice != null) ...[
          AppMessage(text: _notice!, kind: AppMessageKind.success),
          const SizedBox(height: AppSpace.m),
        ],
        ListenableBuilder(
          listenable: _code,
          builder: (context, _) => AppButton(
            label: l10n.verify,
            icon: Icons.verified_outlined,
            loading: _busy,
            onPressed: AuthRules.isCode(_code.text) ? _verify : null,
          ),
        ),
        const SizedBox(height: AppSpace.s),
        Center(
          child: AppLinkButton(
            label: _wait > 0 ? l10n.resendCodeIn(_clock(_wait)) : l10n.resendCode,
            onPressed: _wait > 0 || _busy || _resending ? null : _resend,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.wrongEmail, style: AppText.small.copyWith(color: colors.muted)),
            AppLinkButton(label: l10n.changeEmailLink, onPressed: _busy ? null : _changeEmail),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        Text(
          l10n.verifyNote,
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

// La hoja de «¿Correo equivocado? Cámbialo»: el correo nuevo y la clave, porque aún no hay sesión.
class _ChangeEmailSheet extends ConsumerStatefulWidget {
  const _ChangeEmailSheet({required this.email});

  final String email;

  @override
  ConsumerState<_ChangeEmailSheet> createState() => _ChangeEmailSheetState();
}

class _ChangeEmailSheetState extends ConsumerState<_ChangeEmailSheet> {
  final _form = GlobalKey<FormState>();
  final _newEmail = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _newEmail.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pending = await ref
          .read(authActionsProvider)
          .changeEmail(email: widget.email, password: _password.text, newEmail: _newEmail.text);
      if (mounted) Navigator.of(context).pop(pending);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failureMessage(AppLocalizations.of(context), failure, network: ref.read(connectivityProvider));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetBody(
      title: l10n.changeEmailTitle,
      leading: const AppSheetIcon(Icons.alternate_email_rounded),
      message: l10n.changeEmailBody,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.newEmail,
                  controller: _newEmail,
                  kind: AppFieldKind.email,
                  enabled: !_busy,
                  autofocus: true,
                  validator: (value) => AuthRules.email(l10n, value),
                ),
                const SizedBox(height: AppSpace.m),
                AppTextField(
                  label: l10n.password,
                  controller: _password,
                  kind: AppFieldKind.password,
                  enabled: !_busy,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _change(),
                  validator: (value) => AuthRules.password(l10n, value),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.m),
        if (_error != null) ...[
          AppMessage(text: _error!, kind: AppMessageKind.error),
          const SizedBox(height: AppSpace.m),
        ],
        AppButton(label: l10n.change, icon: Icons.check_rounded, loading: _busy, onPressed: _change),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.cancel,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
