import 'dart:convert';

import '../../core/db/app_database.dart';
import '../../core/session/profile_photo.dart';
import '../../core/sync/outbox.dart';
import '../horses/horse_models.dart';

// Los trabajos de la 2.5 (04-TRABAJOS; maqueta de Trabajos 2.1). Los valores son los de la base, en inglés; la app los traduce.

// Los valores que acepta el API (04-TRABAJOS, 4.2).
abstract final class WorkoutValues {
  static const surfaces = ['Dirt', 'Turf', 'Artificial'];
  // Los cuatro de la 2.3.1 (Luis, 8-Dic).
  static const types = ['Gallop', 'Handily', 'Breezing', 'Work'];
  static const trackConditions = ['fast', 'good', 'yielding', 'soft', 'heavy', 'frozen'];
  static const distances = [
    '01 Furlongs',
    '02 Furlongs',
    '03 Furlongs',
    '04 Furlongs',
    '05 Furlongs',
    '06 Furlongs',
    '07 Furlongs',
    '08 Furlongs',
    '09 Furlongs',
    '10 Furlongs',
    'Gate A',
    'Gate B',
    wireStart,
  ];
  // Salir en la raya (`TrackStart.wire`). El API 1 no la aceptaba: 29 trabajos de la 2.3.1 nunca subieron (360_DATOS_231).
  static const wireStart = '02 Furlongs Plus';
}

// La salida corta de la pantalla: «5F», «Gate A» y, desde la raya, «2F+», como en la hoja «Agendar».
String distanceShort(String distance) {
  if (distance == WorkoutValues.wireStart) return '2F+';
  final match = RegExp(r'^0?(\d+) Furlongs').firstMatch(distance);
  return match == null ? distance : '${match.group(1)}F';
}

// Los furlongs de la salida, para el filtro: null en las puertas y lo desconocido.
int? distanceFurlongs(String distance) =>
    int.tryParse(RegExp(r'^0?(\d+) Furlongs').firstMatch(distance)?.group(1) ?? '');

// Un lapso como lo manda el API: el número, el parcial, el acumulado y la velocidad (null bajo 5 s, que se muestra «—»).
class WorkoutLap {
  const WorkoutLap({required this.lap, required this.timeMs, required this.totalMs, required this.speedMph});

  factory WorkoutLap.fromJson(Map<String, dynamic> json) => WorkoutLap(
    lap: (json['lap'] as num?)?.toInt() ?? 0,
    timeMs: (json['timeMs'] as num?)?.toInt() ?? 0,
    totalMs: (json['totalMs'] as num?)?.toInt() ?? 0,
    speedMph: (json['speedMph'] as num?)?.toDouble(),
  );

  final int lap;
  final int timeMs;
  final int totalMs;
  final double? speedMph;

  Map<String, Object?> toJson() => {'lap': lap, 'timeMs': timeMs, 'totalMs': totalMs, 'speedMph': speedMph};
}

// La velocidad de un lapso como la base y el API 2.0 (200 m por lapso, `workouts.model.ts`): 13 s dan 34.416 mph.
// Con la distancia confirmada (`actualDistanceFurlongs`) distinta de los lapsos, se corrige por ella (`calculateSpeedMphForDistance`).
double lapSpeedMph(int timeMs, {int? actualFurlongs, int? recordedLaps}) {
  if (timeMs <= 0) return 0;
  // Los redondeos de `calculate_lap_speed_mph` (la base) y del API 2.0 (`LAP_MILES`): millas y horas a 6 decimales.
  const miles = 0.124275;
  final hours = (timeMs / 3600000 * 1e6).round() / 1e6;
  final speed = miles / hours;
  if (actualFurlongs == null || recordedLaps == null || recordedLaps <= 0 || actualFurlongs == recordedLaps) {
    return speed;
  }
  return speed * actualFurlongs / recordedLaps;
}

List<WorkoutLap> decodeLaps(String raw) {
  try {
    return [for (final item in jsonDecode(raw) as List) WorkoutLap.fromJson(Map<String, dynamic>.from(item as Map))];
  } catch (_) {
    return const [];
  }
}

// El tiempo como lo muestra la 2.3.1: «12.30» bajo el minuto y «1:01.20» desde el minuto. Nunca el «00:» del frente.
String formatLapTime(int ms) {
  final hundredths = (ms / 10).round();
  final minutes = hundredths ~/ 6000;
  final seconds = (hundredths % 6000) ~/ 100;
  final cents = hundredths % 100;
  final tail = '${seconds.toString().padLeft(minutes > 0 ? 2 : 1, '0')}.${cents.toString().padLeft(2, '0')}';
  return minutes > 0 ? '$minutes:$tail' : tail;
}

