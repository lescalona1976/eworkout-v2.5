import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/config.dart';
import '../storage/secure_store.dart';

// Lo que el API pide del aparato en el login, el registro y la verificación (auth.schema.ts), como eAuction.
@immutable
class DeviceProfile {
  const DeviceProfile({
    required this.deviceId,
    required this.platform,
    required this.brand,
    required this.model,
    this.osVersion,
  });

  final String deviceId;
  final String platform;
  final String brand;
  final String model;
  final String? osVersion;

  Map<String, Object> toJson() => {
    'deviceId': deviceId,
    'platform': platform,
    'deviceBrand': brand,
    'deviceModel': model,
    'appVersion': AppConfig.appVersion,
    'osVersion': ?osVersion,
  };

  // Viaja en todas las peticiones: el User-Agent de Dio no dice nada del aparato.
  String get userAgent => 'EquitimeChronometer/${AppConfig.appVersion} ($platform; ${osVersion ?? '-'}; $brand $model)';
}

// El identificador es un UUID que se crea una vez y no cambia; no se borra al cerrar sesión, porque entonces cada cierre contaría
// como un aparato nuevo (eAuction, lección de su 1.0).
class DeviceIdentity {
  DeviceIdentity(this._store, [DeviceInfoPlugin? plugin]) : _plugin = plugin ?? DeviceInfoPlugin();

  final SecureStore _store;
  final DeviceInfoPlugin _plugin;
  Future<DeviceProfile>? _profile;

  Future<DeviceProfile> load() => _profile ??= _read();

  Future<DeviceProfile> _read() async {
    var deviceId = await _store.read(SecureStore.deviceIdKey);
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = const Uuid().v4();
      await _store.write(SecureStore.deviceIdKey, deviceId);
    }

    // Leer el aparato nunca impide entrar: si falla, van valores genéricos.
    var platform = Platform.isIOS ? 'iOS' : 'Android';
    var brand = Platform.isIOS ? 'Apple' : 'Android';
    var model = 'Unknown';
    String? osVersion;
    try {
      if (Platform.isIOS) {
        final ios = await _plugin.iosInfo;
        model = ios.modelName.isNotEmpty ? ios.modelName : ios.utsname.machine;
        osVersion = 'iOS ${ios.systemVersion}';
      } else if (Platform.isAndroid) {
        final android = await _plugin.androidInfo;
        brand = _capitalize(android.manufacturer.isNotEmpty ? android.manufacturer : android.brand);
        model = android.model;
        osVersion = 'Android ${android.version.release}';
      } else {
        platform = Platform.operatingSystem;
      }
    } catch (error) {
      debugPrint('DeviceIdentity => $error');
    }

    return DeviceProfile(
      deviceId: deviceId,
      platform: _limit(platform, 16),
      brand: _limit(brand, 64),
      model: _limit(model.isEmpty ? 'Unknown' : model, 64),
      osVersion: osVersion == null ? null : _limit(osVersion, 64),
    );
  }

  // Los largos que acepta el API (auth.schema.ts).
  static String _limit(String value, int max) => value.length <= max ? value : value.substring(0, max);

  static String _capitalize(String value) => value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
}

final deviceIdentityProvider = Provider<DeviceIdentity>((ref) => DeviceIdentity(ref.watch(secureStoreProvider)));
