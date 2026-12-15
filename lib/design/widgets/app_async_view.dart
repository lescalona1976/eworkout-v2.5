import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../tokens.dart';
import 'app_button.dart';
import 'app_spinner.dart';

// Los estados de toda pantalla de datos (doc 03 §7). «Sin red y sin datos» es un estado propio,
// distinto de «no hay datos» (doc 03 §4.6).
enum AppLoadState { loading, data, empty, offline, serverDown, error }

// El mismo componente en todas las pantallas: la pantalla decide el estado y aquí se pinta.
// Con datos ya pintados, una falla de red no vacía la pantalla (doc 03 §4.5): eso lo decide
// `loadStateOf`, que devuelve `data` si hay algo que mostrar.
class AppAsyncView extends StatelessWidget {
  const AppAsyncView({super.key, required this.state, required this.builder, required this.emptyMessage, this.onRetry});

  final AppLoadState state;
  final WidgetBuilder builder;
  final String emptyMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      AppLoadState.loading => const Center(child: AppSpinner(size: AppSpinnerSize.large)),
      AppLoadState.data => builder(context),
      AppLoadState.empty => AppStateMessage(icon: Icons.search_off_rounded, title: emptyMessage),
      AppLoadState.offline ||
      AppLoadState.serverDown ||
      AppLoadState.error => AppLoadFailure(state: state, onRetry: onRetry),
    };
  }
}

// La falla de una carga: sin red, servidor caído o error. Es el mensaje de «Mis dispositivos» y va igual en toda pantalla
// u hoja que carga datos del API, también donde no se usa `AppAsyncView` (la bandeja, los inicios de sesión, el impacto de
// borrar un caballo). Recibe el estado de `loadStateOfError`; con otro estado no pinta nada.
class AppLoadFailure extends StatelessWidget {
  const AppLoadFailure({super.key, required this.state, this.onRetry});

  final AppLoadState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      AppLoadState.offline => AppStateMessage(
        icon: Icons.wifi_off_rounded,
        title: l10n.stateOfflineTitle,
        body: l10n.stateOfflineBody,
        onRetry: onRetry,
      ),
      AppLoadState.serverDown => AppStateMessage(
        icon: Icons.cloud_off_rounded,
        title: l10n.stateServerDownTitle,
        body: l10n.stateOfflineBody,
        onRetry: onRetry,
      ),
      AppLoadState.error => AppStateMessage(
        icon: Icons.error_outline_rounded,
        title: l10n.stateErrorTitle,
        body: l10n.stateErrorBody,
        onRetry: onRetry,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

// El mensaje de una pantalla sin datos, sin red o con error: el ícono grande, el título y, si hace falta, reintentar. Lo usan
// `AppAsyncView` y las pantallas con su propio vacío (el reporte de comentarios). El botón dice «Reintentar» salvo que la
// pantalla pida otro (los Trabajos filtrados sin resultados: «Limpiar filtros»).
class AppStateMessage extends StatelessWidget {
  const AppStateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.onRetry,
    this.actionLabel,
    this.actionIcon,
  });

  final IconData icon;
  final String title;
  final String? body;
  final VoidCallback? onRetry;
  final String? actionLabel;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSize.emptyIcon, color: colors.muted),
              const SizedBox(height: AppSpace.m),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.title.copyWith(color: colors.ink),
              ),
              if (body != null) ...[
                const SizedBox(height: AppSpace.s),
                Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: AppText.small.copyWith(color: colors.muted),
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: AppSpace.l),
                AppButton(
                  label: actionLabel ?? AppLocalizations.of(context).retry,
                  icon: actionIcon ?? Icons.refresh_rounded,
                  onPressed: onRetry,
                  variant: AppButtonVariant.outline,
                  expand: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
