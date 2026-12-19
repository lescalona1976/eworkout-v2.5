import 'dart:async';

import 'package:eworkout/features/chronometer/chrono_weather.dart';
import 'package:eworkout/features/workouts/workouts_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

import '../../support/fakes.dart';

// Cómo se busca el punto del clima (360_UBICACION_CLIMA_20261211; Luis, 11-Dic; 16-Dic): la última conocida de hasta 2 horas
// al instante, y si tiene más de 10 minutos, la de ahora por detrás; sin ninguna, se espera la de ahora con precisión media.
void main() {
  final now = DateTime.utc(2026, 12, 11, 14);
  late _FakeGeolocator geo;
  late DeviceChronoLocation location;

  Position at(Duration age, {double lat = 9.93, double lon = -84.08}) => Position(
    latitude: lat,
    longitude: lon,
    timestamp: now.subtract(age),
    accuracy: 1000,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  setUp(() {
    geo = _FakeGeolocator();
    GeolocatorPlatform.instance = geo;
    location = DeviceChronoLocation(now: () => now);
  });

  test('la última conocida reciente se usa al instante, sin encender la ubicación', () async {
    geo.last = at(const Duration(minutes: 4));
    expect(await location.current(), (lat: 9.93, lon: -84.08));
    expect(geo.currentCalls, 0);
  });

  test('sin ninguna conocida de hasta 2 horas, se espera la de ahora con precisión media y 15 s', () async {
    geo.last = at(const Duration(hours: 3));
    geo.current = () async => at(Duration.zero, lat: 10.01, lon: -84.2);
    expect(await location.current(), (lat: 10.01, lon: -84.2));
    expect(geo.currentCalls, 1);
    expect(geo.settings?.accuracy, LocationAccuracy.medium);
    expect(geo.settings?.timeLimit, const Duration(seconds: 15));
  });

  test('una conocida de 13 minutos se usa al instante y la de ahora se busca por detrás (Luis, 16-Dic)', () async {
    geo.last = at(const Duration(minutes: 13));
    final pending = Completer<Position>();
    geo.current = () => pending.future;
    expect(await location.current(), (lat: 9.93, lon: -84.08));
    expect(geo.currentCalls, 1);
    // La que llega por detrás sirve para la próxima vez, aunque el sistema no ponga al día su última conocida.
    pending.complete(at(Duration.zero, lat: 10.01, lon: -84.2));
    await Future<void>.delayed(Duration.zero);
    expect(await location.current(), (lat: 10.01, lon: -84.2));
    expect(geo.currentCalls, 1);
  });

  test('una sola búsqueda a la vez: mientras va la de detrás no se enciende otra', () async {
    geo.last = at(const Duration(minutes: 40));
    final pending = Completer<Position>();
    geo.current = () => pending.future;
    await location.current();
    await location.current();
    expect(geo.currentCalls, 1);
    pending.completeError(TimeoutException('sin ubicación', const Duration(seconds: 15)));
    await Future<void>.delayed(Duration.zero);
    // Si se cortó, la próxima vez se vuelve a buscar, y mientras tanto sigue sirviendo la conocida.
    expect(await location.current(), (lat: 9.93, lon: -84.08));
    expect(geo.currentCalls, 2);
  });

  test('si la de detrás se corta, la conocida de hasta 2 horas ya se había entregado', () async {
    geo.last = at(const Duration(minutes: 110));
    geo.current = () async => throw TimeoutException('sin ubicación', const Duration(seconds: 15));
    expect(await location.current(), (lat: 9.93, lon: -84.08));
    await Future<void>.delayed(Duration.zero);
  });

  test(
    'si la búsqueda falla en el acto, no queda trabada: la siguiente vuelve a buscar (traspaso de eAuction, 18-Dic)',
    () async {
      geo.throwsAtOnce = true;
      expect(await location.current(), isNull);
      geo.throwsAtOnce = false;
      geo.current = () async => at(Duration.zero, lat: 10.01, lon: -84.2);
      expect(await location.current(), (lat: 10.01, lon: -84.2));
      expect(geo.currentCalls, 2);
    },
  );

  test('si se corta y la última conocida es más vieja, o no la hay: sin punto', () async {
    geo.current = () async => throw TimeoutException('sin ubicación', const Duration(seconds: 15));
    geo.last = at(const Duration(hours: 3));
    expect(await location.current(), isNull);
    geo.last = null;
    expect(await location.current(), isNull);
  });

  test('si la última conocida falla, se pide la de ahora igual', () async {
    geo.lastFails = true;
    geo.current = () async => at(Duration.zero);
    expect(await location.current(), (lat: 9.93, lon: -84.08));
    expect(geo.currentCalls, 1);
  });

  group('el freno tras un corte', () {
    late DateTime clock;
    late FakeChronoLocation fake;
    late ChronoWeather weather;

    setUp(() {
      clock = now;
      fake = FakeChronoLocation()..point = null;
      weather = ChronoWeather(fake, _WeatherApi(), now: () => clock);
    });

    tearDown(() => weather.dispose());

    test('el reintento de rutina no pide la ubicación antes de 5 minutos; después, sí', () async {
      await weather.refresh();
      expect(fake.currentCalls, 1);
      expect(weather.result?.problem, WeatherProblem.unavailable);
      clock = clock.add(const Duration(minutes: 4, seconds: 59));
      await weather.refresh();
      expect(fake.currentCalls, 1);
      expect(weather.result?.problem, WeatherProblem.unavailable);
      clock = clock.add(const Duration(seconds: 1));
      fake.point = (lat: 9.93, lon: -84.08);
      await weather.refresh();
      expect(fake.currentCalls, 2);
      expect(weather.result?.data, isNotNull);
    });

    test('lo que pide el usuario o la pantalla (force) no espera el freno', () async {
      await weather.refresh();
      clock = clock.add(const Duration(seconds: 30));
      await weather.refresh(force: true);
      expect(fake.currentCalls, 2);
    });

    test('el punto que sí llegó no vuelve a pedirse por 10 minutos, aunque el API falle', () async {
      fake.point = (lat: 9.93, lon: -84.08);
      final api = _WeatherApi(fails: true);
      final failing = ChronoWeather(fake, api, now: () => clock);
      await failing.refresh();
      clock = clock.add(const Duration(minutes: 1));
      await failing.refresh();
      expect(fake.currentCalls, 1);
      expect(api.calls, 2);
      failing.dispose();
    });
  });
}

// Solo el clima; lo demás de WorkoutsApi no se usa aquí.
class _WeatherApi implements WorkoutsApi {
  _WeatherApi({this.fails = false});

  final bool fails;
  int calls = 0;

  @override
  Future<Map<String, Object?>> weather({required double lat, required double lon}) async {
    calls++;
    if (fails) throw StateError('503');
    return weatherJson();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGeolocator extends GeolocatorPlatform {
  Position? last;
  bool lastFails = false;
  // Falla en el acto, sin devolver un Future.
  bool throwsAtOnce = false;
  Future<Position> Function() current = () async => throw TimeoutException('sin ubicación');
  int currentCalls = 0;
  LocationSettings? settings;

  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) async {
    if (lastFails) throw const PermissionDeniedException('sin permiso');
    return last;
  }

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    currentCalls++;
    settings = locationSettings;
    if (throwsAtOnce) throw const LocationServiceDisabledException();
    return current();
  }
}
