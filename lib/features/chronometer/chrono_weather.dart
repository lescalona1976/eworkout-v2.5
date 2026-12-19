import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

import '../../core/api/api_failure.dart';
import '../../l10n/app_localizations.dart';
import '../workouts/workouts_api.dart';

// El clima del cronómetro (fase 2; doc 01, 9-Dic, «El clima, fase 2»; maqueta `maqueta_clima_entrega1_20261209.html`), el de
// eAuction 2.0 (`chrono_weather.dart`): la ubicación aproximada del teléfono y `GET /v2/weather` (api_v2/07-CLIMA.md). Si algo
// falla, el cronómetro sigue igual y el trabajo se guarda sin clima. Cambios sobre eAuction:
// - el permiso no se pide solo al abrir: la primera vez va una hoja previa (la pantalla la muestra), y después solo al tocar el
//   renglón;
// - sin red se distingue de «no disponible», y se reintenta hasta guardar (la pantalla lleva el reloj);
// - se muestra en °F y mph y se guarda como llega, en °C y km/h.

/// El permiso de ubicación, visto desde la app.
enum LocationAccess {
  granted,

  /// No lo ha dado: todavía se puede pedir (en Android, también si lo negó una vez).
  denied,

  /// Lo negó para siempre: solo desde los ajustes del teléfono.
  deniedForever,

  /// La ubicación del teléfono está apagada.
  serviceOff,
}

/// Por qué no hay clima.
enum WeatherProblem {
  denied,
  deniedForever,
  serviceOff,

  /// Sin red: se toma al volver la señal.
  offline,

  /// No se supo dónde está el teléfono, o el servicio del clima no respondió (503).
  unavailable;

  /// Se arregla tocando el renglón: pedir el permiso o abrir los ajustes.
  bool get canFix => this == denied || this == deniedForever || this == serviceOff;
}

/// El clima, o por qué no lo hay.
class WeatherResult {
  const WeatherResult.data(Map<String, Object?> this.data) : problem = null;
  const WeatherResult.problem(WeatherProblem this.problem) : data = null;

  final Map<String, Object?>? data;
  final WeatherProblem? problem;
}

/// Dónde está el teléfono, aproximado: basta para el clima, y el API igual lo redondea a 2 decimales.
abstract class ChronoLocation {
  /// El estado del permiso, sin pedirlo.
  Future<LocationAccess> status();

  /// Pide el permiso al sistema (si ya se negó para siempre, el sistema no pregunta).
  Future<LocationAccess> request();

  Future<({double lat, double lon})?> current();
}

