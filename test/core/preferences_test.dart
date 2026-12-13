import 'dart:ui';

import 'package:eworkout/core/storage/legacy_v231.dart';
import 'package:eworkout/core/storage/preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

// El idioma y la bienvenida (eAuction y maqueta 5): lo elegido manda; lo de la 2.3.1 se toma una vez; si no, el teléfono.
void main() {
  Future<AppPreferences> prefs([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return AppPreferences(await SharedPreferences.getInstance());
  }

  group('lo que dejó la 2.3.1', () {
    test('toma su idioma y su introducción apagada, una sola vez', () async {
      final preferences = await prefs();
      await LegacyV231.importOnce(preferences, FakeLegacyReader({'wa_language': 'es', 'wa_isonboarding': 'false'}));
      expect(preferences.languageCode, 'es');
      expect(preferences.onboardingEnabled, isFalse);
      expect(preferences.legacyImported, isTrue);

      // Después, lo que el usuario cambie en la 2.5 manda: la 2.3.1 no se vuelve a leer.
      await preferences.setLanguageCode('en');
      await preferences.setOnboardingEnabled(true);
      await LegacyV231.importOnce(preferences, FakeLegacyReader({'wa_language': 'es', 'wa_isonboarding': 'false'}));
      expect(preferences.languageCode, 'en');
      expect(preferences.onboardingEnabled, isTrue);
    });

    test('sin valor o con «true», la bienvenida sigue encendida; un idioma raro no se toma', () async {
      final preferences = await prefs();
      await LegacyV231.importOnce(preferences, FakeLegacyReader({'wa_language': 'fr', 'wa_isonboarding': 'true'}));
      expect(preferences.languageCode, isNull);
      expect(preferences.onboardingEnabled, isTrue);
    });

    test(
      'borra su contraseña guardada, una sola vez; si el teléfono no deja, se intenta en el próximo arranque',
      () async {
        final preferences = await prefs();
        await LegacyV231.forgetPassword(preferences, FakeLegacyReader(const {}, true));
        expect(preferences.legacyPasswordForgotten, isFalse);
        final reader = FakeLegacyReader();
        await LegacyV231.forgetPassword(preferences, reader);
        await LegacyV231.forgetPassword(preferences, reader);
        expect(reader.deleted, ['wa_biometric_password']);
        expect(preferences.legacyPasswordForgotten, isTrue);
      },
    );

    test('no pisa lo que ya se eligió en la 2.5', () async {
      final preferences = await prefs({'ew2_language': 'en', 'ew2_onboarding': true});
      await LegacyV231.importOnce(preferences, FakeLegacyReader({'wa_language': 'es', 'wa_isonboarding': 'false'}));
      expect(preferences.languageCode, 'en');
      expect(preferences.onboardingEnabled, isTrue);
    });
  });

  group('el idioma de la app', () {
    test('el del teléfono: español si está en español, inglés en cualquier otro caso', () {
      expect(LocaleController.deviceLanguage(const Locale('es', 'CR')), 'es');
      expect(LocaleController.deviceLanguage(const Locale('en', 'US')), 'en');
      expect(LocaleController.deviceLanguage(const Locale('pt', 'BR')), 'en');
    });

    test('el elegido manda y se guarda', () async {
      final preferences = await prefs({'ew2_language': 'es'});
      final container = ProviderContainer(overrides: [preferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);
      expect(container.read(localeProvider), const Locale('es'));
      await container.read(localeProvider.notifier).select('en');
      expect(container.read(localeProvider), const Locale('en'));
      expect(preferences.languageCode, 'en');
    });
  });
}
