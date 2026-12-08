import 'package:flutter/material.dart';

import '../tokens.dart';

// El campo de búsqueda de eAuction 2.0 (`app_search_field.dart`), igual: el recuadro de esquinas de 12 con la lupa adentro a la
// izquierda y la «X» a la derecha. En eWorkout el color del modo de eAuction es el principal. Sin `onClose`, la «X» aparece
// solo con texto y solo borra el texto (360 de Caballos, 4.1: la X ya no limpia los favoritos, como hacía la 2.3.1).
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onClose,
    this.closeTooltip,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClose;
  final String? closeTooltip;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: color, width: AppSize.borderWidth),
    );

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final showX = onClose != null || value.text.isNotEmpty;
        return TextField(
          controller: controller,
          // Tocar fuera del campo cierra el teclado (eAuction, Luis 17-Nov).
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          autofocus: autofocus,
          textInputAction: TextInputAction.search,
          style: AppText.body.copyWith(color: colors.ink),
          cursorColor: colors.primary,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colors.card,
            hintText: hint,
            hintStyle: AppText.body.copyWith(color: colors.muted),
            contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.ms),
            prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
            suffixIcon: showX
                ? IconButton(
                    icon: Icon(Icons.close_rounded, color: colors.primary),
                    tooltip: closeTooltip,
                    onPressed: () {
                      if (onClose != null) return onClose!();
                      controller.clear();
                      onChanged?.call('');
                    },
                  )
                : null,
            enabledBorder: border(colors.line),
            focusedBorder: border(colors.primary),
            border: border(colors.line),
          ),
          onChanged: onChanged,
          onSubmitted: onSubmitted,
        );
      },
    );
  }
}