// Cómo se busca el punto (360_UBICACION_CLIMA_20261211; Luis, 11-Dic): primero la última ubicación conocida si es reciente
// (al instante, sin encender nada); si no, la de ahora con precisión media, como la 2.3.1 (la baja, la de menor consumo de
// Android, no contestaba nunca en el A34); si se corta, la última conocida aunque tenga hasta 2 horas: para el clima basta,
// el caballo no se mueve de la finca y el API redondea a 2 decimales (~1,1 km). Desde el 16-Dic (Luis), la de hasta 2 horas
// se usa al instante y la de ahora se busca por detrás; solo sin ninguna conocida se espera la de ahora, hasta 15 s.
class DeviceChronoLocation implements ChronoLocation {
  DeviceChronoLocation({DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// La última conocida se usa sin buscar si tiene a lo sumo esto (lo mismo que dura el clima).
  static const recentFor = ChronoWeather.freshFor;

  /// La última conocida, como respaldo cuando la de ahora no llega.
  static const fallbackFor = Duration(hours: 2);

  static const timeLimit = Duration(seconds: 15);

  final DateTime Function() _now;

  GeolocatorPlatform get _geo => GeolocatorPlatform.instance;

  static LocationAccess _access(LocationPermission permission) => switch (permission) {
    LocationPermission.whileInUse || LocationPermission.always => LocationAccess.granted,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    LocationPermission.denied || LocationPermission.unableToDetermine => LocationAccess.denied,
  };

  @override
  Future<LocationAccess> status() async {
    try {
      if (!await _geo.isLocationServiceEnabled()) return LocationAccess.serviceOff;
      return _access(await _geo.checkPermission());
    } catch (error) {
      debugPrint('ChronoLocation.status => $error');
      return LocationAccess.denied;
    }
  }

  @override
  Future<LocationAccess> request() async {
    try {
      if (!await _geo.isLocationServiceEnabled()) return LocationAccess.serviceOff;
      return _access(await _geo.requestPermission());
    } catch (error) {
      debugPrint('ChronoLocation.request => $error');
      return LocationAccess.denied;
    }
  }

  // La búsqueda de la de ahora en curso: una sola a la vez, también la que va por detrás.
  Future<Position>? _search;

  // Lo último que trajo una búsqueda: en Android la última conocida del sistema no siempre se pone al día con ella.
  Position? _found;

  @override
  Future<({double lat, double lon})?> current() async {
    final last = _newest(await _lastKnown(), _found);
    if (last != null && _age(last) <= recentFor) return _pointOf(last);
    // Con una conocida de hasta 2 horas no se espera (Luis, 16-Dic): el A34 casi nunca entrega la de ahora en 15 s con el
    // permiso aproximado, y el usuario esperaba eso para terminar con el mismo punto. La de ahora se busca por detrás y sirve
    // para la próxima vez.
    if (last != null && _age(last) <= fallbackFor) {
      unawaited(_searchNow().then<void>((_) {}, onError: (Object error) => _log(error, last)));
      return _pointOf(last);
    }
    try {
      return _pointOf(await _searchNow());
    } catch (error) {
      _log(error, null);
      return null;
    }
  }

  // La limpieza va en `whenComplete`, que siempre corre después de que `??=` guardó la búsqueda: con un `finally` dentro, una
  // falla en el acto limpiaba antes de guardar y la búsqueda fallida quedaba para siempre (traspaso de eAuction, 18-Dic).
  Future<Position> _searchNow() => _search ??= _locateNow().whenComplete(() => _search = null);

  Future<Position> _locateNow() async {
    final position = await _geo.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: timeLimit),
    );
    _found = position;
    return position;
  }

  // Una línea por intento, con lo que se hizo: el reintento ya va frenado (ChronoWeather.locationRetry).
  void _log(Object error, Position? used) => debugPrint(
    'ChronoLocation.current => $error; ${used != null ? 'se usó la última conocida de hace ${_age(used).inMinutes} min' : 'sin respaldo'}',
  );

  static Position? _newest(Position? a, Position? b) {
    if (a == null || b == null) return a ?? b;
    return a.timestamp.isAfter(b.timestamp) ? a : b;
  }

  Future<Position?> _lastKnown() async {
    try {
      return await _geo.getLastKnownPosition();
    } catch (error) {
      debugPrint('ChronoLocation.lastKnown => $error');
      return null;
    }
  }

  Duration _age(Position position) => _now().difference(position.timestamp);

  static ({double lat, double lon}) _pointOf(Position position) => (lat: position.latitude, lon: position.longitude);
}

final chronoLocationProvider = Provider<ChronoLocation>((ref) => DeviceChronoLocation());

