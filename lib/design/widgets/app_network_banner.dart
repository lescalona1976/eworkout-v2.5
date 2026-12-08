import 'package:flutter/material.dart';

import '../tokens.dart';

enum AppNetworkBannerKind { offline, serverDown, back }

// La franja de conectividad, única para toda la app, como la de eAuction: la monta `ConnectivityHost` arriba de todo.
// Ocupa la barra de estado del teléfono, así que lleva su propio margen superior.
class AppNetworkBanner extends StatelessWidget {
  const AppNetworkBanner({super.key, required this.kind, required this.text});

  final AppNetworkBannerKind kind;
  final String text;

  @override
  Widget build(BuildContext context) {
    final (icon, background) = switch (kind) {
      AppNetworkBannerKind.offline => (Icons.wifi_off_rounded, AppPalette.networkOffline),
      AppNetworkBannerKind.serverDown => (Icons.cloud_off_rounded, AppPalette.networkServerDown),
      AppNetworkBannerKind.back => (Icons.wifi_rounded, AppPalette.networkBack),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: background,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.ml,
            MediaQuery.paddingOf(context).top + AppSpace.xs,
            AppSpace.ml,
            AppSpace.sm,
          ),
          child: Row(
            children: [
              Icon(icon, size: AppSize.iconSmall, color: AppPalette.white),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Text(text, style: AppText.label.copyWith(color: AppPalette.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
