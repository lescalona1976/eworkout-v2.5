import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volume_keys/volume_keys.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../more/chronometer_preferences.dart';
import 'chronometer_controller.dart';

// Lo que el cronómetro usa del teléfono (paso 4), como eAuction 2.0 (`chrono_services.dart`): los sonidos y la pantalla
// encendida. Cada uno va detrás de un provider: las pruebas los cambian por uno falso.

/// Los sonidos de la 2.3.1 (inventario 02_cronometro): la campana del paddock al arrancar (`isPaddock`), el pitido en cada
/// lapso (siempre) y el galope (`isHorseRunning`) 2 s después de arrancar y 1 s después de cada lapso, mientras quepan más.
abstract class ChronoSounds {
  void started(ChronometerPreferences prefs);

  /// Un lapso nuevo. [more]: si caben más lapsos y el caballo sigue corriendo; si no, no hay galope.
  void lap(ChronometerPreferences prefs, {required bool more});

  /// Se entra a ver una transmisión en vivo: la primera llamada (`isFirstCall`; la 2.3.1, `chronometer_stream_provider.dart:188`).
  void firstCall(ChronometerPreferences prefs);

  /// El trabajo se detuvo, terminó o se sale: se calla el galope.
  void silence();
  Future<void> dispose();
}

class AudioChronoSounds implements ChronoSounds {
  AudioChronoSounds() {
    // Diagnóstico de los sonidos con la cámara grabando en el iPhone (prueba de Luis, 9-Dic): en modo depuración, la consola
    // muestra cada sonido y lo que diga el reproductor (también sus errores al encender la sesión de audio).
    if (kDebugMode) AudioLogger.logLevel = AudioLogLevel.info;
    // Los sonidos se mezclan con lo que suene (música, una grabación): no le quitan el audio a nadie (eAuction).
    unawaited(
      AudioPlayer.global.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build()),
    );
    // El pitido, precargado: tiene que sonar en el instante del toque.
    _beep = AudioPool.createFromAsset(path: 'chronometer/lap_beep.wav', maxPlayers: 3);
  }

  late final Future<AudioPool> _beep;
  final _paddock = AudioPlayer();
  final _gallop = AudioPlayer();
  final _firstCall = AudioPlayer();
  Timer? _gallopTimer;

  // Cada sonido, con su error si no suena: antes se perdía en silencio.
  void _play(String what, Future<void> Function() play) {
    debugPrint('ChronoSounds => $what');
    unawaited(play().catchError((Object error) => debugPrint('ChronoSounds.$what => $error')));
  }

  @override
  void started(ChronometerPreferences prefs) {
    debugPrint('ChronoSounds => arranque (paddock ${prefs.isPaddock}, galope ${prefs.isHorseRunning})');
    if (prefs.isPaddock) _play('paddock', () => _paddock.play(AssetSource('chronometer/paddock.wav')));
    _scheduleGallop(prefs, const Duration(seconds: 2));
  }

  @override
  void firstCall(ChronometerPreferences prefs) {
    if (prefs.isFirstCall) _play('primera llamada', () => _firstCall.play(AssetSource('chronometer/first_call.mp3')));
  }

  @override
  void lap(ChronometerPreferences prefs, {required bool more}) {
    _play('pitido', () => _beep.then((pool) => pool.start()));
    if (more) {
      _scheduleGallop(prefs, const Duration(seconds: 1));
    } else {
      silence();
    }
  }

  void _scheduleGallop(ChronometerPreferences prefs, Duration delay) {
    _gallopTimer?.cancel();
    if (!prefs.isHorseRunning) return;
    _gallopTimer = Timer(
      delay,
      () => _play('galope', () => _gallop.play(AssetSource('chronometer/horse_running.m4a'))),
    );
  }

  @override
  void silence() {
    _gallopTimer?.cancel();
    unawaited(_gallop.stop());
    unawaited(_firstCall.stop());
  }

  @override
  Future<void> dispose() async {
    silence();
    await _paddock.dispose();
    await _gallop.dispose();
    await _firstCall.dispose();
    await (await _beep).dispose();
  }
}

/// La pantalla encendida con el cronómetro a la vista o corriendo (la 2.3.1 la tenía encendida con la página abierta).
abstract class ScreenAwake {
  Future<void> enable();
  Future<void> disable();
}

/// Cuenta quién la pide: el visor en vivo se abre encima del cronómetro, que al taparse suelta la suya sin apagar la del visor.
/// Cada quien llama una vez a cada uno.
class WakelockScreenAwake implements ScreenAwake {
  int _holders = 0;

  @override
  Future<void> enable() async {
    if (++_holders == 1) await WakelockPlus.enable();
  }

  @override
  Future<void> disable() async {
    if (_holders > 0 && --_holders == 0) await WakelockPlus.disable();
  }
}

