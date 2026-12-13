import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/session/session_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../me_api.dart';
import '../more_actions.dart';

// Soporte y sugerencias (maqueta de Más, cuadro 11): el de la 2.3.1, que estaba en el menú lateral, con `POST /me/support`
// (02-MAS, 3.6). El usuario sale de la sesión (en el API 1 cualquiera escribía en nombre de otro). Te llega copia al correo con el
// número de solicitud: el aviso corto lo dice (con «OK», porque trae el número) y se vuelve a Más; toda confirmación de una
// acción va en aviso corto, no fija en la página (Luis, 8-Dic). Pide red (Luis, 8-Dic, recomendación 5): sin red, lo escrito se queda en el cuadro y se dice por qué.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  // Los topes del API (los mismos del API 1).
  static const minLength = 10;
  static const maxLength = 1000;

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _form = GlobalKey<FormState>();
  final _message = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final number = await ref.read(meApiProvider).sendSupport(_message.text.trim());
      if (!mounted) return;
      setState(() => _busy = false);
      showAppToast(context, l10n.supportSent('${number ?? 0}'), long: true);
      Navigator.of(context).maybePop();
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = moreFailure(ref, l10n, failure);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final email = ref.watch(sessionProvider).user?.email ?? '';
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: color, width: width),
    );
    return AppFormPage(
      title: l10n.supportTitle,
      intro: l10n.supportSubtitle,
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        Form(
          key: _form,
          child: Semantics(
            label: l10n.supportHint,
            child: TextFormField(
              controller: _message,
              enabled: !_busy,
              minLines: AppSize.supportMinLines,
              maxLines: AppSize.supportMaxLines,
              maxLength: SupportScreen.maxLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              style: AppText.body.copyWith(color: colors.ink),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return l10n.requiredField;
                if (text.length < SupportScreen.minLength) return l10n.supportTooShort;
                return null;
              },
              decoration: InputDecoration(
                hintText: l10n.supportHint,
                hintStyle: AppText.body.copyWith(color: colors.muted),
                filled: true,
                fillColor: colors.card,
                contentPadding: const EdgeInsets.all(AppSpace.m),
                enabledBorder: border(colors.line, AppSize.borderWidth),
                disabledBorder: border(colors.line, AppSize.borderWidth),
                focusedBorder: border(colors.primary, AppSize.focusBorderWidth),
                errorBorder: border(colors.error, AppSize.borderWidth),
                focusedErrorBorder: border(colors.error, AppSize.focusBorderWidth),
                errorStyle: AppText.small.copyWith(color: colors.error),
                errorMaxLines: 3,
                counterStyle: AppText.small.copyWith(color: colors.muted),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s),
        Text(l10n.supportReplyTo(email), style: AppText.small.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.l),
        if (_error != null) ...[
          AppMessage(text: _error!, kind: AppMessageKind.error),
          const SizedBox(height: AppSpace.m),
        ],
        AppButton(label: l10n.supportSend, icon: Icons.send_rounded, loading: _busy, onPressed: _send),
      ],
    );
  }
}
