import 'package:flutter/material.dart';

import '../tokens.dart';

enum AppMessageKind { success, error, info }

// Un aviso dentro de la pantalla, el de eAuction: el error de un formulario o la confirmación de un envío. Se anuncia al lector de
// pantalla en cuanto aparece.
class AppMessage extends StatelessWidget {
  const AppMessage({super.key, required this.text, this.kind = AppMessageKind.info});

  final String text;
  final AppMessageKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, tone, background) = switch (kind) {
      AppMessageKind.success => (Icons.check_circle_outline, colors.tertiary, colors.tertiaryContainer),
      AppMessageKind.error => (Icons.error_outline, colors.error, colors.errorContainer),
      AppMessageKind.info => (Icons.info_outline, colors.muted, colors.surfaceMid),
    };
    final ink = switch (kind) {
      AppMessageKind.error => colors.error,
      _ => colors.ink,
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.m),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.field)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppSize.iconSmall, color: tone),
            const SizedBox(width: AppSpace.s),
            Expanded(
              child: Text(text, style: AppText.small.copyWith(color: ink)),
            ),
          ],
        ),
      ),
    );
  }
}
