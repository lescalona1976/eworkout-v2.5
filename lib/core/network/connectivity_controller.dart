import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config.dart';
import '../api/api_failure.dart';

// El estado de red de toda la app, el de eAuction 2.0 (su doc 03 §4 y 360_CONECTIVIDAD_20261110.md). En eWorkout no bloquea
// nada: todo se guarda primero en el teléfono; solo dice si la sincronía puede subir y bajar.
enum NetworkStatus {
  // Al arrancar, antes de saber nada. No se avisa.
  unknown,
  online,
  // El teléfono no tiene red.
  offline,
  // Hay red, pero el API no contesta (caído, 502-504 o sin respuesta a tiempo).
  serverDown;

  bool get isDown => this == offline || this == serverDown;

  // Volvió la conexión: lo que falló por red puede recargarse.
  static bool recovered(NetworkStatus? previous, NetworkStatus next) =>
      (previous?.isDown ?? false) && next == NetworkStatus.online;
}

// Lo que el controlador necesita del mundo. Es una interfaz para probarlo sin plataforma ni red.
abstract interface class NetworkProbe {
  // Si el teléfono tiene alguna interfaz de red. Es solo una pista: no dice si el API contesta.
  Future<bool> hasInterface();
  Stream<bool> interfaceChanges();
  // La verdad: `GET /health` del API, liviano y público.
  Future<bool> serverResponds();

  // Si hay Wi-Fi (o cable), y cuándo cambia: en eAuction, los videos grandes del cronómetro suben solos con Wi-Fi.
  Future<bool> onWifi();
  Stream<bool> wifiChanges();
}

class DeviceNetworkProbe implements NetworkProbe {
  DeviceNetworkProbe(this._connectivity, this._dio);

  final Connectivity _connectivity;
  final Dio _dio;

  // Cualquier interfaz cuenta (wifi, móvil, ethernet o VPN); solo `none` es sin red.
  static bool _any(List<ConnectivityResult> results) => results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> hasInterface() async => _any(await _connectivity.checkConnectivity());

  @override
  Stream<bool> interfaceChanges() => _connectivity.onConnectivityChanged.map(_any).distinct();

  static bool _wifi(List<ConnectivityResult> results) =>
      results.contains(ConnectivityResult.wifi) || results.contains(ConnectivityResult.ethernet);

  @override
  Future<bool> onWifi() async => _wifi(await _connectivity.checkConnectivity());

  @override
  Stream<bool> wifiChanges() => _connectivity.onConnectivityChanged.map(_wifi).distinct();

  @override
  Future<bool> serverResponds() async {
    try {
      final response = await _dio.get<Object>(
        '/health',
        options: Options(sendTimeout: AppConfig.healthTimeout, receiveTimeout: AppConfig.healthTimeout),
      );
      return response.statusCode == 200;
    } on DioException {
      return false;
    }
  }
}

class ConnectivityController extends Notifier<NetworkStatus> {
  StreamSubscription<bool>? _interface;
  Timer? _recheck;
  Future<void>? _confirming;
  bool _hasInterface = true;

  @override
  NetworkStatus build() {
    final probe = ref.watch(networkProbeProvider);
    _interface = probe.interfaceChanges().listen(_onInterface);
    ref.onDispose(() {
      _interface?.cancel();
      _recheck?.cancel();
    });
    unawaited(_seed(probe));
    return NetworkStatus.unknown;
  }

  // Al arrancar se pregunta al API de una vez, sin esperar a la primera petición: en una pantalla que no pide nada (el
  // login), un servidor caído pasaba inadvertido (prueba de Luis en el simulador, 10-Nov). La interfaz del sistema solo
  // decide cómo se llama la caída (sin red o servidor caído), nunca si la hay (Luis, 14-Nov).
  Future<void> _seed(NetworkProbe probe) async {
    final has = await probe.hasInterface();
    if (!ref.mounted) return;
    _hasInterface = has;
    if (state != NetworkStatus.unknown) return;
    await confirm();
  }

  // La pista del sistema. Tras un reinicio en desarrollo, `connectivity_plus` puede avisar «sin red» aunque la haya, y la
  // barra roja quedaba fija: la vez de Luis del 14-Nov. Por eso, perder la interfaz se confirma con el API, como recuperarla.
  void _onInterface(bool has) {
    _hasInterface = has;
    if (!has || state.isDown) unawaited(confirm());
  }

  // El cliente de red informa el resultado de cada petición: es lo que manda.
  void reportReachable() => _set(NetworkStatus.online);

  void reportFailure(ApiFailure failure) {
    switch (failure.kind) {
      case FailureKind.noConnection:
        _set(_hasInterface ? NetworkStatus.serverDown : NetworkStatus.offline);
      case FailureKind.timeout:
      case FailureKind.server:
        _set(NetworkStatus.serverDown);
      case FailureKind.api:
        // El API contestó con su error: hay conexión.
        _set(NetworkStatus.online);
      case FailureKind.unknown:
        // Una respuesta del servidor, aunque rara, también es conexión.
        if (failure.status != null) _set(NetworkStatus.online);
    }
  }

  // Pregunta al API si contesta. Una sola consulta a la vez.
  Future<void> confirm() => _confirming ??= _confirm().whenComplete(() => _confirming = null);

  // El API manda: si contesta, hay conexión, diga lo que diga el sistema.
  Future<void> _confirm() async {
    final ok = await ref.read(networkProbeProvider).serverResponds();
    if (!ref.mounted) return;
    if (ok) {
      _set(NetworkStatus.online);
    } else if (!state.isDown || !_hasInterface) {
      // Ya caído, el aviso no cambia de nombre mientras el API siga sin contestar; perder la interfaz sí lo vuelve «sin red».
      _set(_hasInterface ? NetworkStatus.serverDown : NetworkStatus.offline);
    }
  }

  void _set(NetworkStatus next) {
    if (next == state) return;
    state = next;
    // Mientras esté caído, se vuelve a preguntar cada tanto; al volver, se deja de preguntar.
    if (next.isDown) {
      // Siempre, también si el sistema dice que no hay red: su aviso puede ser falso (14-Nov).
      _recheck ??= Timer.periodic(AppConfig.networkRecheck, (_) => unawaited(confirm()));
    } else {
      _recheck?.cancel();
      _recheck = null;
    }
    debugPrint('Connectivity => $next');
  }
}

final networkProbeProvider = Provider<NetworkProbe>(
  (ref) => DeviceNetworkProbe(Connectivity(), Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl))),
);

final connectivityProvider = NotifierProvider<ConnectivityController, NetworkStatus>(ConnectivityController.new);

// Sin reintentos automáticos de Riverpod 3 en toda la app: con el servidor caído, cada pantalla lo
// martillaría por su cuenta (doc 04: «Reintentos automáticos amplifican», 25-Oct). Lo que falló por
// red se recarga una vez, cuando vuelve la conexión (`reloadOnReconnect`), o con «Reintentar».
Duration? noAutomaticRetry(int retryCount, Object error) => null;

// Recarga lo que falló por red cuando vuelve la conexión (la idea de `RecargaAlVolverLaRed` de la 1.0,
// declarada una sola vez). `failed` dice si lo último que se cargó falló; `reload`, cómo recargarlo.
extension ReloadOnReconnect on Ref {
  void reloadOnReconnect({required bool Function() failed, required void Function() reload}) {
    listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (NetworkStatus.recovered(previous, next) && failed()) reload();
    });
  }
}
