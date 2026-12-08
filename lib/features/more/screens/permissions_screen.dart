import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/app_settings.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../l10n/app_localizations.dart';

// Los permisos del teléfono y para qué los usa la app (maqueta de Más, cuadro 9), la pantalla de eAuction 2.0
// (`permissions_screen.dart`): de solo lectura, con «Abrir ajustes del teléfono». Cada permiso se pide la primera vez que hace
// falta, nunca al arrancar (en la 2.3.1 eran interruptores que no se releían). Como eAuction, sin paquete de permisos: el estado
// real llega con el tramo que usa cada uno (la cámara, el micrófono y la ubicación, con el cronómetro; los avisos, con su tramo).
// Mientras, dicen «Se pide al usarlo».
class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    Widget state() => Text(l10n.permOnUse, style: AppText.label.copyWith(color: colors.muted));
    return AppFormPage(
      title: l10n.permissionsTitle,
      subtitle: l10n.permissionsSubtitle,
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        AppMenuGroup(
          children: [
            AppMenuRow(
              icon: Icons.notifications_none_rounded,
              label: l10n.permNotifications,
              subtitle: l10n.permNotificationsWhy,
              trailing: state(),
            ),
            AppMenuRow(
              icon: Icons.photo_camera_outlined,
              label: l10n.permCamera,
              subtitle: l10n.permCameraWhy,
              trailing: state(),
            ),
            AppMenuRow(
              icon: Icons.mic_none_rounded,
              label: l10n.permMicrophone,
              subtitle: l10n.permMicrophoneWhy,
              trailing: state(),
            ),
            AppMenuRow(
              icon: Icons.photo_library_outlined,
              label: l10n.permPhotos,
              subtitle: l10n.permPhotosWhy,
              trailing: state(),
            ),
            AppMenuRow(
              icon: Icons.place_outlined,
              label: l10n.permLocation,
              subtitle: l10n.permLocationWhy,
              trailing: state(),
            ),
            // Las alarmas exactas solo existen en Android (12 o más): en iOS la fila no aparece.
            if (Platform.isAndroid)
              AppMenuRow(
                icon: Icons.alarm_rounded,
                label: l10n.permAlarms,
                subtitle: l10n.permAlarmsWhy,
                trailing: state(),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        Text(l10n.permissionsHint, style: AppText.small.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.l),
        AppButton(
          label: l10n.permOpenSettings,
          icon: Icons.settings_outlined,
          variant: AppButtonVariant.outline,
          onPressed: () => ref.read(appSettingsProvider)(),
        ),
      ],
    );
  }
}
