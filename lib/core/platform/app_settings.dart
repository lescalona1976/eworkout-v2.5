import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

// Abrir los ajustes de la app en el teléfono, para dar un permiso que se negó: el de eAuction 2.0 (`app_settings.dart`). Sin
// paquete aparte: en iOS, la dirección `app-settings:` del sistema; en Android, un canal propio en `MainActivity`
// (`ACTION_APPLICATION_DETAILS_SETTINGS`).
Future<bool> openSystemAppSettings() async {
  try {
    if (Platform.isIOS) return await launchUrl(Uri.parse('app-settings:'));
    return await const MethodChannel('eworkout/settings').invokeMethod<bool>('openAppSettings') ?? false;
  } catch (error) {
    debugPrint('openSystemAppSettings => $error');
    return false;
  }
}

final appSettingsProvider = Provider<Future<bool> Function()>((ref) => openSystemAppSettings);
