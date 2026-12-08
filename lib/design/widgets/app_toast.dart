import 'package:flutter/material.dart';

import '../tokens.dart';

// El aviso corto de que algo salió bien («Perfil guardado»), el de eAuction 2.0 (`app_toast.dart`). Flota abajo, se va solo y
// reemplaza al anterior en vez de hacer cola. Con [long], se queda más y con un «OK» para cerrarlo: los avisos que explican algo
// (eAuction, Luis 15-Nov). Con [icon], otro ícono: el de error cuando algo no se pudo.
void showAppToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
  bool long = false,
}) {
  final colors = context.colors;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: long ? AppDuration.toastLong : AppDuration.toast,
        action: long ? SnackBarAction(label: MaterialLocalizations.of(context).okButtonLabel, onPressed: () {}) : null,
        content: Row(
          children: [
            Icon(icon, size: AppSize.iconSmall, color: colors.card),
            const SizedBox(width: AppSpace.s),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}
