import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_failure.dart';

// La foto del perfil (02-MAS, 3.7), la subida en tres pasos de eAuction 2.0 (`files_api.dart`, destino `avatar`):
// 1. `POST /files/uploads` pide permiso: el API revisa el tipo y el tamaño y devuelve un boleto firmado y la dirección de subida;
// 2. el teléfono sube el archivo directo al almacenamiento (`PUT` firmado, sin el token del API);
// 3. `POST /files/uploads/complete` verifica lo subido, lo publica y lo anota en tu perfil.
// Mientras el API no tenga almacenamiento, el paso 1 responde 503 `STORAGE_UNAVAILABLE` y la app lo dice con su texto.
class FilesApi {
  FilesApi(this._client, this._storage);

  final ApiClient _client;
  // Un Dio aparte, sin la base ni el token del API: la dirección firmada rechaza cabeceras de más.
  final Dio _storage;

  // Devuelve el `profileMedia` nuevo, tal cual lo guarda el API.
  Future<Object?> uploadAvatar({required Uint8List bytes, required String contentType}) async {
    final ticket = await _client.post(
      '/files/uploads',
      body: {'purpose': 'avatar', 'contentType': contentType, 'size': bytes.length},
    );
    final upload = ticket['upload'];
    if (upload is! Map || upload['url'] is! String) throw const ApiFailure(FailureKind.unknown);
    final headers = upload['headers'] is Map ? Map<String, Object>.from(upload['headers'] as Map) : <String, Object>{};
    try {
      await _storage.request<void>(
        upload['url'] as String,
        data: Stream.fromIterable([bytes]),
        options: Options(
          method: '${upload['method'] ?? 'PUT'}',
          headers: {...headers, Headers.contentLengthHeader: bytes.length},
        ),
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
    final done = await _client.post('/files/uploads/complete', body: {'ticket': ticket['ticket']});
    return done['profileMedia'];
  }
}

final storageDioProvider = Provider<Dio>((ref) => Dio());

final filesApiProvider = Provider<FilesApi>(
  (ref) => FilesApi(ref.watch(apiClientProvider), ref.watch(storageDioProvider)),
);
