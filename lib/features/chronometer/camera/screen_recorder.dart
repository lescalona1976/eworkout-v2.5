import 'dart:io';

import 'package:ed_screen_recorder/ed_screen_recorder.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Grabar la pantalla del cronómetro (fase 5; maqueta 2, cuadro 5): la cámara con lo de encima, como la 2.3.1, con la pieza
// de eAuction 2.0. Detrás de una interfaz, porque las pruebas no graban. Usa la copia corregida de `ed_screen_recorder`
// (`packages/`): en iOS responde cuando la grabación de verdad empezó y cuando el archivo ya está cerrado, así que aquí no hay
// esperas fijas como en la 2.3.1 (2, 3 y 8 segundos). Igual se revisa que el archivo exista y tenga algo.

/// Por qué no se grabó.
enum ScreenRecordProblem {
  /// El usuario no aceptó el aviso del sistema para grabar la pantalla.
  declined,

  /// Otra falla: no está disponible, otra app graba o el video no se pudo cerrar.
  failed,
}

class ScreenRecordException implements Exception {
  const ScreenRecordException(this.problem, [this.message]);

  final ScreenRecordProblem problem;
  final String? message;

  @override
  String toString() => 'ScreenRecordException($problem, $message)';
}

abstract interface class ScreenRecorder {
  /// Empieza a grabar en `folder/name.mp4`, del tamaño dado en píxeles. Lanza [ScreenRecordException].
  Future<void> start({
    required String folder,
    required String name,
    required bool audio,
    required int width,
    required int height,
  });

  /// Detiene y devuelve la ruta del video, ya cerrado. Lanza [ScreenRecordException].
  Future<String> stop();
}

class PluginScreenRecorder implements ScreenRecorder {
  final _plugin = EdScreenRecorder();

  // Calidad del video: 4 Mbps, unos 30 MB por minuto. La 2.3.1 grababa a 3 Mbps en el tamaño lógico de la pantalla.
  static const _bitrate = 4000000;

  @override
  Future<void> start({
    required String folder,
    required String name,
    required bool audio,
    required int width,
    required int height,
  }) async {
    final Map<String, dynamic> response;
    try {
      response = await _plugin.startRecordScreen(
        fileName: name,
        dirPathToSave: folder,
        addTimeCode: false,
        videoBitrate: _bitrate,
        width: width,
        height: height,
        audioEnable: audio,
      );
    } catch (error) {
      debugPrint('PluginScreenRecorder.start => $error');
      throw ScreenRecordException(ScreenRecordProblem.failed, '$error');
    }
    if (response['success'] != true) {
      final message = '${response['message'] ?? ''}';
      debugPrint('PluginScreenRecorder.start => $message');
      // ReplayKit: el usuario rechazó el aviso (-5801, «declined»).
      final declined = message.toLowerCase().contains('declined') || message.contains('5801');
      throw ScreenRecordException(declined ? ScreenRecordProblem.declined : ScreenRecordProblem.failed, message);
    }
  }

  @override
  Future<String> stop() async {
    final Map<String, dynamic> response;
    try {
      response = await _plugin.stopRecord();
    } catch (error) {
      debugPrint('PluginScreenRecorder.stop => $error');
      throw ScreenRecordException(ScreenRecordProblem.failed, '$error');
    }
    final file = response['file'];
    final path = file is File ? file.path : '$file';
    if (response['success'] != true || path.isEmpty) {
      throw ScreenRecordException(ScreenRecordProblem.failed, '${response['message'] ?? ''}');
    }
    final saved = File(path);
    if (!await saved.exists() || await saved.length() == 0) {
      throw const ScreenRecordException(ScreenRecordProblem.failed, 'Empty video');
    }
    return path;
  }
}

final screenRecorderProvider = Provider<ScreenRecorder>((ref) => PluginScreenRecorder());
