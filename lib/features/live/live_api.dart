import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/profile_photo.dart';
import '../horses/horse_models.dart';
import '../more/chronometer_preferences.dart';
import '../workouts/workout_models.dart';

// El en vivo del API 2.0 (fase 7; `docs/api_v2/09-EN_VIVO.md`). Quien transmite manda siempre la foto completa del cronómetro; quien
// mira la pide cada 2 segundos. La transmisión nunca crea ni cambia un trabajo.

enum LivePhase {
  ready,
  running,
  stopped;

  static LivePhase parse(Object? value) => values.firstWhere((phase) => phase.name == value, orElse: () => ready);
}

/// Cómo terminó. `timeout`: 10 minutos sin señal; si el teléfono vuelve, la transmisión sigue.
enum LiveEnd {
  saved,
  stopped,
  discarded,
  timeout;

  static LiveEnd? parse(Object? value) => values.where((reason) => reason.name == value).firstOrNull;
}

/// La foto del cronómetro que se manda (`PUT /live/:id`).
@immutable
class LiveFrame {
  const LiveFrame({
    required this.phase,
    required this.distance,
    required this.surface,
    required this.customColor,
    required this.elapsedMs,
    required this.lapsMs,
    required this.horses,
    this.weather,
    this.comment = '',
    this.commentVisible = false,
    this.files = const [],
  });

  final LivePhase phase;
  // La salida, con el valor del trabajo: «05 Furlongs».
  final String distance;
  final String surface;
  final String customColor;
  final int elapsedMs;
  final List<int> lapsMs;
  // En el orden del cronómetro, con el agendado que se ejecuta, si lo hay.
  final List<({String idHorse, String? idScheduled})> horses;
  final Map<String, Object?>? weather;
  final String comment;
  final bool commentVisible;
  // Las fotos y las notas de voz tomadas hasta ahora (rutas relativas en la espera del cronómetro). No van en la foto: suben aparte.
  final List<({String path, String contentType})> files;

  // El tope del API para el comentario.
  static const commentMax = 999;

  Map<String, Object?> toJson(int seq) => {
    'seq': seq,
    'phase': phase.name,
    'distance': distance,
    'surface': surface,
    'customColor': customColor,
    'elapsedMs': elapsedMs,
    // Acumulados en segundos con centésimas, como en `PUT /workouts/:id`.
    'laps': [for (final total in lapsMs) (total / 10).round() / 100],
    'horses': [
      for (final horse in horses) {'idHorse': horse.idHorse, 'idScheduled': horse.idScheduled},
    ],
    'weatherData': weather,
    'comments': comment.length > commentMax ? comment.substring(0, commentMax) : comment,
    'isVisibleComments': commentVisible ? 1 : 0,
  };
}

/// Lo que contesta cada envío.
typedef LiveSent = ({int notified, int audience, int viewers});

/// Un caballo de la transmisión: solo los que la persona puede ver.
@immutable
class LiveHorse {
  const LiveHorse({
    required this.idHorse,
    required this.name,
    this.sire = '',
    this.dame = '',
    this.coat = UnassignedCoat.unassigned,
    this.photoUrl = '',
    this.idScheduled,
    this.idWorkout,
    this.saved = false,
  });

  factory LiveHorse.fromJson(Map<String, dynamic> json) => LiveHorse(
    idHorse: '${json['idHorse']}',
    name: '${json['name'] ?? ''}',
    sire: '${json['sire'] ?? ''}',
    dame: '${json['dame'] ?? ''}',
    coat: coatOf(json['color'] as String?),
    photoUrl: profilePhotoUrl(json['media']),
    idScheduled: json['idScheduled'] as String?,
    idWorkout: json['idWorkout'] as String?,
    saved: json['saved'] == true,
  );

  final String idHorse;
  final String name;
  final String sire;
  final String dame;
  final UnassignedCoat coat;
  final String photoUrl;
  final String? idScheduled;
  final String? idWorkout;
  // Su trabajo ya está en la nube: se puede abrir.
  final bool saved;
}

/// Una transmisión, como la ve la persona de la sesión.
@immutable
class LiveView {
  const LiveView({
    required this.id,
    required this.mine,
    required this.createdByName,
    required this.ended,
    required this.endReason,
    required this.phase,
    required this.distance,
    required this.surface,
    required this.customColor,
    required this.elapsedMs,
    required this.signalAgeMs,
    required this.lapsMs,
    required this.weather,
    required this.comment,
    required this.horses,
  });

  factory LiveView.fromJson(Map<String, dynamic> json) {
    int number(Object? value) => value is num ? value.toInt() : 0;
    return LiveView(
      id: '${json['id']}',
      mine: json['mine'] == true,
      createdByName: '${json['createdByName'] ?? ''}'.trim(),
      ended: json['status'] == 'ended',
      endReason: LiveEnd.parse(json['endReason']),
      phase: LivePhase.parse(json['phase']),
      distance: '${json['distance'] ?? ''}',
      surface: '${json['surface'] ?? ''}',
      customColor: '${json['customColor'] ?? ''}',
      elapsedMs: number(json['elapsedMs']),
      signalAgeMs: number(json['signalAgeMs']),
      lapsMs: [
        for (final lap in json['laps'] as List? ?? const [])
          if (lap is Map) number(lap['totalMs']),
      ],
      weather: (json['weatherData'] as Map?)?.cast<String, Object?>(),
      comment: '${json['comments'] ?? ''}'.trim(),
      horses: [
        for (final horse in json['horses'] as List? ?? const [])
          if (horse is Map) LiveHorse.fromJson(Map<String, dynamic>.from(horse)),
      ],
    );
  }

  final String id;
  final bool mine;
  final String createdByName;
  final bool ended;
  final LiveEnd? endReason;
  final LivePhase phase;
  final String distance;
  final String surface;
  final String customColor;
  // El reloj de quien cronometra, ya adelantado a esta respuesta.
  final int elapsedMs;
  // Lo que pasó desde la última foto que llegó.
  final int signalAgeMs;
  final List<int> lapsMs;
  final Map<String, Object?>? weather;
  final String comment;
  final List<LiveHorse> horses;
}

/// Lo que pide el visor: la transmisión y sus archivos, en el orden en que llegaron.
typedef LiveWatch = ({LiveView live, List<WorkoutMedia> files});

class LiveApi {
  LiveApi(this._api);

  final ApiClient _api;

  Future<LiveSent> put(String id, Map<String, Object?> body) async {
    final json = await _api.put('/live/$id', body: body);
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    return (notified: number('notified'), audience: number('audience'), viewers: number('viewers'));
  }

  Future<void> end(String id, Map<String, Object?> body) => _api.post('/live/$id/end', body: body);

  Future<List<LiveView>> list() async {
    final json = await _api.get('/live');
    return [
      for (final live in json['data'] as List? ?? const [])
        if (live is Map) LiveView.fromJson(Map<String, dynamic>.from(live)),
    ];
  }

  Future<LiveWatch> watch(String id) async {
    final json = await _api.get('/live/$id');
    return (
      live: LiveView.fromJson(Map<String, dynamic>.from(json['live'] as Map)),
      files: [
        for (final file in json['files'] as List? ?? const [])
          if (file is Map) WorkoutMedia.fromJson(Map<String, dynamic>.from(file)),
      ],
    );
  }
}

final liveApiProvider = Provider<LiveApi>((ref) => LiveApi(ref.watch(apiClientProvider)));
