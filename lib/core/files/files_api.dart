import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_failure.dart';

// La subida en tres pasos de eAuction 2.0 (`files_api.dart`, fase 4), la de toda la app (04 §4.6; 360_ARCHIVOS_20261209):
// 1. `POST /files/uploads` pide permiso: el API revisa el destino, el tipo y el tamaño, y devuelve un boleto y la dirección
//    firmada del bucket;
// 2. el teléfono sube el archivo directo al bucket (`PUT` firmado, sin el token del API);
// 3. `POST /files/uploads/complete` verifica lo subido, lo publica y lo anota en su destino.
// Los destinos son `avatar` (tu foto), `horse` (la foto del caballo) y `workout` (la galería). Quitar la foto del caballo es
// `DELETE /horses/:id/photo`; la del perfil, `PUT /me` con `profileMedia: null`.
class FilesApi {
  FilesApi(this._client, this._storage);

  final ApiClient _client;
  // Un Dio aparte, sin la base ni el token del API: la dirección firmada rechaza cabeceras de más.
  final Dio _storage;

  // Reintentar nunca duplica (eAuction, 13-Nov: dos videos repetidos al pasar de datos a Wi-Fi). Cada pendiente guarda su
  // pedido (`saved`: el boleto y la dirección firmada) y siempre reusa la misma clave:
  // 1. confirma con el boleto guardado: si el archivo ya llegó, el API no repite una clave anotada;
  // 2. si el API dice que no llegó, lo vuelve a enviar a la MISMA dirección y confirma;
  // 3. solo si la dirección venció (15 min) o no hay pedido guardado, pide uno nuevo y avisa con `onRequest`.
  // Sin red o con el servidor caído se corta con `ApiFailure`, y se reintenta después con el mismo pedido.
  // Devuelve la respuesta de `complete`.
  Future<Map<String, dynamic>> upload({
    required Map<String, Object> body,
    required int size,
    required Stream<List<int>> Function() open,
    String? saved,
    Future<void> Function(String request)? onRequest,
    // Lo que se manda al confirmar, además del boleto: en el trabajo, `audience` y `moment` (04 §4.6).
    Map<String, Object> complete = const {},
    // El avance de la subida al bucket, de 0 a 1: el anillo de la galería.
    void Function(double progress)? onProgress,
  }) async {
    Future<Map<String, dynamic>> confirm(String ticket) => _complete(ticket, complete);
    final previous = savedRequest(saved);
    if (previous != null) {
      final ticket = previous['ticket'] as String;
      try {
        return await confirm(ticket);
      } on ApiFailure catch (failure) {
        debugPrint('FilesApi.upload => confirmar con el pedido guardado: ${failure.status} ${failure.code}');
        if (failure.kind != FailureKind.api || (failure.status ?? 0) >= 500) rethrow;
      }
      if (previous['upload'] is Map) {
        try {
          await _put(previous, size, open, onProgress);
          return await confirm(ticket);
        } on DioException catch (error) {
          // Sin respuesta: corte de red. Se reintenta después con el mismo pedido.
          if (error.response?.statusCode == null) throw ApiFailure.fromDio(error);
          debugPrint(
            'FilesApi.upload => la dirección guardada ya no sirve (${error.response?.statusCode}): pedido nuevo',
          );
        }
      }
    }
    final request = await _client.post('/files/uploads', body: body);
    if (request['ticket'] is! String || request['upload'] is! Map) throw const ApiFailure(FailureKind.unknown);
    await onRequest?.call(jsonEncode({'ticket': request['ticket'], 'upload': request['upload']}));
    try {
      await _put(request, size, open, onProgress);
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
    return confirm(request['ticket'] as String);
  }

  // Quita la foto del caballo. Devuelve `{horse, access}`, como las demás rutas del caballo.
  Future<Map<String, dynamic>> removeHorsePhoto(String idHorse) => _client.delete('/horses/$idHorse/photo');

  // Quita un archivo del trabajo por su clave o su URL. Devuelve la vista del trabajo (4.1) con `removed`.
  Future<Map<String, dynamic>> removeWorkoutFile(String idWorkout, String ref) =>
      _client.delete('/workouts/$idWorkout/files', query: {'ref': ref});

  // Pasa al trabajo una foto o una nota que ya subió en vivo, sin subirla otra vez (09-EN_VIVO, 2.4). Repetirla no duplica.
  // Devuelve la vista del trabajo, como `complete`.
  Future<Map<String, dynamic>> attachFromLive(String idWorkout, Map<String, Object> body) =>
      _client.post('/workouts/$idWorkout/files/from-live', body: body);

  // El paso 2: el archivo directo al bucket con la dirección firmada.
  Future<void> _put(
    Map<String, dynamic> request,
    int size,
    Stream<List<int>> Function() open,
    void Function(double progress)? onProgress,
  ) async {
    final upload = Map<String, dynamic>.from(request['upload'] as Map);
    await _storage.request<void>(
      upload['url'] as String,
      data: open(),
      options: Options(
        method: '${upload['method'] ?? 'PUT'}',
        headers: {
          ...Map<String, dynamic>.from(upload['headers'] as Map? ?? const {}),
          Headers.contentLengthHeader: size,
        },
      ),
      onSendProgress: onProgress == null || size <= 0 ? null : (sent, _) => onProgress((sent / size).clamp(0, 1)),
    );
  }

  Future<Map<String, dynamic>> _complete(String ticket, Map<String, Object> extra) =>
      _client.post('/files/uploads/complete', body: {'ticket': ticket, ...extra});

  // El pedido guardado: el JSON con el boleto y la dirección, o null si no se entiende.
  static Map<String, dynamic>? savedRequest(String? saved) {
    if (saved == null || saved.isEmpty) return null;
    try {
      final value = jsonDecode(saved);
      return value is Map && value['ticket'] is String ? Map<String, dynamic>.from(value) : null;
    } catch (_) {
      return null;
    }
  }
}

final storageDioProvider = Provider<Dio>((ref) => Dio());

final filesApiProvider = Provider<FilesApi>(
  (ref) => FilesApi(ref.watch(apiClientProvider), ref.watch(storageDioProvider)),
);