// Quién ve un archivo (N3): público también va por el enlace; equipo, quienes tienen acceso al caballo; privado, quien lo subió y
// el dueño.
enum MediaAudience {
  public,
  team,
  private;

  static MediaAudience parse(Object? value) =>
      values.firstWhere((audience) => audience.name == '$value', orElse: () => MediaAudience.public);
}

enum MediaKind { photo, video, audio, other }

// Un archivo del trabajo, como lo manda el API (4.1): la dirección, el tipo, quién lo ve y cuándo se grabó.
class WorkoutMedia {
  const WorkoutMedia({
    required this.url,
    required this.type,
    required this.audience,
    required this.during,
    required this.uploadedBy,
    required this.uploadedAt,
    this.ref = '',
  });

  factory WorkoutMedia.fromJson(Map<String, dynamic> json) {
    final filename = '${json['filename'] ?? json['url'] ?? ''}';
    return WorkoutMedia(
      url: mediaUrl(filename),
      type: '${json['type'] ?? ''}',
      audience: MediaAudience.parse(json['audience']),
      during: json['moment'] == 'during',
      uploadedBy: '${json['uploadedBy'] ?? ''}',
      uploadedAt: DateTime.tryParse('${json['uploadedAt'] ?? ''}'),
      // Con qué se quita (`DELETE /workouts/:id/files?ref=`): la clave de la 2.5, o el nombre tal como está en la base.
      ref: '${json['key'] ?? filename}',
    );
  }

  final String url;
  final String type;
  final MediaAudience audience;
  // Los audios: grabados durante el trabajo o después (Luis, 8-Dic).
  final bool during;
  final String uploadedBy;
  final DateTime? uploadedAt;
  final String ref;

  // El reproductor se elige por la extensión, no por `type` (360_ARCHIVOS, P11): la 2.3.1 guardaba `audio/mp3` en un `.m4a` y
  // `video/mp4` en un `.mov`, y a veces solo `image`. Sin extensión conocida, manda el tipo.
  MediaKind get kind => mediaKindOf(url, type);
}

const _photoExtensions = {'jpg', 'jpeg', 'png', 'webp', 'heic', 'gif'};
const _videoExtensions = {'mp4', 'mov', 'm4v', '3gp'};
const _audioExtensions = {'m4a', 'aac', 'mp3', 'wav', 'caf', 'ogg'};

MediaKind mediaKindOf(String url, String type) {
  final path = Uri.tryParse(url)?.path ?? url;
  final dot = path.lastIndexOf('.');
  final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
  // Lo que dice ser audio es audio, aunque termine en `.mp4`: así guardó la 1.0 sus notas de voz (594 en la base, 13-Dic), sin pista
  // de video. El API 2.0 hace lo mismo (`mediaFiles.ts`).
  if (type.trim().toLowerCase().startsWith('audio')) return MediaKind.audio;
  if (_photoExtensions.contains(extension)) return MediaKind.photo;
  if (_videoExtensions.contains(extension)) return MediaKind.video;
  if (_audioExtensions.contains(extension)) return MediaKind.audio;
  final value = type.toLowerCase();
  if (value.startsWith('image')) return MediaKind.photo;
  if (value.startsWith('video')) return MediaKind.video;
  return MediaKind.other;
}

// Los archivos de `workout.media`, en cualquiera de sus formas (P11), sin las rutas del teléfono que guardó la 2.3.1.
// Cada nombre de un grupo separado por comas es un archivo aparte, con su propio `ref`: así se quita uno y los demás se quedan.
List<WorkoutMedia> decodeMedia(String? raw) => [
  for (final item in mediaItemsOf(raw))
    for (final name in mediaNames('${item['filename'] ?? item['url'] ?? ''}'))
      WorkoutMedia.fromJson({...item, 'filename': name}),
].where((media) => media.url.isNotEmpty).toList();

// El clima al tomarlo, con las claves de la 2.3.1. Solo lectura.
class WorkoutWeather {
  const WorkoutWeather({
    this.temperature,
    this.humidity,
    this.windSpeed,
    this.windDirection,
    this.condition,
    this.recordedAt,
  });

