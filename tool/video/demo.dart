import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:eworkout/core/session/biometrics.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/support/app_harness.dart';
import '../../test/support/fakes.dart';
import '../../test/support/horses_fixtures.dart';
import '../../test/support/workouts_fixtures.dart';

// El establo de demostración de los videos (Luis, 16-Dic): caballos, trabajos y agendados inventados alrededor de hoy, la cuenta
// «Equitime Demo» y la captura de cada cuadro. Nunca datos de gente real.

final shotsDir = Platform.environment['SHOTS'] ?? 'build/video_shots';

Future<void> loadVideoFonts() async {
  final poppins = FontLoader('Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    poppins.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
  }
  await poppins.load();
  const sdk = '.fvm/flutter_sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> file(String name) async => ByteData.sublistView(await File('$sdk/$name').readAsBytes());
  await (FontLoader('MaterialIcons')..addFont(file('MaterialIcons-Regular.otf'))).load();
  final roboto = FontLoader('Roboto');
  for (final name in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']) {
    roboto.addFont(file(name));
  }
  await roboto.load();
}

Map<String, Object?> demoUser() => {
  ...(authResultJson()['user']! as Map<String, Object?>),
  'firstName': 'Equitime',
  'lastName': 'Demo',
  'email': 'demo@equitime.com',
  'phoneNumber': '8888 0000',
};

String _ago(double days, {int hour = 6, int minute = 30}) {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day, hour, minute).subtract(Duration(hours: (days * 24).round()));
  return day.toIso8601String().substring(0, 19);
}

List<Map<String, Object?>> _laps(List<double> seconds) {
  var total = 0;
  return [
    for (final (index, value) in seconds.indexed)
      {
        'lap': index + 1,
        'timeMs': (value * 1000).round(),
        'totalMs': total += (value * 1000).round(),
        'speedMph': null,
      },
  ];
}

Map<String, Object?> _work(
  String id,
  String idHorse,
  double daysAgo, {
  List<double> laps = const [],
  String distance = '05 Furlongs',
  String surface = 'Dirt',
  String type = 'Breezing',
  String trainer = 'Ana Rojas',
  String comments = '',
  bool scheduled = false,
  bool mine = true,
  bool favorite = false,
  int hour = 6,
}) {
  final change = workoutChange(
    id: id,
    idHorse: idHorse,
    date: _ago(daysAgo, hour: hour),
    createdBy: mine ? 'user-1' : 'u2',
    isCalendar: scheduled ? 1 : 0,
    laps: _laps(laps),
  );
  final workout = change['workout']! as Map<String, Object?>;
  workout
    ..['distance'] = distance
    ..['surface'] = surface
    ..['workoutType'] = type
    ..['trainer'] = trainer
    ..['comments'] = comments
    ..['isVisibleComments'] = comments.isEmpty ? 0 : 1
    ..['createdByName'] = mine ? 'Equitime Demo' : 'Ana Rojas';
  (change['me']! as Map<String, Object?>)['isFavorite'] = favorite;
  return change;
}

