import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/network/connectivity_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Sin reintentos automáticos de Riverpod 3, como en eAuction: lo que falla por red se recarga al volver la conexión.
  runApp(const ProviderScope(retry: noAutomaticRetry, child: EworkoutApp()));
}
