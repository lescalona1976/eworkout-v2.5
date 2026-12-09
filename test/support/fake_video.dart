import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

// El reproductor sin teléfono de eAuction: cada video «carga» con 45 segundos y 1920 × 1080, y anota lo que se le pide.
class FakeVideoPlatform extends VideoPlayerPlatform {
  final List<String> calls = [];
  final Map<int, StreamController<VideoEvent>> _events = {};
  final Map<int, Duration> _positions = {};
  int _next = 1;
  double speed = 1;
  double volume = 1;
  // Para probar la falla: estos videos no cargan.
  final Set<String> failing = {};
  // Qué reproductor tiene cada video, para terminarlo desde la prueba.
  final Map<String, int> _ids = {};

  @override
  Future<void> init() async {}

  @override
  Future<int?> create(DataSource dataSource) =>
      createWithOptions(VideoCreationOptions(dataSource: dataSource, viewType: VideoViewType.textureView));

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = _next++;
    final uri = options.dataSource.uri ?? '';
    calls.add('create $uri');
    _ids[uri] = id;
    final events = StreamController<VideoEvent>();
    _events[id] = events;
    _positions[id] = Duration.zero;
    scheduleMicrotask(() {
      if (failing.contains(uri)) {
        events.addError(PlatformException(code: 'VideoError', message: 'no se pudo'));
      } else {
        events.add(
          VideoEvent(
            eventType: VideoEventType.initialized,
            duration: const Duration(seconds: 45),
            size: const Size(1920, 1080),
          ),
        );
      }
    });
    return id;
  }

  // El video llega al final, como lo avisa el teléfono.
  void complete(String uri) {
    final id = _ids[uri]!;
    _positions[id] = const Duration(seconds: 45);
    _events[id]?.add(VideoEvent(eventType: VideoEventType.completed));
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async => _events.remove(playerId)?.close();

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> play(int playerId) async => calls.add('play $playerId');

  @override
  Future<void> pause(int playerId) async => calls.add('pause $playerId');

  @override
  Future<void> setVolume(int playerId, double volume) async => this.volume = volume;

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    calls.add('seek $playerId ${position.inMilliseconds}');
    _positions[playerId] = position;
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async => this.speed = speed;

  @override
  Future<Duration> getPosition(int playerId) async => _positions[playerId] ?? Duration.zero;

  @override
  Widget buildView(int playerId) => const ColoredBox(color: Color(0xFF000000));

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
}
