import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../tokens.dart';

// `decimal`: el peso y la alzada del caballo (teclado de números con decimales).
// `multiline`: varias líneas, para los comentarios (como eAuction 2.0, la ficha del workout).
enum AppFieldKind { text, name, email, password, phone, multiline, decimal }

// El campo de texto único de eAuction (`AppTextField`): la etiqueta arriba, el campo y su error debajo. La clave trae el ojo.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.kind = AppFieldKind.text,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.newPassword = false,
  });

  final String label;
  final TextEditingController? controller;
  final AppFieldKind kind;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool enabled;
  // En el registro, para que el teléfono ofrezca guardar la clave nueva.
  final bool newPassword;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final isPassword = widget.kind == AppFieldKind.password;
    final multiline = widget.kind == AppFieldKind.multiline;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: color, width: width),
    );

    final (keyboard, autofill, capitalization) = switch (widget.kind) {
      AppFieldKind.email => (TextInputType.emailAddress, [AutofillHints.email], TextCapitalization.none),
      AppFieldKind.password => (
        TextInputType.visiblePassword,
        [widget.newPassword ? AutofillHints.newPassword : AutofillHints.password],
        TextCapitalization.none,
      ),
      AppFieldKind.phone => (TextInputType.phone, [AutofillHints.telephoneNumber], TextCapitalization.none),
      AppFieldKind.name => (TextInputType.name, <String>[], TextCapitalization.words),
      AppFieldKind.text => (TextInputType.text, <String>[], TextCapitalization.sentences),
      AppFieldKind.multiline => (TextInputType.multiline, <String>[], TextCapitalization.sentences),
      AppFieldKind.decimal => (
        const TextInputType.numberWithOptions(decimal: true),
        <String>[],
        TextCapitalization.none,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.xs),
          // La etiqueta visible no se lee dos veces: el campo la anuncia como su nombre.
          child: ExcludeSemantics(
            child: Text(widget.label, style: AppText.label.copyWith(color: colors.muted)),
          ),
        ),
        Semantics(
          label: widget.label,
          child: TextFormField(
            controller: widget.controller,
            // Tocar fuera del campo cierra el teclado (eAuction, Luis 17-Nov).
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            validator: widget.validator,
            keyboardType: keyboard,
            autofillHints: autofill,
            textCapitalization: capitalization,
            minLines: multiline ? 3 : 1,
            maxLines: multiline ? 6 : 1,
            textInputAction: multiline ? TextInputAction.newline : widget.textInputAction,
            onFieldSubmitted: widget.onSubmitted,
            obscureText: isPassword && _obscured,
            autocorrect: widget.kind == AppFieldKind.text || multiline,
            enableSuggestions: !isPassword && widget.kind != AppFieldKind.email,
            inputFormatters: switch (widget.kind) {
              AppFieldKind.email => [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
              // Cifras y una coma o un punto decimal.
              AppFieldKind.decimal => [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              _ => null,
            },
            style: AppText.body.copyWith(color: colors.ink),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: colors.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.ml),
              enabledBorder: border(colors.line, AppSize.borderWidth),
              disabledBorder: border(colors.line, AppSize.borderWidth),
              focusedBorder: border(colors.primary, AppSize.focusBorderWidth),
              errorBorder: border(colors.error, AppSize.borderWidth),
              focusedErrorBorder: border(colors.error, AppSize.focusBorderWidth),
              errorStyle: AppText.small.copyWith(color: colors.error),
              errorMaxLines: 3,
              // El ojo: abierto para ver la clave, tachado para ocultarla (eAuction, Luis 14-Nov).
              suffixIcon: isPassword
                  ? IconButton(
                      onPressed: () => setState(() => _obscured = !_obscured),
                      tooltip: _obscured ? l10n.showPassword : l10n.hidePassword,
                      constraints: const BoxConstraints.tightFor(width: AppSize.touch, height: AppSize.touch),
                      icon: Icon(
                        _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: AppSize.iconSmall,
                        color: colors.muted,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
