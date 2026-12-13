import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:eworkout/features/legacy/legacy_database.dart';
import 'package:eworkout/features/calendar/reminders/reminder_plan.dart';
import 'package:eworkout/features/calendar/reminders/reminder_scheduler.dart';
import 'package:eworkout/core/network/connectivity_controller.dart';
import 'package:eworkout/core/session/biometrics.dart';
import 'package:eworkout/core/session/device_identity.dart';
import 'package:eworkout/core/storage/legacy_v231.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/core/files/photo_library.dart';
import 'package:eworkout/features/audio/voice_recorder.dart';
import 'package:eworkout/features/chronometer/camera/chrono_camera.dart';
import 'package:eworkout/features/chronometer/camera/screen_recorder.dart';
import 'package:eworkout/features/chronometer/chrono_services.dart';
import 'package:eworkout/features/chronometer/chrono_weather.dart';
import 'package:eworkout/features/more/chronometer_preferences.dart';
import 'package:eworkout/features/notifications/push_service.dart';

// Dobles de prueba, los de eAuction (`test/helpers/fakes.dart`): el teléfono (almacenamiento, aparato, biometría) y el API, sin red
// ni plugins.

class FakeSecureStore implements SecureStore {
  FakeSecureStore([Map<String, String>? initial]) : values = {...?initial};

  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class FakeDeviceIdentity implements DeviceIdentity {
  static const profile = DeviceProfile(
    deviceId: 'device-test-1',
    platform: 'iOS',
    brand: 'Apple',
    model: 'iPhone 15',
    osVersion: 'iOS 18.1',
  );

  @override
  Future<DeviceProfile> load() async => profile;
}

class FakeBiometrics implements Biometrics {
  FakeBiometrics({this.available = BiometricKind.none, this.succeeds = true});

  BiometricKind available;
  bool succeeds;
  int prompts = 0;

  @override
  Future<BiometricKind> kind() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return succeeds;
  }
}

// La sonda de red de las pruebas: interfaz y `/health` a voluntad, sin plataforma.
class FakeNetworkProbe implements NetworkProbe {
  FakeNetworkProbe({this.interface = true, this.server = true, this.wifi = true});

  bool interface;
  bool server;
  bool wifi;
  final _wifiChanges = StreamController<bool>.broadcast();

  void setWifi(bool value) {
    wifi = value;
    _wifiChanges.add(value);
  }

  @override
  Future<bool> onWifi() async => wifi;

  @override
  Stream<bool> wifiChanges() => _wifiChanges.stream;
  int healthChecks = 0;
  final _changes = StreamController<bool>.broadcast();

  void setInterface(bool value) {
    interface = value;
    _changes.add(value);
  }

  @override
  Future<bool> hasInterface() async => interface;

  @override
  Stream<bool> interfaceChanges() => _changes.stream;

  @override
  Future<bool> serverResponds() async {
    healthChecks++;
    return server;
  }
}

// Una respuesta del API simulado.
class FakeReply {
  const FakeReply(this.status, this.body, {this.delay});

  final int status;
  final Object body;
  // Para ver la espera: la respuesta tarda esto (en el reloj de la prueba).
  final Duration? delay;

  static FakeReply error(int status, String code, {Object? details}) => FakeReply(status, {
    'error': {'code': code, 'message': 'test', 'details': ?details},
  });
}

// Responde según «VERBO /ruta». Cada ruta tiene su cola: la primera respuesta se usa primero y
// la última se repite.
class FakeApi implements HttpClientAdapter {
  final Map<String, List<FakeReply>> replies = {};
  final List<RequestOptions> requests = [];

  // Respuestas que dependen del cuerpo (los gráficos de Tendencias van todos a `POST /hips/charts`): mandan sobre la cola.
  final Map<String, FakeReply? Function(RequestOptions request)> handlers = {};

  // Las rutas con un id que nace en el teléfono (`PUT /live/:id`): se preguntan después de las exactas.
  FakeReply? Function(RequestOptions request)? fallback;

