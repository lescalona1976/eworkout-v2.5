import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../tokens.dart';
import 'app_message.dart';

// El error de una acción, junto a su botón. Si la falla es de red o de servidor, se pinta la versión compacta del mensaje de
// «Mis dispositivos» (`AppLoadFailure`): el mismo ícono y el mismo título, y un texto que pide volver a intentar, porque una
// acción no se repite sola (Luis, 14-Dic). Cualquier otro error queda como el aviso rojo de los formularios (eAuction).
//
// Recibe el texto que ya dio `failureMessage`: sus textos de red son únicos y vienen de l10n, así que compararlos basta y las
// pantallas no cambian cómo guardan su error.
class AppErrorMessage extends StatelessWidget {
  const AppErrorMessage({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final (IconData, String, String)? network = text == l10n.errorNoConnection
        ? (Icons.wifi_off_rounded, l10n.stateOfflineTitle, l10n.stateActionOfflineBody)
        : text == l10n.errorServer || text == l10n.errorTimeout
        ? (Icons.cloud_off_rounded, l10n.stateServerDownTitle, l10n.stateActionServerDownBody)
        : null;
    if (network == null) return AppMessage(text: text, kind: AppMessageKind.error);
    final (icon, title, body) = network;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.m),
        decoration: BoxDecoration(color: colors.surfaceMid, borderRadius: BorderRadius.circular(AppRadius.field)),
        child: Row(
          children: [
            Icon(icon, size: AppSize.iconXl, color: colors.muted),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.body.copyWith(color: colors.ink, fontWeight: FontWeight.w700),
                  ),
                  Text(body, style: AppText.small.copyWith(color: colors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
