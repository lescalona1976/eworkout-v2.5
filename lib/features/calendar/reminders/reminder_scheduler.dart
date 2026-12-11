import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_plan.dart';

// La única pieza que habla con el sistema para los recordatorios (fase 6, 360_RECORDATORIOS_20261210): programar, cancelar,
// leer los pendientes y los permisos. Las pruebas la cambian por un doble. Iniciar el plugin no pide nada: los permisos se piden
// con su hoja previa, cuando hacen falta (eAuction; Más → Permisos).

enum ReminderAccess { granted, denied, unknown }

abstract class ReminderScheduler {
  /// Prepara el plugin. [onTap] recibe el payload del aviso tocado con la app viva.
  Future<void> init(void Function(String? payload) onTap);

  /// Android: crea el canal de la 2.5 con `first_call` y borra los de la 2.3.1. Antes del primer aviso y del primer push.
  Future<void> prepareChannel({required String name, required String hint});

  /// El payload del aviso con el que se abrió la app, si se abrió así.
  Future<String?> launchPayload();

  Future<List<({int id, String? payload})>> pending();
  Future<void> schedule(PlannedReminder reminder, {required String channelName, required String channelHint});
  Future<void> cancel(int id);

  /// El permiso de avisos: concedido, negado, o sin preguntar (iOS) que el sistema no distingue de negado.
  Future<ReminderAccess> access();

  /// Pide el permiso del sistema; true si quedó concedido.
  Future<bool> request();

  /// Android 12 o más: si puede avisar a la hora exacta. Null donde no aplica (iOS y Android viejos).
  Future<bool?> canExact();

  /// Abre «Alarmas y recordatorios» de la app (Android 12 o más).
  Future<void> requestExact();
}

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) => LocalReminderScheduler());

class LocalReminderScheduler implements ReminderScheduler {
  // Un solo canal y un solo sonido para todo lo de Equitime en la 2.5: los recordatorios y el push del API 2.0 (`shared/push.ts`).
  static const channelId = reminderChannelId;
  static const _sound = 'first_call';

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  @override
  Future<void> init(void Function(String? payload) onTap) => _ready ??= () async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_horseleft'),
        // Nada se pide al arrancar.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
  }();

  @override
  Future<void> prepareChannel({required String name, required String hint}) async {
    final android = _android;
    if (android == null) return;
    // Crear un canal que ya existe solo le cambia el nombre y la descripción (el idioma).
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        channelId,
        name,
        description: hint,
        importance: Importance.high,
        sound: const RawResourceAndroidNotificationSound(_sound),
      ),
    );
    for (final legacy in legacyReminderChannels) {
      await android.deleteNotificationChannel(channelId: legacy);
    }
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<List<({int id, String? payload})>> pending() async => [
    for (final request in await _plugin.pendingNotificationRequests()) (id: request.id, payload: request.payload),
  ];

  @override
  Future<void> schedule(PlannedReminder reminder, {required String channelName, required String channelHint}) =>
      _plugin.zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelHint,
            importance: Importance.high,
            priority: Priority.high,
            sound: const RawResourceAndroidNotificationSound(_sound),
            styleInformation: BigTextStyleInformation(reminder.body),
          ),
          // Con la app abierta no sale el banner: va el aviso corto de la app (eAuction).
          iOS: const DarwinNotificationDetails(
            sound: '$_sound.caf',
            presentAlert: false,
            presentBanner: false,
            presentList: true,
            presentSound: false,
          ),
        ),
        androidScheduleMode: reminder.exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: reminder.payload,
      );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<ReminderAccess> access() async {
    if (Platform.isAndroid) {
      final enabled = await _android?.areNotificationsEnabled();
      return enabled == true ? ReminderAccess.granted : ReminderAccess.denied;
    }
    final options = await _ios?.checkPermissions();
    if (options == null) return ReminderAccess.unknown;
    return options.isEnabled ? ReminderAccess.granted : ReminderAccess.unknown;
  }

  @override
  Future<bool> request() async {
    if (Platform.isAndroid) return await _android?.requestNotificationsPermission() ?? false;
    return await _ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  @override
  Future<bool?> canExact() async {
    if (!Platform.isAndroid) return null;
    try {
      return await _android?.canScheduleExactNotifications();
    } on Object catch (error) {
      debugPrint('Reminders => canExact falló: $error');
      return null;
    }
  }

  @override
  Future<void> requestExact() async {
    await _android?.requestExactAlarmsPermission();
  }
}
