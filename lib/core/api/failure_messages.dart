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
        // El acceso (01-ACCESO.md): cada código del API con su texto, nunca el del servidor.
        ApiFailure.invalidCredentials => l10n.errorInvalidCredentials,
        ApiFailure.accountDisabled => l10n.errorAccountDisabled,
        'TOO_MANY_ATTEMPTS' => l10n.errorTooManyAttempts,
        'EMAIL_NOT_FOUND' => l10n.errorEmailNotFound,
        'EMAIL_ALREADY_USED' => l10n.errorEmailAlreadyUsed,
        ApiFailure.emailAlreadyVerified => l10n.errorEmailAlreadyVerified,
        'SAME_EMAIL' => l10n.errorSameEmail,
        ApiFailure.invalidCode => l10n.errorInvalidCode,
        ApiFailure.codeExpired => l10n.errorCodeExpired,
        ApiFailure.resendTooSoon => l10n.errorResendTooSoon,
        'RESEND_DAILY_LIMIT' => l10n.errorResendDailyLimit,
        'MAIL_UNAVAILABLE' => l10n.errorMailUnavailable,
        'VALIDATION_FAILED' => l10n.errorValidation,
        'INTERNAL_ERROR' => l10n.errorServer,
        _ => l10n.errorGeneric,
      };
  }
}
