import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Las preferencias del teléfono que no son secretas, como eAuction 2.0 (`preferences.dart`). Las claves llevan `ew2_` para no
// mezclarse con las de la 2.3.1.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardingKey = 'ew2_onboarding';
  static const _languageKey = 'ew2_language';
  static const _biometricKey = 'ew2_biometric';
  // Si ya se leyó lo que dejó la 2.3.1 en este teléfono: se hace una sola vez.
  static const _legacyImportedKey = 'ew2_legacyImported';

  // La bienvenida sale en cada arranque mientras esté encendida (eAuction, maqueta 5).
  bool get onboardingEnabled => _prefs.getBool(_onboardingKey) ?? true;
  bool get hasOnboardingChoice => _prefs.containsKey(_onboardingKey);
  Future<void> setOnboardingEnabled(bool value) => _prefs.setBool(_onboardingKey, value);

  String? get languageCode => _prefs.getString(_languageKey);
  Future<void> setLanguageCode(String value) => _prefs.setString(_languageKey, value);

  // Entrar con Face ID o la huella. Solo desbloquea la sesión guardada: no guarda la clave.
  bool get biometricEnabled => _prefs.getBool(_biometricKey) ?? false;
  Future<void> setBiometricEnabled(bool value) => _prefs.setBool(_biometricKey, value);

  bool get legacyImported => _prefs.getBool(_legacyImportedKey) ?? false;
  Future<void> setLegacyImported() => _prefs.setBool(_legacyImportedKey, true);
}

// Se crea en main.dart, antes de arrancar, y se inyecta aquí.
final preferencesProvider = Provider<AppPreferences>(
  (ref) => throw UnimplementedError('preferencesProvider se inyecta en main.dart'),
);

// El idioma de la app, como eAuction (Luis, 7-Dic): el elegido y guardado manda (también el que se trajo de la 2.3.1); si no hay,
// el del teléfono: español si está en español, inglés en cualquier otro caso.
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.watch(preferencesProvider).languageCode;
    if (saved == 'es' || saved == 'en') return Locale(saved!);
    return Locale(deviceLanguage(PlatformDispatcher.instance.locale));
  }

  static String deviceLanguage(Locale locale) => locale.languageCode == 'es' ? 'es' : 'en';

  Future<void> select(String languageCode) async {
    state = Locale(languageCode);
    await ref.read(preferencesProvider).setLanguageCode(languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

class OnboardingEnabledController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferencesProvider).onboardingEnabled;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(preferencesProvider).setOnboardingEnabled(value);
  }
}

final onboardingEnabledProvider = NotifierProvider<OnboardingEnabledController, bool>(OnboardingEnabledController.new);

class BiometricEnabledController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferencesProvider).biometricEnabled;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(preferencesProvider).setBiometricEnabled(value);
  }
}

final biometricEnabledProvider = NotifierProvider<BiometricEnabledController, bool>(BiometricEnabledController.new);
