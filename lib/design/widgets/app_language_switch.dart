import 'package:flutter/material.dart';

import '../tokens.dart';

// El selector ES · EN de eAuction, en el login y en la bienvenida. No guarda nada: quien lo usa decide qué hacer con el idioma.
class AppLanguageSwitch extends StatelessWidget {
  const AppLanguageSwitch({
    super.key,
    required this.languageCode,
    required this.onChanged,
    required this.semanticLabel,
    this.onDark = false,
  });

  final String languageCode;
  final ValueChanged<String> onChanged;
  final String semanticLabel;
  final bool onDark;

  static const codes = ['es', 'en'];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = onDark ? AppPalette.onDarkLine : colors.line;
    final selectedBackground = onDark ? AppPalette.white : colors.primary;
    final selectedText = onDark ? AppPalette.night : colors.onPrimary;
    final idleText = onDark ? AppPalette.onDarkSoft : colors.muted;

    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.xxs),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final code in codes)
              Semantics(
                selected: code == languageCode,
                button: true,
                label: code == 'es' ? 'Español' : 'English',
                excludeSemantics: true,
                child: InkWell(
                  key: ValueKey('language-$code'),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  onTap: code == languageCode ? null : () => onChanged(code),
                  child: AnimatedContainer(
                    duration: AppDuration.quick,
                    constraints: const BoxConstraints(
                      minWidth: AppSize.languageOptionWidth,
                      minHeight: AppSize.languageOption,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
                    decoration: BoxDecoration(
                      color: code == languageCode ? selectedBackground : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      code.toUpperCase(),
                      style: AppText.chip.copyWith(color: code == languageCode ? selectedText : idleText),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
