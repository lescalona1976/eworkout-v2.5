import '../../l10n/app_localizations.dart';
import '../network/connectivity_controller.dart';
import 'api_failure.dart';

// Lo que ve el usuario ante cada fallo, traducido por `code` (CLAUDE.md: la app traduce por `code`). Devuelve null cuando el
// fallo ya lo atiende un aviso global, para no mostrarlo dos veces. Los códigos de cada función se agregan con su tramo.
//
// Los textos son los de eAuction 2.0, tal cual. La única extensión: `network`, el estado de red de ese momento
// (`connectivityProvider`; el cliente lo actualiza antes de lanzar el fallo). Con red y el API sin contestar, el mensaje es el de
// servidor de eAuction («El servidor no responde ahora…»), no «Revisa tu internet»: decir eso con el teléfono conectado engaña
// (prueba de Luis en el simulador, 7-Dic). Concuerda con la franja, que en ese caso dice «No hay comunicación con el servidor».
String? failureMessage(AppLocalizations l10n, ApiFailure failure, {NetworkStatus? network}) {
  switch (failure.kind) {
    case FailureKind.noConnection:
      return network == NetworkStatus.serverDown ? l10n.errorServer : l10n.errorNoConnection;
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
        // Más (02-MAS, 3.7): la foto, mientras el API no tenga dónde guardarla.
        'STORAGE_UNAVAILABLE' => l10n.errorStorageUnavailable,
        // Trabajos (04-TRABAJOS): compartir, editar y comentar. Antes caían en «Algo salió mal» (prueba de Luis, 8-Dic).
        'WORKOUT_NOT_FOUND' => l10n.errorWorkoutNotFound,
        // La bandeja (08-AVISOS): una notificación ajena o que ya no está.
        'NOTIFICATION_NOT_FOUND' => l10n.errorNotificationNotFound,
        // La llamada llegó sin un permiso válido (la renovación de la sesión falló sin cerrarla).
        ApiFailure.unauthorized => l10n.errorSessionCheck,
        'FORBIDDEN' => l10n.errorForbidden,
        'ACCESS_BLOCKED' => l10n.errorAccessBlocked,
        'VALIDATION_FAILED' => l10n.errorValidation,
        'INTERNAL_ERROR' => l10n.errorServer,
        _ => l10n.errorGeneric,
      };
  }
}
