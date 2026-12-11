import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/app_settings.dart';
import '../../../core/storage/preferences.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../l10n/app_localizations.dart';
import '../../calendar/reminders/reminder_scheduler.dart';
import '../../chronometer/chrono_weather.dart';

// Los permisos del teléfono y para qué los usa la app (maqueta de Más, cuadro 9), la pantalla de eAuction 2.0
// (`permissions_screen.dart`): de solo lectura, con «Abrir ajustes del teléfono». Cada permiso se pide la primera vez que hace
// falta, nunca al arrancar (en la 2.3.1 eran interruptores que no se releían). Como eAuction, sin paquete de permisos: el estado
// real llega con el tramo que usa cada uno (la cámara, el micrófono y la ubicación, con el cronómetro; los avisos y las alarmas,
// con los recordatorios del agendado, fase 6).
// Mientras, dicen «Se pide al usarlo». La ubicación ya dice su estado real (el clima del cronómetro, fase 2), como eAuction.
final locationAccessProvider = FutureProvider.autoDispose<LocationAccess>(
  (ref) => ref.read(chronoLocationProvider).status(),
);

// Los avisos y la hora exacta, con su estado real desde los recordatorios (fase 6, maqueta de los recordatorios, cuadro 6).
final reminderAccessProvider = FutureProvider.autoDispose<({ReminderAccess access, bool? exact})>((ref) async {
  final scheduler = ref.read(reminderSchedulerProvider);
  return (access: await scheduler.access(), exact: await scheduler.canExact());
});

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    Widget state([String? text, bool ok = false]) =>
        Text(text ?? l10n.permOnUse, style: AppText.label.copyWith(color: ok ? colors.primary : colors.muted));
    // Negado: para siempre, o una vez después de la hoja previa. Sin preguntar todavía (o con la ubicación apagada), «Se pide al
    // usarlo».
    final asked = ref.watch(preferencesProvider).locationAsked;
    final locationState = switch (ref.watch(locationAccessProvider).value) {
      LocationAccess.granted => state(l10n.permGranted, true),
      LocationAccess.deniedForever => state(l10n.permDenied),
      LocationAccess.denied when asked => state(l10n.permDenied),
      _ => state(),
    };
    // Sin preguntar todavía, «Se pide al usarlo»; preguntado y sin conceder, «Negado» (iOS no distingue los dos).
    final store = ref.watch(preferencesProvider);
    final reminders = ref.watch(reminderAccessProvider).value;
    final notificationsState = switch (reminders?.access) {
      ReminderAccess.granted => state(l10n.permGranted, true),
      ReminderAccess.denied || ReminderAccess.unknown when store.remindersAsked => state(l10n.permDenied),
      _ => state(),
    };
    final alarmsState = switch (reminders?.exact) {
      true => state(l10n.permGranted, true),
      false when store.exactAlarmAsked => state(l10n.permDenied),
      _ => state(),
    };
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
              trailing: notificationsState,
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
              trailing: locationState,
            ),
            // Las alarmas exactas solo existen en Android (12 o más): en iOS la fila no aparece.
            if (Platform.isAndroid)
              AppMenuRow(
                icon: Icons.alarm_rounded,
                label: l10n.permAlarms,
                subtitle: l10n.permAlarmsWhy,
                trailing: alarmsState,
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
