import 'dart:ui';

import 'package:flutter/material.dart' show ThemeMode;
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
  // Si ya se borró la contraseña que guardaba la 2.3.1.
  static const _legacyPasswordForgottenKey = 'ew2_legacyPasswordForgotten';
  // Sistema, claro u oscuro (Más, como eAuction `ea2_themeMode`).
  static const _themeModeKey = 'ew2_themeMode';
  // El orden de la lista de Caballos (Luis, 8-Dic), como eAuction guarda el suyo (`ea2_hipSort`).
  static const _horseSortKey = 'ew2_horseSort';
  // El formato del Calendario, mes o semana (fase 6, entrega 2): se recuerda, como el orden de Caballos.
  static const _calendarWeekKey = 'ew2_calendarWeek';
  // El periodo de Tendencias (Luis, 12-Dic): abre en el último que se eligió.
  static const _trendPeriodKey = 'ew2_trendPeriod';
  // Si ya salió la hoja previa de los recordatorios, y la de la hora exacta en Android (fase 6, 360_RECORDATORIOS_20261210):
  // una vez por teléfono, como `ea2_pushAsked` de eAuction. Después se cambian en los ajustes del teléfono.
  static const _remindersAskedKey = 'ew2_remindersAsked';
  static const _exactAlarmAskedKey = 'ew2_exactAlarmAsked';
  // Cuántas veces salió la pista de deslizar para borrar en «Agendados de hoy» (Luis, 10-Dic): las 3 primeras.
  static const _scheduledSwipeHintKey = 'ew2_scheduledSwipeHint';
  static const scheduledSwipeHintTimes = 3;
  // Las 12 preferencias del cronómetro (02-MAS, 3.5): local primero. El JSON con sus tipos, la hora del teléfono en que se
  // cambiaron, si falta subirlas a la cuenta y de qué cuenta son (para no subir las de una cuenta a otra).
  static const _chronometerKey = 'ew2_chronometer';
  static const _chronometerUpdatedAtKey = 'ew2_chronometerUpdatedAt';
  static const _chronometerPendingKey = 'ew2_chronometerPending';
  static const _chronometerOwnerKey = 'ew2_chronometerOwner';
  // La lista de la ayuda «?» (06-AYUDA): la última que bajó de `/help`, para abrir la ayuda sin red.
  static const _helpKey = 'ew2_help';
  // El trabajo del cronómetro a medias (paso 4, retomar; doc 01, 9-Dic, punto 5): uno por cuenta (Luis, 9-Dic), en
  // `ew2_chronoDraft_<idUser>`. Se escribe en cada lapso y se borra al guardar o descartar.
  static const _chronoDraftKey = 'ew2_chronoDraft';
  // La transmisión en vivo (fase 7), una por cuenta como el borrador, en `ew2_live_<idUser>`: la que está abierta, su último número,
  // los archivos que ya subieron y los cierres que esperan la red.
  static const _liveKey = 'ew2_live';
  // Si ya se mostró la hoja previa de la ubicación (clima, fase 2; doc 01, 9-Dic): sale una sola vez por teléfono, porque el
  // permiso es del teléfono y no de la cuenta.
  static const _locationAskedKey = 'ew2_locationAsked';
  // Si ya se mostró la hoja previa de la cámara del cronómetro (fase 5, como eAuction): una vez por teléfono.
  static const _cameraIntroKey = 'ew2_cameraIntroShown';
  // Cuántas veces salió la ayuda «grabar antes de la salida» (doc 01, 9-Dic): sale al arrancar con la cámara abierta sin
  // estar grabando, 3 veces como mucho; «Entendido» la da por vista para siempre.
  static const _cameraRecordTipKey = 'ew2_cameraRecordTip';
  static const cameraRecordTipTimes = 3;
  // Los videos grandes (más de 25 MB) sin Wi-Fi: preguntar, subir siempre con datos o solo con Wi-Fi (doc 01, 9-Dic). Es de
  // este teléfono, no de la cuenta: el plan de datos es de cada teléfono.
  static const _bigVideoUploadKey = 'ew2_bigVideoUpload';
  // Las cuentas borradas cuya copia falta quitar de este teléfono (`AccountWiper`): se vacía al terminar.
  static const _accountsToWipeKey = 'ew2_accountsToWipe';
  static String _chronoDraftKeyOf(String? idUser) => idUser == null ? _chronoDraftKey : '${_chronoDraftKey}_$idUser';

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

  bool get legacyPasswordForgotten => _prefs.getBool(_legacyPasswordForgottenKey) ?? false;
  Future<void> setLegacyPasswordForgotten() => _prefs.setBool(_legacyPasswordForgottenKey, true);

  String? get themeMode => _prefs.getString(_themeModeKey);
  Future<void> setThemeMode(String value) => _prefs.setString(_themeModeKey, value);

  String? get horseSort => _prefs.getString(_horseSortKey);

  bool get calendarWeek => _prefs.getBool(_calendarWeekKey) ?? false;
  Future<void> setCalendarWeek(bool value) => _prefs.setBool(_calendarWeekKey, value);

  String? get trendPeriod => _prefs.getString(_trendPeriodKey);
  Future<void> setTrendPeriod(String value) => _prefs.setString(_trendPeriodKey, value);

  bool get remindersAsked => _prefs.getBool(_remindersAskedKey) ?? false;
  Future<void> setRemindersAsked() => _prefs.setBool(_remindersAskedKey, true);
  bool get exactAlarmAsked => _prefs.getBool(_exactAlarmAskedKey) ?? false;
  Future<void> setExactAlarmAsked() => _prefs.setBool(_exactAlarmAskedKey, true);
  int get scheduledSwipeHintShown => _prefs.getInt(_scheduledSwipeHintKey) ?? 0;
  Future<void> setScheduledSwipeHintShown(int times) => _prefs.setInt(_scheduledSwipeHintKey, times);
  Future<void> setHorseSort(String value) => _prefs.setString(_horseSortKey, value);

  String? get helpJson => _prefs.getString(_helpKey);
  Future<void> setHelpJson(String value) => _prefs.setString(_helpKey, value);

  bool get locationAsked => _prefs.getBool(_locationAskedKey) ?? false;
  Future<void> setLocationAsked() => _prefs.setBool(_locationAskedKey, true);

  bool get cameraIntroShown => _prefs.getBool(_cameraIntroKey) ?? false;
  Future<void> setCameraIntroShown() => _prefs.setBool(_cameraIntroKey, true);

  int get cameraRecordTipShown => _prefs.getInt(_cameraRecordTipKey) ?? 0;
  bool get cameraRecordTipDue => cameraRecordTipShown < cameraRecordTipTimes;
  Future<void> setCameraRecordTipShown(int times) => _prefs.setInt(_cameraRecordTipKey, times);
  // «Entendido»: no vuelve a salir.
  Future<void> dismissCameraRecordTip() => setCameraRecordTipShown(cameraRecordTipTimes);

  String? get bigVideoUpload => _prefs.getString(_bigVideoUploadKey);
  Future<void> setBigVideoUpload(String value) => _prefs.setString(_bigVideoUploadKey, value);

  String? chronoDraftJson(String? idUser) => _prefs.getString(_chronoDraftKeyOf(idUser));
  Future<void> setChronoDraftJson(String? idUser, String? value) =>
      value == null ? _prefs.remove(_chronoDraftKeyOf(idUser)) : _prefs.setString(_chronoDraftKeyOf(idUser), value);

  String? liveJson(String idUser) => _prefs.getString('${_liveKey}_$idUser');
  Future<void> setLiveJson(String idUser, String? value) =>
      value == null ? _prefs.remove('${_liveKey}_$idUser') : _prefs.setString('${_liveKey}_$idUser', value);

  List<String> get accountsToWipe => _prefs.getStringList(_accountsToWipeKey) ?? const [];
  Future<void> setAccountsToWipe(List<String> value) =>
      value.isEmpty ? _prefs.remove(_accountsToWipeKey) : _prefs.setStringList(_accountsToWipeKey, value);

  String? get chronometerJson => _prefs.getString(_chronometerKey);
  DateTime? get chronometerUpdatedAt => DateTime.tryParse(_prefs.getString(_chronometerUpdatedAtKey) ?? '');
  bool get chronometerPending => _prefs.getBool(_chronometerPendingKey) ?? false;
  String? get chronometerOwner => _prefs.getString(_chronometerOwnerKey);

  // Se escribe todo junto: los valores, su hora, si falta subirlos y de quién son. Sin hora ni dueño, se borran.
  Future<void> saveChronometer({
    required String json,
    required DateTime? updatedAt,
    required bool pending,
    required String? owner,
  }) async {
    await _prefs.setString(_chronometerKey, json);
    updatedAt == null
        ? await _prefs.remove(_chronometerUpdatedAtKey)
        : await _prefs.setString(_chronometerUpdatedAtKey, updatedAt.toUtc().toIso8601String());
    await _prefs.setBool(_chronometerPendingKey, pending);
    owner == null ? await _prefs.remove(_chronometerOwnerKey) : await _prefs.setString(_chronometerOwnerKey, owner);
  }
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

// La apariencia (Más, como eAuction, decisión 23): Sistema por defecto; se aplica al instante y se guarda en el teléfono.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => switch (ref.watch(preferencesProvider).themeMode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Future<void> select(ThemeMode mode) async {
    state = mode;
    await ref.read(preferencesProvider).setThemeMode(mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

/// Los videos de más de 25 MB sin Wi-Fi (doc 01, 9-Dic): «Preguntar» de entrada, como eAuction.
enum BigVideoUpload { ask, always, wifiOnly }

class BigVideoUploadController extends Notifier<BigVideoUpload> {
  @override
  BigVideoUpload build() {
    final saved = ref.watch(preferencesProvider).bigVideoUpload;
    return BigVideoUpload.values.firstWhere((value) => value.name == saved, orElse: () => BigVideoUpload.ask);
  }

  Future<void> select(BigVideoUpload value) async {
    state = value;
    await ref.read(preferencesProvider).setBigVideoUpload(value.name);
  }
}

final bigVideoUploadProvider = NotifierProvider<BigVideoUploadController, BigVideoUpload>(BigVideoUploadController.new);
