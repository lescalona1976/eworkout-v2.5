import 'package:flutter/material.dart';

import '../tokens.dart';

// El aviso corto de que algo salió bien («Perfil guardado»), el de eAuction 2.0 (`app_toast.dart`). Flota abajo, se va solo y
// reemplaza al anterior en vez de hacer cola. Con [long], se queda más y con un «OK» para cerrarlo: los avisos que explican algo
// (eAuction, Luis 15-Nov). Con [icon], otro ícono: el de error cuando algo no se pudo. Con [actionLabel] y [onAction], un botón
// que lleva a lo recién hecho: «Ver» el trabajo que guardó el cronómetro (maqueta del cronómetro, cuadro 6). Con [top], flota
// arriba, bajo la barra: el recordatorio con el cronómetro corriendo no tapa el reloj ni la franja de los gestos.
void showAppToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
  bool long = false,
  String? actionLabel,
  VoidCallback? onAction,
  bool top = false,
}) {
  final colors = context.colors;
  final media = MediaQuery.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: long ? AppDuration.toastLong : AppDuration.toast,
        // En Flutter 3.47 un aviso con botón se queda fijo si no se dice lo contrario, y taparía la barra de abajo.
        persist: false,
        margin: top
            ? EdgeInsets.fromLTRB(
                AppSpace.l,
                0,
                AppSpace.l,
                media.size.height - media.padding.top - AppSize.toastTopReach,
              )
            : null,
        action: actionLabel != null && onAction != null
            ? SnackBarAction(label: actionLabel, onPressed: onAction)
            : long
            ? SnackBarAction(label: MaterialLocalizations.of(context).okButtonLabel, onPressed: () {})
            : null,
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
