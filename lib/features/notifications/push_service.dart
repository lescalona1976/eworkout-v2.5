import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// El push del servidor (fase 6, tramo 3b; 360_PUSH_20261211, Luis 11-Dic), con Firebase Cloud Messaging y el proyecto de la
// 2.3.1 (`eworkout-push-notifications`). La forma es la de eAuction 2.0 (decisión 46): el FID, la hoja una vez y el aviso corto
// con la app abierta. Detrás de esta interfaz: las pruebas la cambian por una simulada, porque Firebase es nativo.

enum PushPermission { unknown, granted, denied }

/// Los avisos que manda el API (`workouts.notices.ts`, igual que el API 1): `typeElement` en `data`.
abstract final class PushType {
  static const scheduled = 'schedule_workout';
  static const executed = 'new_workout';
}

/// Lo que trae un aviso del API en `data` (todo en texto), más el título y el cuerpo del sistema (en inglés, del API).
class PushMessage {
  const PushMessage({
    required this.type,
    required this.workoutId,
    required this.idHorse,
    required this.horseName,
    required this.byName,
    required this.date,
    this.title,
    this.body,
  });

  factory PushMessage.fromData(Map<String, Object?> data, {String? title, String? body}) {
    String text(String key) => '${data[key] ?? ''}'.trim();
    final type = text('typeElement');
    final scheduled = type == PushType.scheduled;
    // «Unassigned» es el nombre del API para el trabajo sin caballo: no se muestra.
    final horse = text('horseName');
    return PushMessage(
      type: type,
      workoutId: text('workoutId'),
      idHorse: text('idHorse'),
      horseName: horse == 'Unassigned' ? '' : horse,
      byName: text(scheduled ? 'scheduledByName' : 'executedByName'),
      // La hora del lugar del trabajo («2026-12-12 06:30:00»), como la guarda la base.
      date: DateTime.tryParse(text(scheduled ? 'scheduledDate' : 'executedDate').replaceFirst(' ', 'T')),
      title: title,
      body: body,
    );
  }

  factory PushMessage.fromRemote(RemoteMessage message) =>
      PushMessage.fromData(message.data, title: message.notification?.title, body: message.notification?.body);

  final String type;
  final String workoutId;
  final String idHorse;
  final String horseName;
  final String byName;
  final DateTime? date;
  final String? title;
  final String? body;

  /// Un aviso de un trabajo que la app sabe abrir; los demás (el panel, el en vivo hasta la fase 7) solo abren la app.
  bool get known => (type == PushType.scheduled || type == PushType.executed) && workoutId.isNotEmpty;
}

abstract class PushService {
  Future<PushPermission> permission();

  /// Registra la instalación en FCM; el FID llega por [registrations].
  Future<void> register();

  /// El FID de esta instalación: al terminar cada [register] y cada vez que cambie.
  Stream<String> get registrations;

  /// Da de baja el token clásico que dejó la 2.3.1 en este teléfono, para que el API no le mande cada aviso dos veces (hallazgo
  /// 3). True si quedó hecho.
  Future<bool> dropLegacyToken();

  /// Con la app abierta.
  Stream<PushMessage> get foreground;

  /// Tocado con la app en segundo plano.
  Stream<PushMessage> get opened;

  /// Tocado con la app cerrada: el que la abrió.
  Future<PushMessage?> initialMessage();
}

class FirebasePushService implements PushService {
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  static PushPermission _of(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.unknown,
  };

  @override
  Future<PushPermission> permission() async => _of((await _messaging.getNotificationSettings()).authorizationStatus);

  // Como eAuction: `register()` y `onRegistered` entregan el FID; Firebase pide no mezclarlos con `getToken`/`onTokenRefresh`.
  // En iOS, `register()` falla con `invalid-request` si el token de Apple todavía no llegó (eAuction, 17-Nov): se espera hasta
  // [_apnsWait]. El registro por FID exige las dos claves: `FirebaseMessagingInstallationIdEnabled` (Info.plist) y
  // `firebase_messaging_installation_id_enabled` (AndroidManifest).
  @override
  Future<void> register() async {
    try {
      // La 2.3.1 dejó encendidos en el iPhone el banner, la insignia y el sonido con la app abierta, y Firebase los guarda en el
      // teléfono (hallazgo 1): con la app abierta va solo el aviso corto, también al venir de la 2.3.1.
      // El propio paquete lo advierte: lo que se puso en true queda guardado hasta que se apaga a propósito.
      await _messaging.setForegroundNotificationPresentationOptions(alert: false, badge: false, sound: false);
      if (defaultTargetPlatform == TargetPlatform.iOS && !await _apnsReady()) {
        debugPrint('PushService.register => sin el token de Apple todavía; se intentará en la próxima entrada');
        return;
      }
      await _messaging.register();
    } on Object catch (error) {
      // Sin red: se intentará en la próxima entrada.
      debugPrint('PushService.register => $error');
    }
  }

  static const _apnsWait = Duration(seconds: 10);
  static const _apnsPoll = Duration(milliseconds: 500);

  Future<bool> _apnsReady() async {
    final until = DateTime.now().add(_apnsWait);
    while (true) {
      if (await _messaging.getAPNSToken() != null) return true;
      if (DateTime.now().isAfter(until)) return false;
      await Future<void>.delayed(_apnsPoll);
    }
  }

  @override
  Stream<String> get registrations => _messaging.onRegistered;

  // El token clásico de la 2.3.1 sigue vivo al actualizar (no se reinstala) y sigue en `usertoken`. `deleteToken` es la única
  // forma de invalidarlo; está obsoleto en la 17 a favor de `unregister`, que en cambio daría de baja el FID.
  @override
  Future<bool> dropLegacyToken() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS && !await _apnsReady()) return false;
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
      return true;
    } on Object catch (error) {
      debugPrint('PushService.dropLegacyToken => $error');
      return false;
    }
  }

  @override
  Stream<PushMessage> get foreground => FirebaseMessaging.onMessage.map(PushMessage.fromRemote);

  @override
  Stream<PushMessage> get opened => FirebaseMessaging.onMessageOpenedApp.map(PushMessage.fromRemote);

  @override
  Future<PushMessage?> initialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : PushMessage.fromRemote(message);
  }
}

final pushServiceProvider = Provider<PushService>((ref) => FirebasePushService());

/// Con la app cerrada o en segundo plano, el sistema muestra el aviso solo, con su canal y su sonido: aquí no se pinta otro (la
/// 2.3.1 pintaba uno más). Va fuera de toda clase y con su `pragma`, como pide Firebase.
@pragma('vm:entry-point')
Future<void> pushBackgroundHandler(RemoteMessage message) async {
  debugPrint('PushService.background => ${message.messageId}');
}
