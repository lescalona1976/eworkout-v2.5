import 'dart:convert';

import 'package:eworkout/core/platform/app_settings.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/chronometer/chrono_weather.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// La fase 2 del cronómetro, el clima (maqueta del clima, entrega 1; doc 01, 9-Dic): el renglón y sus estados, la hoja previa
// de la ubicación, el clima del arranque en el trabajo guardado, reintentar hasta guardar y retomar con su clima.
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;
  // 24 °C y 9 km/h de `weatherJson`, como se ven.
  const line = '75 °F · parcialmente nublado · viento 6 mph NE · humedad 70 %';

  Future<TestPhone> open(
    WidgetTester tester, {
    void Function(TestPhone phone)? setUp,
    Map<String, Object> preferences = const {},
    List<Map<String, Object?>> horses = const [],
    Future<bool> Function()? settings,
  }) async {
    clock = FakeClock();
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [FakeReply(200, changesPage(horses))]);
    setUp?.call(phone);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, ...preferences},
      extraOverrides: [
        chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset)),
        if (settings != null) appSettingsProvider.overrideWithValue(settings),
      ],
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  Future<void> settle(WidgetTester tester, [int steps = 20]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  Future<void> tapBody(WidgetTester tester) async {
    await tester.tap(find.byType(LapsTable), warnIfMissed: false);
    await tester.pump();
  }

  Future<void> laps(WidgetTester tester, int count) async {
    await tapBody(tester);
    for (var i = 0; i < count; i++) {
      clock.advance(12000);
      await tapBody(tester);
    }
  }

  Future<void> stopAndSave(WidgetTester tester) async {
    clock.advance(12000);
    await tester.fling(find.byType(GestureStrip), const Offset(0, -400), 1500);
    await tester.pump();
    await tester.fling(find.byType(GestureStrip), const Offset(0, 400), 1500);
    await tester.pump();
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  }

  Future<List<Map<String, Object?>>> saved(WidgetTester tester, TestPhone phone) async => (await tester.runAsync(
    () async => [for (final row in await phone.database.select(phone.database.workoutTable).get()) row.toJson()],
  ))!;

  Map<String, Object?>? weatherOf(Map<String, Object?> row) {
    final raw = row['weatherData'] as String?;
    return raw == null ? null : jsonDecode(raw) as Map<String, Object?>;
  }

  testWidgets('con permiso: el renglón en °F y mph, y el punto sale redondeado a 2 decimales', (tester) async {
    final phone = await open(tester);
    expect(find.text(line), findsOneWidget);
    expect(find.text(l10n.locationAskTitle), findsNothing);
    final call = phone.api.calls('GET /weather').single;
    expect(call.queryParameters, {'lat': '38.05', 'lon': '-84.61'});
    expect(phone.preferences.locationAsked, isTrue);
  });

  testWidgets('la primera vez sin permiso: la hoja previa, y «Permitir ubicación» lo pide', (tester) async {
    final phone = await open(tester, setUp: (phone) => phone.location.access = LocationAccess.denied);
    expect(find.text(l10n.locationAskTitle), findsOneWidget);
    expect(phone.api.calls('GET /weather'), isEmpty);
    await tester.tap(find.text(l10n.locationAskAllow));
    await tester.pumpAndSettle();
    expect(phone.location.requests, 1);
    expect(find.text(line), findsOneWidget);
  });

  testWidgets('«Ahora no»: no vuelve a salir sola; tocar el renglón pide el permiso', (tester) async {
    final phone = await open(tester, setUp: (phone) => phone.location.access = LocationAccess.denied);
    await tester.tap(find.text(l10n.locationAskLater));
    await tester.pumpAndSettle();
    expect(phone.location.requests, 0);
    expect(find.text(l10n.chronoWeatherDenied), findsOneWidget);
    // Pasa el reintento: la hoja no vuelve.
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text(l10n.locationAskTitle), findsNothing);
    await tester.tap(find.text(l10n.chronoWeatherDenied));
    await tester.pumpAndSettle();
    expect(phone.location.requests, 1);
    expect(find.text(line), findsOneWidget);
  });

  testWidgets('la hoja previa sale una sola vez por teléfono', (tester) async {
    await open(
      tester,
      setUp: (phone) => phone.location.access = LocationAccess.denied,
      preferences: {'ew2_locationAsked': true},
    );
    expect(find.text(l10n.locationAskTitle), findsNothing);
    expect(find.text(l10n.chronoWeatherDenied), findsOneWidget);
  });

  testWidgets('negado para siempre: tocar abre los ajustes del teléfono', (tester) async {
    var opened = 0;
    final phone = await open(
      tester,
      setUp: (phone) => phone.location.access = LocationAccess.deniedForever,
      settings: () async {
        opened++;
        return true;
      },
    );
    expect(find.text(l10n.locationAskTitle), findsNothing);
    await tester.tap(find.text(l10n.chronoWeatherDenied));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(phone.location.requests, 0);
  });

  testWidgets('la ubicación apagada lo dice; al encenderla, el reintento trae el clima', (tester) async {
    final phone = await open(tester, setUp: (phone) => phone.location.access = LocationAccess.serviceOff);
    expect(find.text(l10n.chronoWeatherServiceOff), findsOneWidget);
    phone.location.access = LocationAccess.granted;
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text(line), findsOneWidget);
  });

  // 360_UBICACION_CLIMA_20261211: en el A34 la ubicación se cortaba cada 30 s, sin fin.
  testWidgets('tras un corte de la ubicación, el reintento no la vuelve a pedir antes de 5 minutos', (tester) async {
    final phone = await open(tester, setUp: (phone) => phone.location.point = null);
    expect(find.text(l10n.chronoWeatherUnavailable), findsOneWidget);
    final first = phone.location.currentCalls;
    expect(first, greaterThan(0));
    // Nueve vueltas del reloj de 30 s (4,5 min): ni una más.
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(seconds: 30));
    }
    await tester.pumpAndSettle();
    expect(phone.location.currentCalls, first);
    // Volver a la app no espera el freno; si ya contesta, llega el clima. Los 5 minutos exactos van en chrono_location_test
    // (aquí el reloj de ChronoWeather es el de verdad).
    phone.location.point = (lat: 38.04573, lon: -84.60712);
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(phone.location.currentCalls, first + 1);
    expect(find.text(line), findsOneWidget);
  });

  testWidgets('con la app en segundo plano no se busca el clima; al volver, sí', (tester) async {
    final phone = await open(
      tester,
      setUp: (phone) => phone.api.on('GET /weather', [FakeReply.error(503, 'WEATHER_UNAVAILABLE')]),
    );
    final before = phone.api.calls('GET /weather').length;
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(seconds: 31));
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(phone.api.calls('GET /weather'), hasLength(before));
    phone.api.on('GET /weather', [FakeReply(200, weatherJson())]);
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(phone.api.calls('GET /weather'), hasLength(before + 1));
    expect(find.text(line), findsOneWidget);
  });

  testWidgets('el servicio caído (503): «no disponible», sin tocar; sin red: «sin red»', (tester) async {
    final phone = await open(
      tester,
      setUp: (phone) => phone.api.on('GET /weather', [FakeReply.error(503, 'WEATHER_UNAVAILABLE')]),
    );
    expect(find.text(l10n.chronoWeatherUnavailable), findsOneWidget);
    // Sin respuesta, el API falso falla como sin red.
    phone.api.replies.remove('GET /weather');
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoWeatherOffline), findsOneWidget);
  });

  testWidgets('el trabajo guarda el clima del arranque, en °C y km/h, igual en cada caballo', (tester) async {
    final phone = await open(
      tester,
      horses: [
        horseChange(id: 'h1', name: 'Luna Tormenta'),
        horseChange(id: 'h2', name: 'Rayo del Bajío'),
      ],
    );
    await tester.tap(find.text(l10n.workoutNoHorse));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luna Tormenta'));
    await tester.pump();
    await tester.tap(find.text('Rayo del Bajío'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoHorsesDone(2)));
    await tester.pumpAndSettle();
    await laps(tester, 4);
    // Corriendo, el clima del arranque y la hora en que se tomó.
    expect(find.text(line), findsOneWidget);
    expect(find.textContaining('6:41'), findsOneWidget);
    // Lo que llegue después ya no cambia el del trabajo.
    phone.api.on('GET /weather', [FakeReply(200, weatherJson(temperature: 30))]);
    await stopAndSave(tester);
    final rows = await saved(tester, phone);
    expect(rows, hasLength(2));
    for (final row in rows) {
      expect(weatherOf(row), weatherJson());
    }
  });

  testWidgets('sin clima al arrancar: se reintenta y el primero que llega es el del trabajo', (tester) async {
    final phone = await open(
      tester,
      setUp: (phone) => phone.api.on('GET /weather', [FakeReply.error(503, 'WEATHER_UNAVAILABLE')]),
    );
    await laps(tester, 4);
    expect(phone.preferences.chronoDraftJson('user-1'), isNot(contains('weather')));
    phone.api.on('GET /weather', [FakeReply(200, weatherJson())]);
    await tester.pump(const Duration(seconds: 31));
    await settle(tester, 5);
    expect(find.text(line), findsOneWidget);
    // El borrador ya lo lleva, por si la app se cierra.
    expect(jsonDecode(phone.preferences.chronoDraftJson('user-1')!)['weather'], weatherJson());
    await stopAndSave(tester);
    expect(weatherOf((await saved(tester, phone)).single), weatherJson());
  });

  testWidgets('sin clima hasta guardar: el trabajo se guarda igual, sin clima', (tester) async {
    final phone = await open(
      tester,
      setUp: (phone) => phone.api.on('GET /weather', [FakeReply.error(503, 'WEATHER_UNAVAILABLE')]),
    );
    await laps(tester, 4);
    await stopAndSave(tester);
    expect(weatherOf((await saved(tester, phone)).single), isNull);
  });

  testWidgets('retomar conserva el clima del borrador', (tester) async {
    final draft = jsonEncode({
      'snapshot': {
        'start': '05 Furlongs',
        'startedAt': DateTime.now().subtract(const Duration(minutes: 30)).toUtc().toIso8601String(),
        'totalsMs': [12000, 24000, 36000, 48000, 60000],
        'stoppedMs': null,
      },
      'horses': <String>[],
      'surface': 'Dirt',
      'raceColor': 4278190080,
      'owner': 'user-1',
      'weather': weatherJson(temperature: 10),
    });
    final phone = await open(tester, preferences: {'ew2_chronoDraft_user-1': draft});
    await settle(tester, 5);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoResumeSave(5)));
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(weatherOf((await saved(tester, phone)).single), weatherJson(temperature: 10));
  });

  test('las unidades: °C a °F y km/h a mph', () {
    expect(fahrenheit(24), closeTo(75.2, 0.01));
    expect(fahrenheit(0), 32);
    expect(milesPerHour(9), closeTo(5.59, 0.01));
  });
}
