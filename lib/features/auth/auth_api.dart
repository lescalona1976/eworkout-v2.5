import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/device_identity.dart';
import '../../core/session/session_models.dart';
import '../../core/storage/preferences.dart';
import 'auth_models.dart';

// Las rutas de /auth que usa el acceso (01-ACCESO.md). Ninguna lleva token: quien llega aquí aún no lo tiene. Como eAuction
// `auth_api.dart`, más la verificación del correo con el código de 6 cifras.
class AuthApi {
  AuthApi(this._client, this._identity, this._language);

  final ApiClient _client;
  final DeviceIdentity _identity;
  // El idioma elegido en la app («es» o «en»), leído al momento de enviar: el API escribe en él sus correos.
  final String Function() _language;

  Future<AuthResult> login({required String email, required String password}) async {
    final device = await _identity.load();
    final json = await _client.post(
      '/auth/login',
      body: {'email': email.trim(), 'password': password, ...device.toJson(), 'language': _language()},
      authenticated: false,
    );
    return AuthResult.fromJson(json);
  }

  // Crea la cuenta y manda el código. No abre sesión: se entra al verificar (Luis, 7-Dic).
  Future<PendingVerification> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    final device = await _identity.load();
    final phone = phoneNumber?.trim() ?? '';
    final json = await _client.post(
      '/auth/register',
      body: {
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': email.trim(),
        'password': password,
        if (phone.isNotEmpty) 'phoneNumber': phone,
        ...device.toJson(),
        'language': _language(),
      },
      authenticated: false,
    );
    return PendingVerification.fromJson(json);
  }

  // El código correcto abre la sesión en este aparato.
  Future<AuthResult> verifyEmail({required String email, required String code}) async {
    final device = await _identity.load();
    final json = await _client.post(
      '/auth/email/verify',
      body: {'email': email.trim(), 'code': code, ...device.toJson(), 'language': _language()},
      authenticated: false,
    );
    return AuthResult.fromJson(json);
  }

  Future<PendingVerification> resendCode(String email) async {
    final json = await _client.post(
      '/auth/email/code',
      body: {'email': email.trim(), 'language': _language()},
      authenticated: false,
    );
    return PendingVerification(
      email: email.trim(),
      resendAfterSeconds: (json['resendAfterSeconds'] as num?)?.toInt() ?? 120,
      devCode: json['devCode'] as String?,
    );
  }

  // «¿Correo equivocado? Cámbialo»: con la clave, porque aún no hay sesión.
  Future<PendingVerification> changeEmail({
    required String email,
    required String password,
    required String newEmail,
  }) async {
    final json = await _client.post(
      '/auth/email/change',
      body: {'email': email.trim(), 'password': password, 'newEmail': newEmail.trim(), 'language': _language()},
      authenticated: false,
    );
    return PendingVerification.fromJson(json);
  }

  Future<void> forgotPassword(String email) => _client.post(
    '/auth/password/forgot',
    body: {'email': email.trim(), 'language': _language()},
    authenticated: false,
  );

  // Con correo y clave, no con token: quien llega aquí viene del aviso de límite.
  Future<bool> releaseDevice({required String email, required String password, required String deviceId}) async {
    final json = await _client.post(
      '/auth/devices/release',
      body: {'email': email.trim(), 'password': password, 'releaseDeviceId': deviceId},
      authenticated: false,
    );
    return json['released'] == true;
  }
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(
    ref.watch(apiClientProvider),
    ref.watch(deviceIdentityProvider),
    () => ref.read(localeProvider).languageCode,
  ),
);
