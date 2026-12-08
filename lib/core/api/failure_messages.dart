import '../../l10n/app_localizations.dart';
import '../network/connectivity_controller.dart';
import 'api_failure.dart';

// Lo que ve el usuario ante cada fallo, traducido por `code` (CLAUDE.md: la app traduce por `code`). Devuelve null cuando el
// fallo ya lo atiende un aviso global, para no mostrarlo dos veces. Los códigos de cada función se agregan con su tramo.
//
// `network` es el estado de red de ese momento (`connectivityProvider`; el cliente lo actualiza antes de lanzar el fallo). Con él
// se separa «sin señal» de «el servidor no contesta»: con el API apagado y el teléfono con red, decir «sin conexión a internet»
// engaña (prueba de Luis en el simulador, 7-Dic).
String? failureMessage(AppLocalizations l10n, ApiFailure failure, {NetworkStatus? network}) {
  switch (failure.kind) {
    case FailureKind.noConnection:
      return network == NetworkStatus.serverDown ? l10n.errorServerUnreachable : l10n.errorNoConnection;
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
