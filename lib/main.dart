import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/network/connectivity_controller.dart';
import 'core/storage/legacy_v231.dart';
import 'core/storage/preferences.dart';
import 'features/notifications/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase, para el push (tramo 3b, como eAuction): lee google-services.json y GoogleService-Info.plist. No pide nada ni espera
  // el token (la 2.3.1 podía tardar hasta 40 s en abrir): sin Firebase la app sigue, solo sin avisos del servidor.
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(pushBackgroundHandler);
  } on Object catch (error) {
    debugPrint('Firebase.initializeApp => $error');
  }
  // Las preferencias se leen antes del primer cuadro: la bienvenida y el idioma dependen de ellas (eAuction). En el primer arranque
  // de la 2.5 se trae, una sola vez, lo que dejó la 2.3.1 en el teléfono: el idioma y si la introducción estaba apagada.
  final preferences = AppPreferences(await SharedPreferences.getInstance());
  await LegacyV231.importOnce(preferences, const SecureLegacyReader());
  await LegacyV231.forgetPassword(preferences, const SecureLegacyReader());
  // Sin reintentos automáticos de Riverpod 3, como en eAuction: lo que falla por red se recarga al volver la conexión.
  runApp(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: [preferencesProvider.overrideWithValue(preferences)],
      child: const EworkoutApp(),
    ),
  );
}
