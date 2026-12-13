import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config.dart';
import '../network/connectivity_controller.dart';
import '../session/app_notices.dart';
import '../session/device_identity.dart';
import '../session/session_controller.dart';
import 'api_failure.dart';

// Lo que el cliente necesita de la sesión. Se pasa como interfaz para que el cliente no dependa de la sesión, y para probarlo
// sin ella (como en eAuction 2.0).
abstract interface class ApiSessionHooks {
  Future<String?> accessToken();
  // Renueva el token de acceso. Devuelve false si no hubo forma.
  Future<bool> refreshAccess();
  void onSessionKicked();
  void onAccountDeleted();
  void onUpdateRequired();
  Future<String> userAgent();
}

// A quién le cuenta el cliente cómo le fue con el servidor: el estado de red de la app.
abstract interface class ApiNetworkObserver {
  void onReachable();
  void onFailure(ApiFailure failure);
}

// El único cliente de red de la app (doc 03 de eAuction, regla 4). Toda respuesta sale como mapa JSON, y todo fallo como
// ApiFailure. En eWorkout nunca es el camino para guardar: lo hecho se guarda primero en drift y la sincronía lo sube después.
class ApiClient {
  ApiClient({required this._dio, required this._hooks, this._network});

  final Dio _dio;
  final ApiSessionHooks _hooks;
  final ApiNetworkObserver? _network;

  // Los plazos de eAuction (los que ganó su 1.0): 15 s para conectar y 30 s para la respuesta.
  static Dio buildDio({String baseUrl = AppConfig.apiBaseUrl}) => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query, bool authenticated = true}) =>
      _send('GET', path, query: query, authenticated: authenticated);

  // `cancelToken` aborta una petición que ya no hace falta. Una cancelación no es falla de red.
  Future<Map<String, dynamic>> post(String path, {Object? body, bool authenticated = true, CancelToken? cancelToken}) =>
      _send('POST', path, body: body, authenticated: authenticated, cancelToken: cancelToken);

  Future<Map<String, dynamic>> put(String path, {Object? body}) => _send('PUT', path, body: body, authenticated: true);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body, authenticated: true);

  Future<Map<String, dynamic>> delete(String path, {Map<String, dynamic>? query, Object? body}) =>
      _send('DELETE', path, query: query, body: body, authenticated: true);

  // `authenticated: false` es para /auth/*: no lleva token ni intenta renovarlo.
  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required bool authenticated,
    CancelToken? cancelToken,
  }) async {
    var renewed = false;
    while (true) {
      final headers = <String, Object>{'User-Agent': await _hooks.userAgent()};
      if (authenticated) {
        final token = await _hooks.accessToken();
        if (token != null) headers['Authorization'] = 'Bearer $token';
      }

      try {
        final response = await _dio.request<Object>(
          path,
          data: body,
          queryParameters: query,
          options: Options(method: method, headers: headers),
          cancelToken: cancelToken,
        );
        _network?.onReachable();
        final data = response.data;
        return data is Map<String, dynamic> ? data : <String, dynamic>{};
      } on DioException catch (error) {
        final failure = ApiFailure.fromDio(error);
        _network?.onFailure(failure);

        // Tiene prioridad sobre todo lo demás, también sobre el límite de dispositivos.
        if (failure.hasCode(ApiFailure.updateRequired)) _hooks.onUpdateRequired();

        if (authenticated && failure.hasCode(ApiFailure.tokenExpired) && !renewed) {
          renewed = true;
          if (await _hooks.refreshAccess()) continue;
        }
        if (authenticated && failure.hasCode(ApiFailure.sessionKicked)) _hooks.onSessionKicked();
        if (authenticated && failure.hasCode(ApiFailure.accountDeleted)) _hooks.onAccountDeleted();
        throw failure;
      }
    }
  }
}

final dioProvider = Provider<Dio>((ref) => ApiClient.buildDio());

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(dio: ref.watch(dioProvider), hooks: _RiverpodHooks(ref), network: _RiverpodNetwork(ref)),
);

class _RiverpodNetwork implements ApiNetworkObserver {
  _RiverpodNetwork(this._ref);

  final Ref _ref;

  @override
  void onReachable() => _ref.read(connectivityProvider.notifier).reportReachable();

  @override
  void onFailure(ApiFailure failure) => _ref.read(connectivityProvider.notifier).reportFailure(failure);
}

// Une el cliente con la sesión y los avisos sin crear un ciclo: los lee en el momento de usarlos (eAuction).
class _RiverpodHooks implements ApiSessionHooks {
  _RiverpodHooks(this._ref);

  final Ref _ref;

  @override
  Future<String?> accessToken() => _ref.read(sessionProvider.notifier).validAccessToken();

  @override
  Future<bool> refreshAccess() => _ref.read(sessionProvider.notifier).refreshAccess();

  @override
  void onSessionKicked() => _ref.read(sessionProvider.notifier).onKicked();

  @override
  void onAccountDeleted() => unawaited(_ref.read(sessionProvider.notifier).accountDeleted());

  @override
  void onUpdateRequired() => _ref.read(appNoticeProvider.notifier).show(AppNotice.updateRequired);

  @override
  Future<String> userAgent() async => (await _ref.read(deviceIdentityProvider).load()).userAgent;
}
