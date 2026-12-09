import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

// El micrófono detrás de una interfaz, como eAuction 2.0 (`voice_recorder.dart`): las pruebas no tienen micrófono.
abstract interface class VoiceRecorder {
  // Pide el permiso del micrófono si hace falta. Falso si no lo hay (negado antes o ahora).
  Future<bool> hasPermission();

  Future<void> start(String path);

  // Termina y deja el archivo. Devuelve su ruta, o null si no se grabó nada.
  Future<String?> stop();

  // Termina y borra lo grabado.
  Future<void> cancel();

  // El nivel de la voz, de 0 a 1, varias veces por segundo.
  Stream<double> levels();

  // Avisa cuando el sistema pausa la grabación por su cuenta: una llamada, otra app que toma el audio.
  Stream<void> interruptions();

  Future<void> dispose();
}

// Con `record`, el paquete de la 2.3.1 (`cmp_audiorecorder.dart`): m4a con AAC, que el API acepta (`audio/mp4`) y que las dos
// plataformas graban igual. La 2.3.1 grababa con la configuración por defecto; para la voz basta mono a 64 kbps (eAuction):
// pesa poco y sube rápido con poca señal en la pista.
class RecordVoiceRecorder implements VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<void> start(String path) => _recorder.start(
    const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000, sampleRate: 44100, numChannels: 1),
    path: path,
  );

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  Future<void> cancel() => _recorder.cancel();

  // `current` llega en dBFS, de -160 (silencio) a 0. La voz cae entre -50 y -5: ese tramo se lleva a 0..1.
  @override
  Stream<double> levels() => _recorder
      .onAmplitudeChanged(const Duration(milliseconds: 120))
      .map((amplitude) => ((amplitude.current + 50) / 45).clamp(0.0, 1.0));

  @override
  Stream<void> interruptions() => _recorder.onStateChanged().where((state) => state == RecordState.pause);

  @override
  Future<void> dispose() => _recorder.dispose();
}

// Suelta el micrófono sin lanzar: si la grabadora ya falló (por ejemplo, sin su parte nativa), soltarla también falla, y ese
// segundo error no le dice nada al usuario.
Future<void> releaseRecorder(VoiceRecorder recorder) async {
  try {
    await recorder.dispose();
  } catch (error) {
    debugPrint('releaseRecorder => $error');
  }
}

// Una grabadora nueva por grabación: `record` la libera al terminar.
final voiceRecorderProvider = Provider<VoiceRecorder Function()>((ref) => RecordVoiceRecorder.new);
