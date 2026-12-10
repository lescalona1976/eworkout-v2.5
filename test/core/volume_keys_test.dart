import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volume_keys/volume_keys.dart';

// El plugin propio de los botones de volumen, copiado de eAuction 2.0 con su prueba (fase 3, 10-Dic; allá: 13-Nov, doc 01,
// cronómetro, punto 13). Con `test` y no `testWidgets`:
// con Flutter 3.47.9, cancelar la suscripción a un StreamController dentro de `testWidgets` deja la prueba colgada al
// cerrar (visto el 13-Nov, también sin el plugin).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Android: teclas de volumen por HardwareKeyboard', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('cada pulsación llega una vez y se da por atendida', () async {
      final presses = <VolumeKey>[];
      final subscription = VolumeKeys.presses().listen(presses.add);

      // Atendida: el sistema no cambia el volumen.
      expect(await simulateKeyDownEvent(LogicalKeyboardKey.audioVolumeUp, platform: 'android'), isTrue);
      // Mantener el botón no repite el lapso.
      expect(await simulateKeyRepeatEvent(LogicalKeyboardKey.audioVolumeUp, platform: 'android'), isTrue);
      expect(await simulateKeyUpEvent(LogicalKeyboardKey.audioVolumeUp, platform: 'android'), isTrue);
      expect(await simulateKeyDownEvent(LogicalKeyboardKey.audioVolumeDown, platform: 'android'), isTrue);
      expect(await simulateKeyUpEvent(LogicalKeyboardKey.audioVolumeDown, platform: 'android'), isTrue);
      await Future<void>.delayed(Duration.zero);

      expect(presses, [VolumeKey.up, VolumeKey.down]);
      await subscription.cancel();
    });

    test('otras teclas no se tocan', () async {
      final presses = <VolumeKey>[];
      final subscription = VolumeKeys.presses().listen(presses.add);

      expect(await simulateKeyDownEvent(LogicalKeyboardKey.keyA, platform: 'android'), isFalse);
      await simulateKeyUpEvent(LogicalKeyboardKey.keyA, platform: 'android');
      await Future<void>.delayed(Duration.zero);

      expect(presses, isEmpty);
      await subscription.cancel();
    });

    test('sin escuchar, el volumen vuelve a ser del sistema', () async {
      final subscription = VolumeKeys.presses().listen((_) {});
      await subscription.cancel();

      expect(await simulateKeyDownEvent(LogicalKeyboardKey.audioVolumeUp, platform: 'android'), isFalse);
      await simulateKeyUpEvent(LogicalKeyboardKey.audioVolumeUp, platform: 'android');
    });
  });

  group('iOS: el canal del plugin nativo', () {
    const channel = MethodChannel('volume_keys/events');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      calls.clear();
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
    });
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('escuchar abre el canal, traduce los eventos y cancelar lo cierra', () async {
      final presses = <VolumeKey>[];
      final subscription = VolumeKeys.presses().listen(presses.add);
      await Future<void>.delayed(Duration.zero);
      expect(calls, ['listen']);

      for (final event in ['up', 'down']) {
        await messenger.handlePlatformMessage(
          'volume_keys/events',
          const StandardMethodCodec().encodeSuccessEnvelope(event),
          (_) {},
        );
      }
      expect(presses, [VolumeKey.up, VolumeKey.down]);

      await subscription.cancel();
      expect(calls, ['listen', 'cancel']);
    });
  });
}
