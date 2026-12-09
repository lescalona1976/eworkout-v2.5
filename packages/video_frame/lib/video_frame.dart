import 'package:flutter/services.dart';

// Un cuadro de un video como imagen JPEG (el PDF del dossier de eAuction 2.0, 16-Nov-2026). El teléfono lo saca sin reproducir
// el video: iOS con AVAssetImageGenerator y Android con MediaMetadataRetriever, fuera del hilo principal. Si el video dura
// menos que [at], toma la mitad. Si no se puede (sin red, un formato raro, un sistema sin el plugin), devuelve null y quien
// llama deja su ícono: nunca lanza.
abstract final class VideoFrame {
  static const channel = MethodChannel('eauction/video_frame');

  // El segundo 3: ya pasó el cuadro negro del principio (Luis, 16-Nov).
  static const defaultAt = Duration(seconds: 3);
  // El ancho máximo del cuadro: basta para una celda del PDF y pesa poco.
  static const defaultMaxWidth = 720;

  /// El cuadro de [source] (una URL, o la ruta de un archivo del teléfono si [isFile]) en [at], en JPEG.
  static Future<Uint8List?> at(
    String source, {
    bool isFile = false,
    Duration at = defaultAt,
    int maxWidth = defaultMaxWidth,
  }) async {
    try {
      return await channel.invokeMethod<Uint8List>('frameAt', {
        'source': source,
        'isFile': isFile,
        'atMs': at.inMilliseconds,
        'maxWidth': maxWidth,
      });
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
