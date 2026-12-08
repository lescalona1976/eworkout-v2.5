import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/session_models.dart';

// Tu cuenta (Más; `api_v2/02-MAS.md`, sección 3), la de eAuction 2.0 (`me_api.dart`): el perfil, la clave, borrar la cuenta,
// tus aparatos, tus accesos, el soporte y las preferencias del cronómetro. Todo pide red: nunca va a una cola, y la clave nunca
// viaja con el perfil.

// Un aparato con tu sesión abierta.
class MeDevice {
  const MeDevice({
    required this.deviceId,
    required this.name,
    required this.place,
    required this.lastSeenAt,
    required this.current,
  });

  factory MeDevice.fromJson(Map<String, dynamic> json) {
    String text(String key) => '${json[key] ?? ''}'.trim();
    final model = [text('deviceBrand'), text('deviceModel')].where((part) => part.isNotEmpty).join(' ');
    return MeDevice(
      deviceId: text('deviceId'),
      name: model.isEmpty ? text('platform') : model,
      place: [text('city'), text('country')].where((part) => part.isNotEmpty).join(', '),
      lastSeenAt: DateTime.tryParse(text('lastSeenAt').replaceFirst(' ', 'T')),
      current: json['current'] == true,
    );
  }

  final String deviceId;
  final String name;
  final String place;
  final DateTime? lastSeenAt;
  final bool current;
}

// Un acceso a tu cuenta: cuándo y desde dónde.
class MeLogin {
  const MeLogin({required this.at, required this.place});

  factory MeLogin.fromJson(Map<String, dynamic> json) {
    String text(String key) => '${json[key] ?? ''}'.trim();
    return MeLogin(
      at: DateTime.tryParse(text('registerDate').replaceFirst(' ', 'T')),
      place: [text('city'), text('regionName'), text('country')].where((part) => part.isNotEmpty).toSet().join(', '),
    );
  }

  final DateTime? at;
  final String place;
}

// Lo que guarda la cuenta de las preferencias del cronómetro: los valores tal cual (los interpreta
// `ChronometerPreferences.fromJson`), su hora y, al guardar, si se aplicaron o ganó lo que ya estaba (02-MAS, 3.5).
typedef StoredPreferences = ({Map<String, dynamic> chronometer, DateTime? updatedAt, bool applied});

class MeApi {
  MeApi(this._client);

  final ApiClient _client;

  // El API responde el perfil entero, sin envoltura (02-MAS, 3.1 y 3.2).
  Future<AuthUser> profile() async => AuthUser.fromJson(await _client.get('/me'));

  // Solo lo que cambió. Sin correo: es de solo lectura (Luis, 8-Dic). `profileMedia: null` quita la foto.
  Future<AuthUser> updateProfile(Map<String, Object?> changes) async =>
      AuthUser.fromJson(await _client.patch('/me', body: changes));

  Future<void> changePassword({required String current, required String next}) =>
      _client.post('/me/password', body: {'currentPassword': current, 'newPassword': next});

  // Irreversible: el API comprueba la clave (en la 2.3.1 decía «eliminada» aunque fallara, D-1).
  Future<void> deleteAccount(String currentPassword) =>
      _client.delete('/me', body: {'currentPassword': currentPassword});

  // Liberar otro aparato tuyo: la ruta del límite de aparatos (`POST /auth/devices/release`), con tu correo y tu clave.
  Future<void> releaseDevice({required String email, required String password, required String deviceId}) =>
      _client.post(
        '/auth/devices/release',
        body: {'email': email, 'password': password, 'releaseDeviceId': deviceId},
        authenticated: false,
      );

  Future<List<MeDevice>> devices() async {
    final json = await _client.get('/me/devices');
    return [
      for (final item in json['devices'] as List? ?? const [])
        if (item is Map) MeDevice.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  // Los del último mes, hasta 20: el API ya los recorta (02-MAS, 3.4).
  Future<List<MeLogin>> logins() async {
    final json = await _client.get('/me/logins');
    return [
      for (final item in json['logins'] as List? ?? const [])
        if (item is Map) MeLogin.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  // Devuelve el número de solicitud que llega en el correo.
  Future<int?> sendSupport(String message) async {
    final json = await _client.post('/me/support', body: {'message': message});
    final number = json['requestNumber'];
    return number is int ? number : int.tryParse('${number ?? ''}');
  }

  Future<StoredPreferences> preferences() async => _stored(await _client.get('/me/preferences'));

  Future<StoredPreferences> savePreferences(Map<String, Object> chronometer, DateTime updatedAt) async => _stored(
    await _client.put(
      '/me/preferences',
      body: {'chronometer': chronometer, 'updatedAt': updatedAt.toUtc().toIso8601String()},
    ),
  );

  static StoredPreferences _stored(Map<String, dynamic> json) => (
    chronometer: json['chronometer'] is Map
        ? Map<String, dynamic>.from(json['chronometer'] as Map)
        : <String, dynamic>{},
    updatedAt: DateTime.tryParse('${json['updatedAt'] ?? ''}'),
    applied: json['applied'] != false,
  );
}

final meApiProvider = Provider<MeApi>((ref) => MeApi(ref.watch(apiClientProvider)));
