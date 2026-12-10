import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Un botón de volumen del teléfono.
enum VolumeKey { up, down }

/// Los botones de volumen del teléfono, para el cronómetro.
///
/// Mientras haya una suscripción a [presses], los botones no cambian el volumen del teléfono: cada pulsación llega como
/// un [VolumeKey]. Al cancelar la suscripción, todo vuelve a la normalidad, y en iOS el volumen vuelve a donde estaba.
///
/// - **Android:** Flutter recibe las teclas de volumen. Un manejador de [HardwareKeyboard] las da por atendidas y el
///   sistema no cambia el volumen. No hace falta código nativo ni tocar `MainActivity`, que sigue siendo
///   `FlutterFragmentActivity` por la biometría.
/// - **iOS:** el sistema no las entrega como teclas. El plugin nativo observa el volumen, avisa del cambio y lo devuelve.
///   Lo deja lejos de los topes (1/16 a 15/16), porque en el máximo el botón de subir no produce cambio.
///
/// En iOS no se debe escuchar mientras ReplayKit graba la pantalla: devolver el volumen interrumpe la sesión de audio de
/// la grabación (eWorkout 2.2.6, 6-Feb-2026).
class VolumeKeys {
  VolumeKeys._();

  static const EventChannel _channel = EventChannel('volume_keys/events');

  /// Las pulsaciones de los botones de volumen. Cada llamada da un flujo nuevo; se escucha una sola a la vez.
  static Stream<VolumeKey> presses() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _channel.receiveBroadcastStream().map((event) => event == 'up' ? VolumeKey.up : VolumeKey.down);
    }
    return _keyboardPresses();
  }

  static Stream<VolumeKey> _keyboardPresses() {
    late final StreamController<VolumeKey> controller;

    bool handler(KeyEvent event) {
      final VolumeKey? key;
      if (event.logicalKey == LogicalKeyboardKey.audioVolumeUp) {
        key = VolumeKey.up;
      } else if (event.logicalKey == LogicalKeyboardKey.audioVolumeDown) {
        key = VolumeKey.down;
      } else {
        return false;
      }
      // Solo cuenta la pulsación; mantener el botón no repite. Se atiende también la repetición y la suelta, para que el
      // sistema no cambie el volumen con ninguna.
      if (event is KeyDownEvent) controller.add(key);
      return true;
    }

    controller = StreamController<VolumeKey>(
      onListen: () => HardwareKeyboard.instance.addHandler(handler),
      onCancel: () => HardwareKeyboard.instance.removeHandler(handler),
    );
    return controller.stream;
  }
}