  void on(String route, List<FakeReply> queue) => replies[route] = [...queue];

  void handle(String route, FakeReply? Function(RequestOptions request) handler) => handlers[route] = handler;

  List<RequestOptions> matching(String pattern) =>
      requests.where((request) => RegExp(pattern).hasMatch('${request.method} ${request.path}')).toList();

  List<RequestOptions> calls(String route) =>
      requests.where((request) => '${request.method} ${request.path}' == route).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final route = '${options.method} ${options.path}';
    final queue = replies[route];
    final handled = handlers[route]?.call(options) ?? (queue == null ? fallback?.call(options) : null);
    if (handled == null && (queue == null || queue.isEmpty)) {
      throw DioException.connectionError(requestOptions: options, reason: 'Sin respuesta para $route');
    }
    final reply = handled ?? (queue!.length > 1 ? queue.removeAt(0) : queue.first);
    if (reply.delay case final delay?) await Future<void>.delayed(delay);
    // Un archivo (una imagen de S3): sus bytes tal cual.
    final body = reply.body;
    if (body is Uint8List) return ResponseBody.fromBytes(body, reply.status);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  Dio dio() =>
      Dio(BaseOptions(baseUrl: 'https://api.test/v2', contentType: Headers.jsonContentType))..httpClientAdapter = this;
}

Map<String, Object> authResultJson({String firstName = 'Luis', String refreshToken = 'refresh-token-0123456789'}) => {
  'token': 'access-token',
  'refreshToken': refreshToken,
  'expiresIn': 3600,
  'user': {
    'id': 'user-1',
    'firstName': firstName,
    'lastName': 'Escalona',
    'email': 'luis@ejemplo.com',
    'phoneNumber': '',
    'profileMedia': null,
    'emailVerified': 1,
    // Campos que el API manda y la app no usa: el parseo los ignora.
    'registerDate': '2026-01-01 00:00:00',
    'status': 1,
  },
};

// Lo que dejó la 2.3.1 en el teléfono.
class FakeLegacyReader implements LegacyReader {
  FakeLegacyReader([this.values = const {}, this.locked = false]);

  final Map<String, String> values;
  // El llavero no deja borrar.
  final bool locked;
  final List<String> deleted = [];

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<bool> delete(String key) async {
    if (!locked) deleted.add(key);
    return !locked;
  }
}

// Un teléfono donde nunca estuvo la 2.3.1.
class NoLegacySource implements LegacySource {
  const NoLegacySource();

  @override
  Future<bool> exists() async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// El micrófono de las pruebas: «graba» unos bytes en la ruta pedida y avisa lo que le hicieron.
class FakeVoiceRecorder implements VoiceRecorder {
  FakeVoiceRecorder({this.permission = true, this.broken = false});

  final bool permission;
  // Como sin su parte nativa (un hot restart tras agregar el paquete): todo lanza, también soltarla.
  final bool broken;
  String? path;
  bool stopped = false;
  bool cancelled = false;
  bool disposed = false;
  final interruptionsController = StreamController<void>.broadcast();

  @override
  Future<bool> hasPermission() async {
    if (broken) throw Exception('MissingPluginException');
    return permission;
  }

  @override
  Future<void> start(String path) async {
    this.path = path;
    File(path).writeAsBytesSync(List.filled(640, 3));
  }

  @override
  Future<String?> stop() async {
    stopped = true;
    return path;
  }

  @override
  Future<void> cancel() async {
    cancelled = true;
    final file = File(path ?? '');
    if (file.existsSync()) file.deleteSync();
  }

  @override
  Stream<double> levels() => Stream.value(0.5);

  @override
  Stream<void> interruptions() => interruptionsController.stream;

  @override
  Future<void> dispose() async {
    disposed = true;
    if (broken) throw Exception('MissingPluginException');
  }
}

// Los sonidos del cronómetro, anotados en vez de sonar (paso 4).
class FakeChronoSounds implements ChronoSounds {
  final List<String> calls = [];

