import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_button.dart';

// La hoja inferior única (CLAUDE.md: toda selección va en hoja, nunca en combo). La de eAuction 2.0.
Future<T?> showAppSheet<T>({required BuildContext context, required WidgetBuilder builder, bool isDismissible = true}) {
  final colors = context.colors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    // Sobre la pantalla entera: el velo cubre también la barra de abajo.
    useRootNavigator: true,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    useSafeArea: true,
    backgroundColor: colors.card,
    barrierColor: AppPalette.scrim,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: builder,
  );
}

// La hoja de confirmar: Cancelar con contorno y la acción a la derecha; si borra, en rojo. Devuelve true si se confirmó.
Future<bool> showAppConfirmSheet({
  required BuildContext context,
  required String title,
  String? message,
  required IconData icon,
  // Un ícono propio (los de Karelis) en lugar de [icon].
  Widget? leading,
  required String confirmLabel,
  required IconData confirmIcon,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final result = await showAppSheet<bool>(
    context: context,
    builder: (context) => AppSheetBody(
      title: title,
      message: message,
      leading: leading ?? AppSheetIcon(icon, destructive: destructive),
      footer: AppSheetActions(
        cancelLabel: cancelLabel,
        onCancel: () => Navigator.of(context).pop(false),
        confirmLabel: confirmLabel,
        confirmIcon: confirmIcon,
        onConfirm: () => Navigator.of(context).pop(true),
        destructive: destructive,
      ),
      children: const [],
    ),
  );
  return result ?? false;
}

// El cuerpo estándar de una hoja: el agarre, el título con su ícono, el texto y lo demás debajo. Con `footer`, las acciones
// quedan fijas abajo y solo corre lo de en medio (eAuction, 11 y 17-Nov). El teclado empuja el pie hacia arriba.
class AppSheetBody extends StatelessWidget {
  const AppSheetBody({
    super.key,
    required this.title,
    this.message,
    required this.leading,
    required this.children,
    this.footer,
  });

  final String title;
  final String? message;
  // Toda hoja lleva su ícono (eAuction, Luis 14-Nov): `AppSheetIcon`.
  final Widget leading;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, AppSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: AppSize.grabWidth,
                    height: AppSize.grabHeight,
                    decoration: BoxDecoration(color: colors.line, borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    leading,
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(title, style: AppText.title.copyWith(color: colors.ink)),
                          ),
                          if (message != null) ...[
                            const SizedBox(height: AppSpace.s),
                            Text(message!, style: AppText.small.copyWith(color: colors.muted)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, 0, AppSpace.l, AppSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: children,
              ),
            ),
          ),
          if (footer != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceLow,
                border: Border(
                  top: BorderSide(color: colors.line, width: AppSize.hairline),
                ),
              ),
              child: SafeArea(
                top: false,
                bottom: keyboard == 0,
                child: Padding(padding: const EdgeInsets.all(AppSpace.m), child: footer),
              ),
            )
          else
            SafeArea(top: false, bottom: keyboard == 0, child: const SizedBox.shrink()),
        ],
      ),
    );
  }
}

// Las acciones del pie de una hoja: Cancelar con contorno a la izquierda y la acción a la derecha. Con `destructive`, la acción
// va en rojo (Eliminar).
class AppSheetActions extends StatelessWidget {
  const AppSheetActions({
    super.key,
    required this.cancelLabel,
    required this.onCancel,
    required this.confirmLabel,
    required this.confirmIcon,
    required this.onConfirm,
    this.destructive = false,
    this.loading = false,
  });

  final String cancelLabel;
  final VoidCallback onCancel;
  final String confirmLabel;
  final IconData confirmIcon;
  final VoidCallback? onConfirm;
  final bool destructive;
  final bool loading;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: AppButton(
          label: cancelLabel,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: loading ? null : onCancel,
        ),
      ),
      const SizedBox(width: AppSpace.m),
      Expanded(
        child: AppButton(
          label: confirmLabel,
          icon: confirmIcon,
          variant: destructive ? AppButtonVariant.danger : AppButtonVariant.primary,
          loading: loading,
          onPressed: onConfirm,
        ),
      ),
    ],
  );
}

// El recuadro del ícono de la cabecera de una hoja: 44 × 44, fondo crema con el ícono principal; en rojo si la hoja borra.
class AppSheetIcon extends StatelessWidget {
  const AppSheetIcon(this.icon, {super.key, this.destructive = false});

  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: AppSize.iconTile,
      height: AppSize.iconTile,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: destructive ? colors.errorContainer : colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: Icon(icon, size: AppSize.iconTileGlyph, color: destructive ? colors.error : colors.onPrimaryContainer),
    );
  }
}
