import 'package:flutter_riverpod/flutter_riverpod.dart';

// Los avisos globales de eAuction: se muestran una sola vez, sobre toda la app, desde app/app.dart.
enum AppNotice {
  // 426 UPDATE_REQUIRED: no se puede cerrar.
  updateRequired,
  // 401 SESSION_KICKED: una vez, y a iniciar sesión. No reactiva la bienvenida.
  sessionKicked,
  // 401 ACCOUNT_DELETED: la cuenta se borró desde otro teléfono. Una vez, y a la bienvenida.
  accountDeleted,
}

class AppNoticeController extends Notifier<AppNotice?> {
  @override
  AppNotice? build() => null;

  void show(AppNotice notice) {
    // La actualización manda: si ya está a la vista, ningún otro aviso la tapa.
    if (state == AppNotice.updateRequired) return;
    state = notice;
  }

  void dismiss() => state = null;
}

final appNoticeProvider = NotifierProvider<AppNoticeController, AppNotice?>(AppNoticeController.new);
