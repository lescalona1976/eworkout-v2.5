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

class WorkoutsApi {
  WorkoutsApi(this._api);

  final ApiClient _api;

  // 4.2: crear (201) o editar (200) con `baseVersion`. Responde la vista del trabajo (4.1).
  Future<Map<String, dynamic>> saveWorkout(String id, Map<String, Object?> body) =>
      _api.put('/workouts/$id', body: body);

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
}

final workoutsApiProvider = Provider<WorkoutsApi>((ref) => WorkoutsApi(ref.watch(apiClientProvider)));
