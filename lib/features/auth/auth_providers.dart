import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_failure.dart';
import '../../core/session/session_controller.dart';
import 'auth_api.dart';
import 'auth_models.dart';

// Las acciones del acceso: llaman al API y dejan la sesión abierta. Las pantallas solo manejan su formulario y su espera
// (eAuction `auth_providers.dart`).
class AuthActions {
  AuthActions(this._ref);

  final Ref _ref;

  AuthApi get _api => _ref.read(authApiProvider);
  SessionController get _session => _ref.read(sessionProvider.notifier);

  Future<void> signIn({required String email, required String password}) async {
    final result = await _api.login(email: email, password: password);
    await _session.establish(result);
  }

  Future<PendingVerification> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phoneNumber,
  }) => _api.register(
    firstName: firstName,
    lastName: lastName,
    email: email,
    password: password,
    phoneNumber: phoneNumber,
  );

  Future<void> verifyEmail({required String email, required String code}) async {
    final result = await _api.verifyEmail(email: email, code: code);
    await _session.establish(result);
  }

  Future<PendingVerification> resendCode(String email) => _api.resendCode(email);

  Future<PendingVerification> changeEmail({
    required String email,
    required String password,
    required String newEmail,
  }) => _api.changeEmail(email: email, password: password, newEmail: newEmail);

  // Libera el aparato elegido y vuelve a entrar con las mismas credenciales.
  Future<void> releaseAndSignIn({required String email, required String password, required String deviceId}) async {
    await _api.releaseDevice(email: email, password: password, deviceId: deviceId);
    await signIn(email: email, password: password);
  }

  Future<void> forgotPassword(String email) => _api.forgotPassword(email);
}

final authActionsProvider = Provider<AuthActions>(AuthActions.new);

Map<String, dynamic>? _details(ApiFailure failure) {
  final details = failure.details;
  return details is Map ? Map<String, dynamic>.from(details) : null;
}

// El detalle del límite, si el fallo es un 409 DEVICE_LIMIT.
DeviceLimit? deviceLimitOf(ApiFailure failure) {
  if (!failure.hasCode(ApiFailure.deviceLimit)) return null;
  final details = _details(failure);
  if (details == null) return const DeviceLimit();
  try {
    return DeviceLimit.fromJson(details);
  } catch (_) {
    return const DeviceLimit();
  }
}

// El correo por verificar, si el login respondió 403 EMAIL_NOT_VERIFIED.
PendingVerification? pendingVerificationOf(ApiFailure failure, String email) {
  if (!failure.hasCode(ApiFailure.emailNotVerified)) return null;
  final details = _details(failure) ?? const {};
  return PendingVerification(
    email: (details['email'] as String?) ?? email,
    resendAfterSeconds: (details['resendAfterSeconds'] as num?)?.toInt() ?? 120,
    devCode: details['devCode'] as String?,
  );
}

// Los segundos que faltan para poder reenviar, si el fallo es RESEND_TOO_SOON.
int? retryAfterOf(ApiFailure failure) {
  if (!failure.hasCode(ApiFailure.resendTooSoon)) return null;
  return (_details(failure)?['retryAfterSeconds'] as num?)?.toInt();
}

// Los intentos que quedan, si el código no es correcto.
int? attemptsLeftOf(ApiFailure failure) {
  if (!failure.hasCode(ApiFailure.invalidCode)) return null;
  return (_details(failure)?['attemptsLeft'] as num?)?.toInt();
}