  @override
  void started(ChronometerPreferences prefs) =>
      calls.add('started${prefs.isPaddock ? '+paddock' : ''}${prefs.isHorseRunning ? '+gallop' : ''}');

  @override
  void firstCall(ChronometerPreferences prefs) => calls.add(prefs.isFirstCall ? 'firstCall' : 'firstCall(off)');

  @override
  void lap(ChronometerPreferences prefs, {required bool more}) => calls.add(more ? 'lap' : 'lap(last)');

  @override
  void silence() => calls.add('silence');

  @override
  Future<void> dispose() async {}
}

// La pantalla encendida: solo se anota si quedó encendida. Cuenta quién la pide, como la de verdad.
class FakeScreenAwake implements ScreenAwake {
  int holders = 0;
  int changes = 0;

  bool get on => holders > 0;

  @override
  Future<void> enable() async {
    holders++;
    changes++;
  }

  @override
  Future<void> disable() async {
    if (holders > 0) holders--;
    changes++;
  }
}

// La ubicación del teléfono (clima, fase 2): por defecto, con permiso y en Keeneland. [onRequest] es lo que contesta el sistema
// cuando se pide el permiso.
class FakeChronoLocation implements ChronoLocation {
  LocationAccess access = LocationAccess.granted;
  LocationAccess onRequest = LocationAccess.granted;
  ({double lat, double lon})? point = (lat: 38.04573, lon: -84.60712);
  int requests = 0;

  /// Cuántas veces se pidió la ubicación (el freno tras un corte y el segundo plano, 360_UBICACION_CLIMA_20261211).
  int currentCalls = 0;

  @override
  Future<LocationAccess> status() async => access;

  @override
  Future<LocationAccess> request() async {
    requests++;
    if (access == LocationAccess.denied) access = onRequest;
    return access;
  }

  @override
  Future<({double lat, double lon})?> current() async {
    currentCalls++;
    return point;
  }
}

// El clima que devuelve `GET /weather`, con las 8 claves de `weatherData` (07-CLIMA): 24 °C y 9 km/h, que se ven 75 °F y 6 mph.
Map<String, Object?> weatherJson({double temperature = 24, String recordedAt = '2026-12-09T06:41:00'}) => {
  'temperature': temperature,
  'humidity': 70,
  'windSpeed': 9,
  'windDirection': 'NE',
  'condition': 'partlyCloudy',
  'visibility': 10,
  'pressure': 1015,
  'recordedAt': recordedAt,
};

// La cámara del cronómetro (fase 5): sin cámara de verdad. La foto es un JPEG mínimo en una carpeta temporal; se escribe
// sin esperar, porque el reloj de las pruebas es falso.
class FakeChronoCamera implements ChronoCamera {
  FakeChronoCamera({this.problem});

  ChronoCameraProblem? problem;
  bool opened = false;
  bool closed = false;
  int photos = 0;
  final Directory folder = Directory.systemTemp.createTempSync('eworkout_camera_');

  static const previewKey = ValueKey('fake-camera-preview');

  @override
  Future<void> open() async {
    if (problem case final problem?) throw ChronoCameraException(problem);
    opened = true;
  }

  @override
  double get minZoom => 1;

  @override
  double get maxZoom => 4;

  @override
  Future<void> setZoom(double level) async {}

  @override
  Future<String> takePicture() async {
    photos++;
    final file = File('${folder.path}/foto_$photos.jpg')
      ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xE0, 0, 16, 0x4A, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1, 0xFF, 0xD9]);
    return file.path;
  }

  @override
  Widget preview() => const SizedBox.expand(key: previewKey);

  @override
  Future<void> close() async => closed = true;
}

// Grabar la pantalla (fase 5): sin plugin. Detener deja un MP4 mínimo donde se pidió.
class FakeScreenRecorder implements ScreenRecorder {
  FakeScreenRecorder({this.problem});

