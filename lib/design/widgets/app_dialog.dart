import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_button.dart';

// El diálogo único de eAuction: la base de la actualización obligatoria y de la sesión cerrada desde otro aparato. Devuelve true si
// se tocó la acción principal.
Future<bool> showAppDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String primaryLabel,
  // Todo botón de un diálogo lleva su ícono (eAuction, Luis 11-Nov).
  required IconData primaryIcon,
  String? secondaryLabel,
  IconData secondaryIcon = Icons.close_rounded,
  // Sin salida: la actualización obligatoria no se puede cerrar.
  bool dismissible = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: dismissible,
    barrierColor: AppPalette.scrim,
    builder: (context) {
      final colors = context.colors;
      return PopScope(
        canPop: dismissible,
        child: Dialog(
          backgroundColor: colors.card,
          insetPadding: const EdgeInsets.all(AppSpace.xl),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
            // Con la letra grande del teléfono, en uno chico, el contenido corre en vez de desbordarse.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: AppText.title.copyWith(color: colors.ink)),
                  ),
                  const SizedBox(height: AppSpace.s),
                  Text(message, style: AppText.small.copyWith(color: colors.muted)),
                  const SizedBox(height: AppSpace.l),
                  AppButton(label: primaryLabel, icon: primaryIcon, onPressed: () => Navigator.of(context).pop(true)),
                  if (secondaryLabel != null) ...[
                    const SizedBox(height: AppSpace.s),
                    AppButton(
                      label: secondaryLabel,
                      icon: secondaryIcon,
                      variant: AppButtonVariant.outline,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  return result ?? false;
}
