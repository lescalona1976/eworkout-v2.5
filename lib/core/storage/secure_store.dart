import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// El almacenamiento seguro (Keychain en iOS, Keystore en Android), el de eAuction 2.0. Aquí solo van el identificador del
// aparato, el token de renovación y la ficha del usuario. Nunca la clave.
class SecureStore {
  SecureStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  // Los nombres de la 2.5. Si el identificador del aparato debe heredarse de la 2.3.1 (para que cuente como el mismo aparato
  // en las ranuras) sigue abierto (360_ARRANQUE_Y_ACCESO_APP_20261207.md, punto 2).
  static const deviceIdKey = 'ew2_deviceId';
  static const refreshTokenKey = 'ew2_refreshToken';
  static const userKey = 'ew2_user';

  // Un fallo del almacenamiento nunca impide entrar: se trata como «no hay dato».
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (error) {
      debugPrint('SecureStore.read $key => $error');
      return null;
    }
  }

  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (error) {
      debugPrint('SecureStore.write $key => $error');
    }
  }

  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (error) {
      debugPrint('SecureStore.delete $key => $error');
    }
  }
}

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());
