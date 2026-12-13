import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'preferences.dart';

// Lo que la 2.3.1 dejó en este teléfono y la 2.5 respeta al actualizarse (maqueta 5 y doc 01, 7-Dic): el idioma (`wa_language`),
// si la introducción estaba apagada (`wa_isonboarding`) y las 12 preferencias del cronómetro (Luis, 8-Dic, recomendación 3). Se
// lee una sola vez, en el primer arranque de la 2.5. Lo que el usuario ya eligió en la 2.5 manda.
abstract interface class LegacyReader {
  Future<String?> read(String key);
  // Devuelve si quedó borrada.
  Future<bool> delete(String key);
}

// La 2.3.1 escribió con estas opciones (`general_provider.dart:16`): en Android, `encryptedSharedPreferences`, que
// `flutter_secure_storage` 11 migra solo; en iOS, `first_unlock`.
class SecureLegacyReader implements LegacyReader {
  const SecureLegacyReader();

  static const _storage = FlutterSecureStorage(iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock));

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (error) {
      // Leer lo viejo nunca impide arrancar.
      debugPrint('SecureLegacyReader.read $key => $error');
      return null;
    }
  }

  @override
  Future<bool> delete(String key) async {
    try {
      await _storage.delete(key: key);
      return true;
    } catch (error) {
      debugPrint('SecureLegacyReader.delete $key => ${error.runtimeType}');
      return false;
    }
  }
}

abstract final class LegacyV231 {
  static const languageKey = 'wa_language';
  static const onboardingKey = 'wa_isonboarding';
  // Las preferencias del cronómetro, con las mismas claves sin prefijo (`cmp_preferences.dart`), guardadas como texto.
  static const chronometerKeys = [
    'workoutSurface',
    'unassignedHorseColor',
    'workoutColor',
    'lapFontColor',
    'partialFontColor',
    'totalFontColor',
    'speedFontColor',
    'isFirstCall',
    'isPaddock',
    'isHorseRunning',
    'isSaveOnStop',
    'useVolumeButtons',
  ];

  // La 2.3.1 guardaba la contraseña en claro para entrar con Face ID; la 2.5 guarda la sesión, nunca la clave. Se borra sin leerla,
  // como hizo eAuction 2.0 con la suya (doc 01, 12-Dic). Si el teléfono no deja, se intenta en el próximo arranque.
  static const biometricPasswordKey = 'wa_biometric_password';

  static Future<void> forgetPassword(AppPreferences preferences, LegacyReader reader) async {
    if (preferences.legacyPasswordForgotten) return;
    if (await reader.delete(biometricPasswordKey)) await preferences.setLegacyPasswordForgotten();
  }

  static Future<void> importOnce(AppPreferences preferences, LegacyReader reader) async {
    if (preferences.legacyImported) return;
    final language = await reader.read(languageKey);
    if (preferences.languageCode == null && (language == 'es' || language == 'en')) {
      await preferences.setLanguageCode(language!);
    }
    // Solo un «false» explícito apaga la bienvenida: sin valor, la 2.3.1 también la mostraba.
    final onboarding = await reader.read(onboardingKey);
    if (!preferences.hasOnboardingChoice && onboarding == 'false') {
      await preferences.setOnboardingEnabled(false);
    }
    // Tal cual, como texto: `ChronometerPreferences.fromJson` las entiende y las sube con su tipo. Quedan por subir, sin hora y
    // sin dueño, para que no le ganen a lo que la cuenta ya tenga de otro teléfono.
    final chronometer = <String, String>{};
    for (final key in chronometerKeys) {
      final value = await reader.read(key);
      if (value != null) chronometer[key] = value;
    }
    if (preferences.chronometerJson == null && chronometer.isNotEmpty) {
      await preferences.saveChronometer(json: jsonEncode(chronometer), updatedAt: null, pending: true, owner: null);
    }
    await preferences.setLegacyImported();
  }
}
