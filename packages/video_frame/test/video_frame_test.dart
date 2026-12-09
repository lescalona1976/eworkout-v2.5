import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_frame/video_frame.dart';

// El lado Dart del plugin: lo que manda al teléfono y que nunca lanza (16-Nov-2026).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(VideoFrame.channel, null));

  test('pide el cuadro del segundo 3, de 720 de ancho, y devuelve sus bytes', () async {
    MethodCall? sent;
    messenger.setMockMethodCallHandler(VideoFrame.channel, (call) async {
      sent = call;
      return Uint8List.fromList([0xFF, 0xD8, 0xFF]);
    });
    final bytes = await VideoFrame.at('https://s3.example/hip-1.mp4');
    expect(sent?.method, 'frameAt');
    expect(sent?.arguments, {'source': 'https://s3.example/hip-1.mp4', 'isFile': false, 'atMs': 3000, 'maxWidth': 720});
    expect(bytes, [0xFF, 0xD8, 0xFF]);
  });

  test('si el teléfono falla o no tiene el plugin, null: quien llama deja su ícono', () async {
    messenger.setMockMethodCallHandler(VideoFrame.channel, (call) async => throw PlatformException(code: 'x'));
    expect(await VideoFrame.at('https://s3.example/roto.mp4'), isNull);
    messenger.setMockMethodCallHandler(VideoFrame.channel, null);
    expect(await VideoFrame.at('https://s3.example/hip-1.mp4'), isNull);
  });
}
