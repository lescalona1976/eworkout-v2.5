import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';

// El API 2.0 de Trabajos (`api_v2/04-TRABAJOS.md`). Lo que sube la cola (el trabajo, mis marcas y mi comentario) lo llama la
// sincronía; el enlace para compartir pide red y nunca va a la cola, como en Caballos.

// Lo que va en el enlace (4.7): lo básico siempre; fotos, videos, audios y detalles, si se encienden.
class WorkoutShareOptions {
  // Los mismos valores por omisión del API: todo apagado.
  const WorkoutShareOptions({this.photos = false, this.videos = false, this.audios = false, this.details = false});

  final bool photos;
  final bool videos;
  final bool audios;
  final bool details;

  Map<String, Object?> toJson() => {'photos': photos, 'videos': videos, 'audios': audios, 'details': details};

  WorkoutShareOptions copyWith({bool? photos, bool? videos, bool? audios, bool? details}) => WorkoutShareOptions(
    photos: photos ?? this.photos,
    videos: videos ?? this.videos,
    audios: audios ?? this.audios,
    details: details ?? this.details,
  );
}

// Quiénes dejan de ver un trabajo al cambiarlo de caballo (4.2b). `names` es null cuando el API no los da.
class HorseChangePreview {
  const HorseChangePreview({required this.count, this.names});

  final int count;
  final List<String>? names;

  factory HorseChangePreview.fromJson(Map<String, dynamic> json) {
    final losing = json['losing'] is Map ? Map<String, dynamic>.from(json['losing'] as Map) : const <String, dynamic>{};
    final users = losing['users'];
    return HorseChangePreview(
      count: (losing['count'] as num?)?.toInt() ?? 0,
      names: users is List
          ? [
              for (final user in users.whereType<Map>())
                '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim(),
            ].where((name) => name.isNotEmpty).toList()
          : null,
    );
  }
}

class WorkoutsApi {
  WorkoutsApi(this._api);

  final ApiClient _api;

  // 4.2: crear (201) o editar (200) con `baseVersion`. Responde la vista del trabajo (4.1).
  Future<Map<String, dynamic>> saveWorkout(String id, Map<String, Object?> body) =>
      _api.put('/workouts/$id', body: body);

  // 4.2b: antes de cambiar el caballo, quiénes dejan de verlo. Con nombres solo para el Owner del caballo actual; los demás
  // reciben cuántos (`users: null`). Pide red: no va a la cola.
  Future<HorseChangePreview> horseChange(String id, String idHorse) async {
    final json = await _api.get('/workouts/$id/horse-change', query: {'idHorse': idHorse});
    return HorseChangePreview.fromJson(json);
  }

  // 4.3: favorito y «Nuevo».
  Future<Map<String, dynamic>> saveMine(String id, Map<String, Object?> body) =>
      _api.put('/workouts/$id/me', body: body);

  // 4.4: mi comentario en un trabajo ajeno.
  Future<Map<String, dynamic>> saveComment(String id, Map<String, Object?> body) =>
      _api.put('/workouts/$id/comments/me', body: body);

  Future<Map<String, dynamic>> deleteComment(String id) => _api.delete('/workouts/$id/comments/me');

  // 4.5: borrar para todos. Si ya no existe responde `removed: false`, y reintentar es seguro.
  Future<Map<String, dynamic>> deleteWorkout(String id) => _api.delete('/workouts/$id');

  // 4.7: el enlace público. El mismo trabajo con las mismas opciones devuelve el mismo enlace.
  Future<String> createShareLink(String id, WorkoutShareOptions options) async {
    final json = await _api.post('/workouts/$id/share-links', body: options.toJson());
    return '${json['url'] ?? ''}';
  }

  // 07-CLIMA: el clima de ahora en el punto, con las 8 claves de `weatherData`. El punto sale redondeado a 2 decimales (como
  // 1 km): el API igual lo redondea, pero así tampoco queda exacto en el registro de nginx. Lanza ApiFailure (503
  // `WEATHER_UNAVAILABLE` sin llave o con OpenWeatherMap caído).
  Future<Map<String, Object?>> weather({required double lat, required double lon}) async {
    String rounded(double value) => ((value * 100).round() / 100).toStringAsFixed(2);
    final json = await _api.get('/weather', query: {'lat': rounded(lat), 'lon': rounded(lon)});
    return json.cast<String, Object?>();
  }
}

final workoutsApiProvider = Provider<WorkoutsApi>((ref) => WorkoutsApi(ref.watch(apiClientProvider)));
