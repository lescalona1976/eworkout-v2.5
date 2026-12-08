import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens.dart';

// El código de 6 cifras del correo (maqueta 4, pantalla 6): seis casillas grandes, una por cifra, para usuarios mayores. Debajo
// hay un solo campo invisible que recibe el teclado numérico y el código que ofrece el teléfono desde el correo o el SMS.
class AppCodeField extends StatefulWidget {
  const AppCodeField({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.length = 6,
    this.enabled = true,
    this.onCompleted,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final String semanticLabel;
  final int length;
  final bool enabled;
  final bool autofocus;
  // Al escribir la última cifra.
  final ValueChanged<String>? onCompleted;

  @override
  State<AppCodeField> createState() => _AppCodeFieldState();
}

class _AppCodeFieldState extends State<AppCodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = widget.controller.text;
    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpace.s),
              Expanded(
                child: Container(
                  height: AppSize.codeBox,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                    border: Border.all(
                      // La casilla que sigue, marcada mientras el campo tiene el foco.
                      color: _focus.hasFocus && i == text.length.clamp(0, widget.length - 1)
                          ? colors.primary
                          : colors.line,
                      width: _focus.hasFocus && i == text.length.clamp(0, widget.length - 1)
                          ? AppSize.focusBorderWidth
                          : AppSize.borderWidth,
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: Text(i < text.length ? text[i] : '', style: AppText.codeDigit.copyWith(color: colors.ink)),
                  ),
                ),
              ),
            ],
          ],
        ),
        // El campo de verdad, encima y transparente: recibe el toque, el teclado y el pegado.
        Positioned.fill(
          child: Semantics(
            label: widget.semanticLabel,
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              enabled: widget.enabled,
              autofocus: widget.autofocus,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              onChanged: (value) {
                if (value.length == widget.length) widget.onCompleted?.call(value);
              },
              showCursor: false,
              enableInteractiveSelection: false,
              style: AppText.codeDigit.copyWith(color: Colors.transparent),
              decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
            ),
          ),
        ),
      ],
    );
  }
}
