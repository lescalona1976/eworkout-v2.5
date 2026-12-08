import '../../l10n/app_localizations.dart';
import 'api_failure.dart';

// Lo que ve el usuario ante cada fallo, traducido por `code` (CLAUDE.md: la app traduce por `code`). Devuelve null cuando el
// fallo ya lo atiende un aviso global, para no mostrarlo dos veces. Los códigos de cada función se agregan con su tramo.
String? failureMessage(AppLocalizations l10n, ApiFailure failure) {
  switch (failure.kind) {
    case FailureKind.noConnection:
      return l10n.errorNoConnection;
    case FailureKind.timeout:
      return l10n.errorTimeout;
    case FailureKind.server:
      return l10n.errorServer;
    case FailureKind.unknown:
      return l10n.errorGeneric;
    case FailureKind.api:
      return switch (failure.code) {
        ApiFailure.updateRequired || ApiFailure.sessionKicked => null,
        'INTERNAL_ERROR' => l10n.errorServer,
        _ => l10n.errorGeneric,
      };
  }
}