  ScreenRecordProblem? problem;
  // El tamaño del video al detener (un archivo disperso: no ocupa disco). Por defecto, unos bytes.
  int? videoBytes;
  final List<({String folder, String name, bool audio, int width, int height})> starts = [];
  int stops = 0;

  bool get recording => starts.length > stops;

  @override
  Future<void> start({
    required String folder,
    required String name,
    required bool audio,
    required int width,
    required int height,
  }) async {
    if (problem case final problem?) throw ScreenRecordException(problem);
    starts.add((folder: folder, name: name, audio: audio, width: width, height: height));
  }

  @override
  Future<String> stop() async {
    final last = starts[stops++];
    final file = File('${last.folder}/${last.name}.mp4')
      ..writeAsBytesSync([
        0,
        0,
        0,
        24,
        0x66,
        0x74,
        0x79,
        0x70,
        0x6D,
        0x70,
        0x34,
        0x32,
        0,
        0,
        0,
        0,
        0x69,
        0x73,
        0x6F,
        0x6D,
      ]);
    if (videoBytes case final bytes?) {
      final raf = file.openSync(mode: FileMode.append);
      raf
        ..truncateSync(bytes)
        ..closeSync();
    }
    return file.path;
  }
}

// Las fotos del teléfono (gal): solo anota lo guardado.
class FakePhotoLibrary implements PhotoLibrary {
  bool works = true;
  final List<({String path, bool video})> saved = [];

  @override
  Future<bool> saveFile(String path, {required bool video}) async {
    if (!works) return false;
    saved.add((path: path, video: video));
    return true;
  }
}

// Los recordatorios del agendado (fase 6): lo programado vive en memoria; los permisos se fijan en la prueba.
class FakeReminderScheduler implements ReminderScheduler {
  final scheduled = <int, PlannedReminder>{};
  final cancelled = <int>[];
  ReminderAccess accessValue = ReminderAccess.unknown;
  bool grant = true;
  bool? exact;
  int requests = 0;
  int exactRequests = 0;
  void Function(String? payload)? onTap;
  String? launch;

  @override
  Future<void> init(void Function(String? payload) onTap) async => this.onTap = onTap;

  // El canal de la 2.5 (tramo 3b): cuántas veces se preparó, y con qué nombre.
  final channels = <String>[];

  @override
  Future<void> prepareChannel({required String name, required String hint}) async => channels.add(name);

  @override
  Future<String?> launchPayload() async => launch;

  @override
  Future<List<({int id, String? payload})>> pending() async => [
    for (final reminder in scheduled.values) (id: reminder.id, payload: reminder.payload),
  ];

  @override
  Future<void> schedule(PlannedReminder reminder, {required String channelName, required String channelHint}) async =>
      scheduled[reminder.id] = reminder;

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<ReminderAccess> access() async => accessValue;

  @override
  Future<bool> request() async {
    requests++;
    if (grant) accessValue = ReminderAccess.granted;
    return grant;
  }

  @override
  Future<bool?> canExact() async => exact;

  @override
  Future<void> requestExact() async => exactRequests++;
}

// El push sin Firebase (tramo 3b), como `FakePushService` de eAuction: la prueba manda avisos y revisa el registro.
class FakePushService implements PushService {
  PushPermission current = PushPermission.unknown;
  String fid = 'cAbCdEfGhIjKlMnOpQrStU';
  int registers = 0;
  PushMessage? launch;
  final refresh = StreamController<String>.broadcast();
  final foregroundMessages = StreamController<PushMessage>.broadcast();
  final openedMessages = StreamController<PushMessage>.broadcast();

  @override
  Future<PushPermission> permission() async => current;

  @override
  Future<void> register() async {
    registers++;
    scheduleMicrotask(() => refresh.add(fid));
  }

  @override
  Stream<String> get registrations => refresh.stream;

  @override
  Stream<PushMessage> get foreground => foregroundMessages.stream;

  @override
  Stream<PushMessage> get opened => openedMessages.stream;

  @override
  Future<PushMessage?> initialMessage() async => launch;
}
