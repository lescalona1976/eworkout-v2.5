import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

// Un aparato con la cuenta abierta, tal como lo lista el 409 DEVICE_LIMIT (eAuction `auth_models.dart`). Todo, salvo el id,
// puede faltar.
@freezed
abstract class SessionDevice with _$SessionDevice {
  const factory SessionDevice({
    required String deviceId,
    String? platform,
    String? deviceBrand,
    String? deviceModel,
    String? osVersion,
    String? city,
    String? country,
    // `AAAA-MM-DD HH:MM:SS`, en la hora de la base.
    String? lastSeenAt,
  }) = _SessionDevice;

  factory SessionDevice.fromJson(Map<String, dynamic> json) => _$SessionDeviceFromJson(json);
}

// El detalle del 409 DEVICE_LIMIT.
@freezed
abstract class DeviceLimit with _$DeviceLimit {
  const factory DeviceLimit({@Default(1) int maxDevices, @Default(<SessionDevice>[]) List<SessionDevice> devices}) =
      _DeviceLimit;

  factory DeviceLimit.fromJson(Map<String, dynamic> json) => _$DeviceLimitFromJson(json);
}

// Un correo por verificar (01-ACCESO.md §3): lo devuelven crear cuenta, el 403 EMAIL_NOT_VERIFIED del login, reenviar y cambiar
// el correo. `devCode` solo viene fuera de producción, para probar sin buzón (Luis, 7-Dic).
@freezed
abstract class PendingVerification with _$PendingVerification {
  const factory PendingVerification({required String email, @Default(120) int resendAfterSeconds, String? devCode}) =
      _PendingVerification;

  factory PendingVerification.fromJson(Map<String, dynamic> json) => _$PendingVerificationFromJson(json);
}