// Seis caballos y sus trabajos: lo justo para que cada pantalla se vea viva.
List<Map<String, Object?>> demoStable() => [
  horseChange(id: 'h1', name: 'Luna Tormenta', gender: 'filly', accessType: 'Owner', isFavorite: true),
  horseChange(id: 'h2', name: 'Rayo del Bajío', gender: 'colt', color: 'Bay', accessType: 'Owner'),
  horseChange(id: 'h3', name: 'Sombra Negra', gender: 'gelding', color: 'Black', accessType: 'Trainer'),
  horseChange(id: 'h4', name: 'Chispa Dorada', gender: 'mare', color: 'Palomino', accessType: 'Owner', isNew: true),
  horseChange(id: 'h5', name: 'Viento Sur', gender: 'stallion', color: 'Gray', accessType: 'Guest'),
  horseChange(id: 'h6', name: 'Reina de Oro', gender: 'filly', color: 'Chestnut', accessType: 'Owner'),
  _work(
    'w1',
    'h1',
    1,
    laps: [12.4, 12.1, 11.9, 11.8, 12.0],
    comments: 'Muy suelta, terminó con fuerza.',
    favorite: true,
  ),
  _work('w2', 'h1', 8, laps: [12.9, 12.5, 12.3, 12.2, 12.4]),
  _work('w3', 'h1', 16, laps: [13.2, 12.8, 12.6, 12.5, 12.9], type: 'Handily'),
  _work('w4', 'h2', 2, laps: [12.7, 12.3, 12.2, 12.4], distance: '04 Furlongs', surface: 'Turf'),
  _work('w5', 'h2', 10, laps: [13.0, 12.6, 12.5, 12.7], distance: '04 Furlongs'),
  _work('w6', 'h3', 3, laps: [12.2, 11.9, 11.8, 11.9, 12.1, 12.4], distance: '06 Furlongs', mine: false),
  _work('w7', 'h4', 5, laps: [12.6, 12.4, 12.3], distance: '03 Furlongs', type: 'Gallop'),
  _work('w8', 'h6', 4, laps: [12.8, 12.4, 12.2, 12.3, 12.6]),
  _work('w9', 'h6', 12, laps: [13.1, 12.9, 12.6, 12.5, 12.8]),
  // Agendados: hoy, en unos días y la semana que viene.
  _work('s1', 'h2', 0, scheduled: true, hour: 7),
  _work('s2', 'h1', -2, scheduled: true),
  _work('s3', 'h4', -3, scheduled: true),
  _work('s4', 'h6', -6, scheduled: true),
];

// El teléfono de prueba con la sesión de la cuenta de demostración y el establo.
Future<TestPhone> demoPhone(
  WidgetTester tester, {
  String language = 'es',
  String initialLocation = '/',
  List<Object> extraOverrides = const [],
  bool signedIn = true,
  // Respuestas extra del API antes de arrancar (el en vivo, por ejemplo).
  void Function(TestPhone phone)? prepare,
}) async {
  final user = demoUser();
  final phone = TestPhone(
    secure: signedIn
        ? {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)}
        : null,
    biometric: BiometricKind.face,
  );
  phone.api.on('POST /auth/refresh', [
    FakeReply(200, {...authResultJson(), 'user': user}),
  ]);
  phone.api.on('GET /sync/changes', [FakeReply(200, changesPage(demoStable()))]);
  prepare?.call(phone);
  await phone.pump(
    tester,
    initialLocation: initialLocation,
    preferenceValues: {'ew2_onboarding': false, 'ew2_language': language},
    extraOverrides: extraOverrides.cast(),
  );
  await tester.pump(AppDuration.splashMinimum);
  await tester.pumpAndSettle();
  return phone;
}

// La captura de un video: los cuadros numerados en su carpeta y dónde toca la mano (en píxeles de la captura, × 3).
class Shooter {
  Shooter(this.tester, this.folder);

  final WidgetTester tester;
  final String folder;
  final Map<String, List<double>> taps = {};
  final Map<String, List<double>> marks = {};
  var _index = 0;

  Future<void> tap(String name, Finder finder) async {
    final center = tester.getCenter(finder.first);
    taps[name] = [center.dx * 3, center.dy * 3];
  }

  // Un punto de interés sin toque (el centro del acercamiento).
  Future<void> mark(String name, Finder finder) async {
    final center = tester.getCenter(finder.first);
    marks[name] = [center.dx * 3, center.dy * 3];
  }

  Future<void> shot(String name, {bool settle = true}) async {
    if (settle) await tester.pumpAndSettle();
    // Corriendo (el cronómetro), las imágenes ya están: precargarlas otra vez se queda esperando.
    if (settle) {
      await tester.runAsync(() async {
        for (final element in find.byType(Image).evaluate()) {
          await precacheImage((element.widget as Image).image, element);
        }
      });
    }
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
    await tester.runAsync(() async {
      final image = await captureImage(find.byType(MaterialApp).evaluate().first);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final out = File('$shotsDir/$folder/${(_index++).toString().padLeft(2, '0')}_$name.png');
      await out.create(recursive: true);
      await out.writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  Future<void> save() => tester.runAsync(
    () => File('$shotsDir/$folder/points.json').writeAsString(jsonEncode({'taps': taps, 'marks': marks})),
  );
}