/// El clima de ahora donde está el teléfono, para el renglón del cronómetro. La pantalla decide cuándo buscarlo; aquí se
/// busca y se recuerda.
class ChronoWeather extends ChangeNotifier {
  ChronoWeather(this._location, this._api, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// El API guarda cada punto 10 minutos: antes de eso no vale la pena volver a preguntar.
  static const freshFor = Duration(minutes: 10);

  /// Tras un corte de la ubicación, el reintento de rutina no la vuelve a pedir antes de esto: cada intento la enciende 15 s
  /// (360_UBICACION_CLIMA_20261211). Lo que pide el usuario o la pantalla (`force`) no espera.
  static const locationRetry = Duration(minutes: 5);

  final ChronoLocation _location;
  final WorkoutsApi _api;
  final DateTime Function() _now;

  /// Lo último que se supo; null mientras se busca la primera vez.
  WeatherResult? get result => _result;
  WeatherResult? _result;

  bool get busy => _busy;
  bool _busy = false;

  DateTime? _fetchedAt;
  // El último punto: al reintentar por falta de red no se vuelve a pedir la ubicación.
  ({double lat, double lon})? _point;
  DateTime? _pointAt;
  DateTime? _locationFailedAt;
  bool _disposed = false;

  /// Hay que buscarlo: nunca se tuvo, falló, o tiene más de 10 minutos.
  bool get isStale {
    final at = _fetchedAt;
    return _result?.data == null || at == null || _now().difference(at) > freshFor;
  }

  Future<LocationAccess> status() => _location.status();

  /// Pide el permiso y, si lo dan, busca el clima.
  Future<void> request() async {
    final access = await _location.request();
    if (_disposed) return;
    if (access == LocationAccess.granted) return refresh(force: true);
    _set(WeatherResult.problem(_problemOf(access)));
  }

  /// Busca el clima. Si falla y lo anterior todavía está fresco, se queda con lo anterior. Sin [force], la ubicación no se
  /// vuelve a pedir hasta [locationRetry] después de un corte.
  Future<void> refresh({bool force = false}) async {
    if (_busy || _disposed) return;
    _busy = true;
    notifyListeners();
    WeatherResult next;
    try {
      next = await _load(force);
    } finally {
      _busy = false;
    }
    if (_disposed) return;
    if (next.data != null) {
      _fetchedAt = _now();
    } else if (!isStale && next.problem != null && !next.problem!.canFix) {
      notifyListeners();
      return;
    }
    _set(next);
  }

  Future<WeatherResult> _load(bool force) async {
    final access = await _location.status();
    if (access != LocationAccess.granted) return WeatherResult.problem(_problemOf(access));
    final pointAt = _pointAt;
    var point = pointAt != null && _now().difference(pointAt) <= freshFor ? _point : null;
    if (point == null) {
      final failedAt = _locationFailedAt;
      if (!force && failedAt != null && _now().difference(failedAt) < locationRetry) {
        return const WeatherResult.problem(WeatherProblem.unavailable);
      }
      point = await _location.current();
      if (point == null) {
        _locationFailedAt = _now();
        return const WeatherResult.problem(WeatherProblem.unavailable);
      }
      _locationFailedAt = null;
      _point = point;
      _pointAt = _now();
    }
    try {
      return WeatherResult.data(await _api.weather(lat: point.lat, lon: point.lon));
    } on ApiFailure catch (failure) {
      debugPrint('ChronoWeather => $failure');
      final offline = failure.kind == FailureKind.noConnection || failure.kind == FailureKind.timeout;
      return WeatherResult.problem(offline ? WeatherProblem.offline : WeatherProblem.unavailable);
    } catch (error) {
      debugPrint('ChronoWeather => $error');
      return const WeatherResult.problem(WeatherProblem.unavailable);
    }
  }

  static WeatherProblem _problemOf(LocationAccess access) => switch (access) {
    LocationAccess.deniedForever => WeatherProblem.deniedForever,
    LocationAccess.serviceOff => WeatherProblem.serviceOff,
    LocationAccess.denied || LocationAccess.granted => WeatherProblem.denied,
  };

  void _set(WeatherResult value) {
    _result = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// °C a °F, para mostrar (doc 01, 9-Dic: se ve en °F y mph, como en la 2.3.1; se guarda en °C y km/h).
double fahrenheit(double celsius) => celsius * 9 / 5 + 32;

/// km/h a mph.
double milesPerHour(double kmh) => kmh / 1.609344;

/// El renglón del clima («72 °F · Nublado · viento 6 mph N · humedad 70 %»): el mismo en el cronómetro y en el visor en vivo.
String weatherLine(AppLocalizations l10n, Map<String, Object?> data) {
  String number(String key, [double Function(double)? convert]) => switch (data[key]) {
    final num value => (convert == null ? value : convert(value.toDouble())).round().toString(),
    _ => '—',
  };
  return l10n.chronoWeatherLine(
    number('temperature', fahrenheit),
    l10n.chronoWeatherCondition('${data['condition'] ?? ''}'),
    number('windSpeed', milesPerHour),
    l10n.chronoWindDirection('${data['windDirection'] ?? ''}'),
    number('humidity'),
  );
}
