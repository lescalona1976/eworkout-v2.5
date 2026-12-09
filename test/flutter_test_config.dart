import 'dart:async';
import 'dart:io';

import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_network_image.dart';
import 'package:eworkout/design/widgets/video/app_video_thumb.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Lo que vale para todas las pruebas, como en eAuction: la fuente real de la app (Poppins) y no la de prueba, para que toda la
// suite mida los textos con su ancho y su alto de verdad, y un desborde en una caja angosta haga fallar la prueba que la pinta.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // El caché de imágenes del teléfono es nativo y en las pruebas no existe: las imágenes se piden directo (eAuction).
  AppNetworkImage.diskCache = false;
  // Sin reproductor nativo en las pruebas: la miniatura de video queda en su ícono (eAuction).
  AppVideoThumb.enabled = false;
  TestWidgetsFlutterBinding.ensureInitialized();
  final poppins = FontLoader(AppFonts.body);
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Poppins-$weight.ttf').readAsBytesSync();
    poppins.addFont(Future.value(ByteData.sublistView(Uint8List.fromList(bytes))));
  }
  await poppins.load();
  await testMain();
}
