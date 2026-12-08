import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/connectivity_controller.dart';
import '../design/tokens.dart';
import '../design/widgets/app_network_banner.dart';
import '../l10n/app_localizations.dart';

// Monta una sola vez, arriba de toda la app, la franja de conectividad, la de eAuction 2.0 (su 360_CONECTIVIDAD_20261110.md).
// Mientras dure la falla, la franja se queda; al volver la conexión, «Conexión restablecida» un momento. Empuja el contenido
// hacia abajo en vez de taparlo. En eWorkout la franja solo informa: sin señal, todo se sigue guardando en el teléfono.
class ConnectivityHost extends ConsumerStatefulWidget {
  const ConnectivityHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConnectivityHost> createState() => _ConnectivityHostState();
}

class _ConnectivityHostState extends ConsumerState<ConnectivityHost> {
  AppNetworkBannerKind? _kind;
  Timer? _hideBack;

  @override
  void dispose() {
    _hideBack?.cancel();
    super.dispose();
  }

  void _onStatus(NetworkStatus? previous, NetworkStatus next) {
    _hideBack?.cancel();
    final AppNetworkBannerKind? kind = switch (next) {
      NetworkStatus.offline => AppNetworkBannerKind.offline,
      NetworkStatus.serverDown => AppNetworkBannerKind.serverDown,
      NetworkStatus.online when NetworkStatus.recovered(previous, next) => AppNetworkBannerKind.back,
      _ => null,
    };
    setState(() => _kind = kind);
    if (kind == AppNetworkBannerKind.back) {
      _hideBack = Timer(AppDuration.networkBackNotice, () {
        if (mounted) setState(() => _kind = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Escucharlo también lo arranca: la app sabe su estado de red desde el primer cuadro.
    ref.listen<NetworkStatus>(connectivityProvider, _onStatus);
    final kind = _kind;
    final l10n = AppLocalizations.of(context);
    final text = switch (kind) {
      AppNetworkBannerKind.offline => l10n.networkOffline,
      AppNetworkBannerKind.serverDown => l10n.networkServerDown,
      AppNetworkBannerKind.back => l10n.networkBack,
      null => '',
    };
    return Column(
      children: [
        AnimatedSize(
          duration: AppDuration.quick,
          alignment: Alignment.topCenter,
          child: kind == null ? const SizedBox(width: double.infinity) : AppNetworkBanner(kind: kind, text: text),
        ),
        Expanded(
          // Con la franja a la vista, ella ya ocupa la barra de estado: la pantalla no la repite.
          child: MediaQuery.removePadding(context: context, removeTop: kind != null, child: widget.child),
        ),
      ],
    );
  }
}