final chronoSoundsProvider = Provider.autoDispose<ChronoSounds>((ref) {
  final sounds = AudioChronoSounds();
  ref.onDispose(sounds.dispose);
  return sounds;
});

final screenAwakeProvider = Provider<ScreenAwake>((ref) => WakelockScreenAwake());

/// Las pulsaciones de los botones de volumen (fase 3; el plugin propio de eAuction 2.0, `packages/volume_keys`). Cada llamada da
/// un flujo nuevo; mientras se escucha, los botones no cambian el volumen del teléfono.
final volumePressesProvider = Provider<Stream<VolumeKey> Function()>((ref) => VolumeKeys.presses);

/// El trabajo a medias, guardado en el teléfono para retomarlo si el sistema cerró la app (maqueta del cronómetro, cuadro 8;
/// doc 01, 9-Dic, punto 5): la foto del reloj y lo elegido para el trabajo. Hay uno por cuenta (Luis, 9-Dic): otra cuenta en el
/// teléfono no lo ve ni lo reemplaza. [owner] repite la cuenta como resguardo.
class ChronoDraft {
  const ChronoDraft({
    this.snapshot,
    required this.horses,
    required this.surface,
    required this.raceColor,
    required this.owner,
    this.weather,
    this.notes = const [],
    this.comment,
    this.media = const [],
    this.scheduled = const {},
    this.scheduledAt,
  });

  /// Lee el borrador guardado; si está dañado, null (no se ofrece algo que no se puede retomar).
  static ChronoDraft? tryParse(String? text) {
    if (text == null || text.isEmpty) return null;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return ChronoDraft(
        snapshot: switch (json['snapshot']) {
          final Map<String, dynamic> snapshot => ChronoSnapshot.fromJson(snapshot),
          _ => null,
        },
        horses: [for (final id in json['horses'] as List? ?? const []) '$id'],
        surface: WorkoutSurface.parse(json['surface']),
        raceColor: (json['raceColor'] as num?)?.toInt() ?? ChronometerPreferences.defaultInk,
        owner: json['owner'] as String?,
        weather: (json['weather'] as Map?)?.cast<String, Object?>(),
        notes: [for (final note in json['notes'] as List? ?? const []) '$note'],
        comment: ChronoComment.tryParse(json['comment']),
        media: [
          for (final item in json['media'] as List? ?? const [])
            if (item is Map)
              (path: '${item['path']}', contentType: '${item['contentType']}', cellular: item['cellular'] == true),
        ],
        scheduled: {
          for (final MapEntry(:key, :value) in (json['scheduled'] as Map? ?? const {}).entries) '$key': '$value',
        },
        scheduledAt: json['scheduledAt'] as String?,
      );
    } on Object {
      return null;
    }
  }

  /// Null si el reloj no ha arrancado: el borrador guarda solo las notas y el comentario.
  final ChronoSnapshot? snapshot;
  final List<String> horses;
  final WorkoutSurface surface;
  final int raceColor;
  final String? owner;

  /// El clima del trabajo (fase 2): el del arranque, o el primero que llegó después.
  final Map<String, Object?>? weather;

  /// Las notas de voz grabadas (fase 4), con su ruta relativa en la espera del cronómetro.
  final List<String> notes;
  final ChronoComment? comment;

  /// Las fotos y los videos de la cámara (fase 5), con su ruta relativa en la espera del cronómetro. `cellular`: el video
  /// grande que se aprobó subir con datos móviles.
  final List<({String path, String contentType, bool cellular})> media;

  /// El agendado que se cronometra (fase 6): caballo → id del agendado ('' sin caballo), y su fecha local
  /// («YYYY-MM-DDTHH:mm:ss») para la franja. Vacío con un trabajo normal.
  final Map<String, String> scheduled;
  final String? scheduledAt;

  String encode() => jsonEncode({
    'snapshot': snapshot?.toJson(),
    'horses': horses,
    'surface': surface.code,
    'raceColor': raceColor,
    'owner': owner,
    'weather': ?weather,
    if (notes.isNotEmpty) 'notes': notes,
    'comment': ?comment?.toJson(),
    if (media.isNotEmpty)
      'media': [
        for (final item in media)
          {'path': item.path, 'contentType': item.contentType, if (item.cellular) 'cellular': true},
      ],
    if (scheduled.isNotEmpty) 'scheduled': scheduled,
    'scheduledAt': ?scheduledAt,
  });
}

/// El comentario del trabajo escrito en el cronómetro (fase 4; maqueta 2, cuadro 6): va a cada trabajo al guardar.
class ChronoComment {
  const ChronoComment({required this.text, required this.visible});

  static ChronoComment? tryParse(Object? json) {
    if (json is! Map) return null;
    final text = '${json['text'] ?? ''}';
    if (text.trim().isEmpty) return null;
    return ChronoComment(text: text, visible: json['visible'] == true);
  }

  final String text;
  final bool visible;

  Map<String, Object?> toJson() => {'text': text, 'visible': visible};
}
