import 'dart:io';

import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// El número rojo del ícono (Luis, 12-Dic): los avisos sin leer, el mismo de Más; sin avisos, sin número. Lo pone el push en iOS
// (`badge`, 08-AVISOS § 4) y aquí se corrige al abrir la app, al leer y al salir de la cuenta, como la 2.3.1 (`app_badge_plus`).
// Solo iOS: en Android el número sale de los avisos que siguen en la bandeja del sistema, y no se queda pegado.
class AppIconBadge {
  const AppIconBadge();

  Future<void> set(int count) async {
    if (!Platform.isIOS) return;
    try {
      await AppBadgePlus.updateBadge(count);
    } on Object catch (error) {
      debugPrint('AppIconBadge => $error');
    }
  }
}

final appIconBadgeProvider = Provider<AppIconBadge>((ref) => const AppIconBadge());
