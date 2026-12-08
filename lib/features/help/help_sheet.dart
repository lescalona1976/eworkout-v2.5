import 'package:flutter/material.dart';

import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_message.dart';
import '../../design/widgets/app_sheet.dart';
import '../../l10n/app_localizations.dart';

// La ayuda «?» de cada pantalla (maqueta 4). Mientras llegan los videos de la tabla `help` con su tramo, abre una hoja con un
// texto corto de esa pantalla (Abierto 1 del 360 del arranque y el acceso).
Future<void> showHelpSheet(BuildContext context, String text) => showAppSheet<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetBody(
      title: l10n.help,
      leading: const AppSheetIcon(Icons.help_outline_rounded),
      message: text,
      children: [
        AppMessage(text: l10n.helpVideosSoon),
        const SizedBox(height: AppSpace.m),
        AppButton(
          label: l10n.close,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  },
);
