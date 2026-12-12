import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/session/session_controller.dart';
import 'notifications_api.dart';

// Los avisos sin leer, para el número de la fila «Notificaciones» y de la pestaña Más (tramo 3c; eAuction 2.0,
// `notifications_providers.dart`). Solo con sesión: al salir de la cuenta vuelve a null. Si falla (sin red), no hay número;
// mejor ninguno que uno falso. Se recuenta al volver la app al frente, al llegar un push y tras cada acción (360, «Resuelto por
// precedente» 1).
final unreadNotificationsProvider = FutureProvider<int?>((ref) async {
  final signedIn = ref.watch(sessionProvider.select((session) => session.isSignedIn));
  if (!signedIn) return null;
  try {
    return await ref.watch(notificationsApiProvider).unreadCount();
  } on Object catch (error) {
    debugPrint('unreadNotifications => $error');
    return null;
  }
});

/// «99+» a partir de 100, como la 2.3.1 y eAuction; sin número (null o 0), nada.
String? unreadBadgeText(int? unread) => unread == null || unread <= 0 ? null : (unread > 99 ? '99+' : '$unread');
