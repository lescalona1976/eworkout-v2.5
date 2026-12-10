import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/network/connectivity_controller.dart';
import 'core/storage/legacy_v231.dart';
import 'core/storage/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Diagnóstico temporal de la fase 3 (Luis, 10-Dic: en Android los botones de volumen no llegan al cronómetro): toda tecla que
  // llega a Flutter, solo en depuración. No la atiende.
  if (kDebugMode) {
    HardwareKeyboard.instance.addHandler((event) {
      debugPrint('Teclas => ${event.runtimeType} ${event.logicalKey.debugName} (${event.physicalKey.debugName})');
      return false;
    });
  }
  // Las preferencias se leen antes del primer cuadro: la bienvenida y el idioma dependen de ellas (eAuction). En el primer arranque
  // de la 2.5 se trae, una sola vez, lo que dejó la 2.3.1 en el teléfono: el idioma y si la introducción estaba apagada.
  final preferences = AppPreferences(await SharedPreferences.getInstance());
  await LegacyV231.importOnce(preferences, const SecureLegacyReader());
  // Sin reintentos automáticos de Riverpod 3, como en eAuction: lo que falla por red se recarga al volver la conexión.
  runApp(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: [preferencesProvider.overrideWithValue(preferences)],
      child: const EworkoutApp(),
    ),
  );
}