  final double? temperature;
  final double? humidity;
  final double? windSpeed;
  final String? windDirection;
  final String? condition;
  // La hora del lugar al tomarlo, sin zona, como la guardan la 2.3.1 y eAuction.
  final DateTime? recordedAt;

  static WorkoutWeather? parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      double? number(Object? value) => value is num ? value.toDouble() : double.tryParse('${value ?? ''}');
      final weather = WorkoutWeather(
        temperature: number(json['temperature']),
        humidity: number(json['humidity']),
        windSpeed: number(json['windSpeed']),
        windDirection: json['windDirection'] as String?,
        condition: json['condition'] as String?,
        recordedAt: DateTime.tryParse('${json['recordedAt'] ?? ''}'),
      );
      return weather.temperature == null && weather.humidity == null && weather.windSpeed == null ? null : weather;
    } catch (_) {
      return null;
    }
  }
}

// Un trabajo del carrusel: el trabajo, su caballo y mi acceso (si tiene), mis marcas y los comentarios que veo.
// La fecha de un trabajo nuevo (04 § 4.2): la hora de este teléfono, sin zona ni fracción («2026-12-08T06:42:10»). El desfase
// va aparte, en `utcOffset`.
String localDateTime(DateTime at) {
  final local = at.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}'
      'T${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
}

// La hora exacta de un trabajo (04 § 7.5): su fecha es la hora del lugar; con su desfase, el instante en UTC. Sin desfase (los
// viejos y los de la 2.3.1), la fecha como hora de este teléfono, como hasta hoy.
DateTime? workoutInstant(String date, int? utcOffset) {
  final wall = DateTime.tryParse(date.trim().replaceFirst(' ', 'T'));
  if (wall == null) return null;
  if (utcOffset == null) return wall;
  return DateTime.utc(
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
    wall.second,
  ).subtract(Duration(minutes: utcOffset));
}

class WorkoutItem {
  const WorkoutItem({
    required this.workout,
    required this.horse,
    required this.access,
    required this.mark,
    required this.idUser,
    this.removing = false,
    this.received,
  });

  final WorkoutRow workout;
  final HorseRow? horse;
  final UserHorseRow? access;
  final WorkoutMarkRow? mark;
  final String idUser;
  // Borrado, esperando la red.
  final bool removing;
  // Me lo compartieron por enlace y no veo el caballo (4.7b): solo lectura, con la píldora «Compartido · nombre».
  final WorkoutReceived? received;

  String get id => workout.id;
  // Lo recibido puede ser de un caballo que no está en el teléfono: el nombre llega con él.
  bool get horseless => workout.idHorse == null || (horse == null && (received?.horseName ?? '').isEmpty);
  String get horseName => horse?.name ?? received?.horseName ?? '';
  // La hora del lugar, la que se muestra.
  DateTime? get date => DateTime.tryParse(workout.date);
  // La hora exacta: para el orden, el filtro de días y la ventana (04 § 7.5).
  DateTime? get instant => workoutInstant(workout.date, workout.utcOffset);
  List<WorkoutLap> get laps => decodeLaps(workout.laps);
  List<WorkoutMedia> get media => decodeMedia(workout.media);
  WorkoutWeather? get weather => WorkoutWeather.parse(workout.weatherData);
  int get totalMs => laps.isEmpty ? 0 : laps.last.totalMs;
  bool get mine => workout.createdBy == idUser;
  bool get isFavorite => received?.isFavorite ?? mark?.isFavorite ?? false;
  bool get isNew => received == null && (mark?.isNew ?? false);
  bool get pending => received == null && (workout.syncState != RowSync.synced || removing);
  bool get quarantined => workout.syncState == RowSync.quarantine;

  AccessLevel? get level => access == null ? null : AccessLevel.parse(access!.accessType);
  bool get blocked => level == AccessLevel.blocked;
  DateTime? get blockedSince =>
      DateTime.tryParse(access?.accessChangedAt ?? '') ?? DateTime.tryParse(access?.registerDate ?? '');

  // Los permisos de Luis (8-Dic; 04-TRABAJOS § 3). El servidor manda: el teléfono solo esconde botones.
  // Editar, compartir y borrar: el Owner, cualquiera; el Trainer, los suyos; sin caballo, quien lo hizo.
  // Lo recibido es de solo lectura: ni se edita, ni se comparte, ni se comenta (reglas del 8-Dic).
  bool get canEdit =>
      received == null && (horseless ? mine : (level == AccessLevel.owner || (level == AccessLevel.trainer && mine)));
  bool get canShare => canEdit;
  bool get canDelete => canEdit;
  // Comentar: quien lo ve, menos el bloqueado. El creador escribe el suyo en el trabajo.
  bool get canComment => received == null && !blocked;
  // Asignar caballo: solo si no tiene, y quien lo puede editar.
  bool get canAssign => received == null && horseless && mine;
  // Cambiar el caballo (Luis, 9-Dic; 04 §4.2b): quien lo edita. El caballo nuevo, uno donde sea Owner o Trainer (la hoja).
  bool get canChangeHorse => !horseless && canEdit;
  // Agregar a la galería: quien edita el trabajo. Quitar un archivo: quien lo subió o el Owner; sin caballo, el creador
  // (04 §4.6). El bloqueado, nada.
  bool get canAddFiles => canEdit && !blocked;
  bool canRemoveFile(WorkoutMedia file) =>
      received == null && !blocked && (file.uploadedBy == idUser || (horseless ? mine : level == AccessLevel.owner));
}

// Lo que me compartieron por enlace (04-TRABAJOS 4.7b): quién, lo que eligió y mi favorito. El trabajo va en `WorkoutItem`.
class WorkoutReceived {
  const WorkoutReceived({
    required this.sharedBy,
    required this.horseName,
    required this.isFavorite,
    this.photos = false,
    this.videos = false,
    this.audios = false,
    this.details = false,
  });

  final String sharedBy;
  final String horseName;
  final bool isFavorite;
  final bool photos;
  final bool videos;
  final bool audios;
  final bool details;
}

// El filtro del carrusel (cuadro 11): se combinan entre sí.
enum DistanceBand { short, middle, gates }

enum DateWindow { always, days7, days30, days90 }

class WorkoutFilter {
  const WorkoutFilter({
    this.idHorses = const {},
    this.horseless = false,
    this.surface,
    this.band,
    this.window = DateWindow.always,
  });

  // Varios caballos a la vez, y «Sin caballo» junto con ellos (Luis, 8-Dic: selección múltiple). Pasa el trabajo de
  // cualquiera de los elegidos. Sin ninguno, todos.
  final Set<String> idHorses;
  final bool horseless;
  final String? surface;
  final DistanceBand? band;
  final DateWindow window;

  static const none = WorkoutFilter();

  bool get isEmpty => idHorses.isEmpty && !horseless && surface == null && band == null && window == DateWindow.always;

  WorkoutFilter copyWith({
    Set<String>? idHorses,
    bool? horseless,
    Object? surface = _keep,
    Object? band = _keep,
    DateWindow? window,
  }) => WorkoutFilter(
    idHorses: idHorses ?? this.idHorses,
    horseless: horseless ?? this.horseless,
    surface: surface == _keep ? this.surface : surface as String?,
    band: band == _keep ? this.band : band as DistanceBand?,
    window: window ?? this.window,
  );

  bool matches(WorkoutItem item, DateTime now) {
    if (idHorses.isNotEmpty || horseless) {
      final picked = item.horseless ? horseless : idHorses.contains(item.workout.idHorse);
      if (!picked) return false;
    }
    if (surface != null && item.workout.surface != surface) return false;
    if (band != null) {
      final furlongs = distanceFurlongs(item.workout.distance);
      final inBand = switch (band!) {
        DistanceBand.short => furlongs != null && furlongs <= 3,
        DistanceBand.middle => furlongs != null && furlongs >= 4 && furlongs <= 6,
        DistanceBand.gates => item.workout.distance.startsWith('Gate'),
      };
      if (!inBand) return false;
    }
    final days = switch (window) {
      DateWindow.always => null,
      DateWindow.days7 => 7,
      DateWindow.days30 => 30,
      DateWindow.days90 => 90,
    };
    if (days != null) {
      final date = item.instant;
      if (date == null || date.isBefore(now.subtract(Duration(days: days)))) return false;
    }
    return true;
  }
}

const _keep = Object();

// Un comentario que veo: el mío o uno visible de otro. El del creador sale del trabajo.
class WorkoutComment {
  const WorkoutComment({
    required this.idUser,
    required this.name,
    required this.text,
    required this.visible,
    required this.mine,
    required this.byCreator,
  });

  final String idUser;
  final String name;
  final String text;
  final bool visible;
  final bool mine;
  final bool byCreator;
}
