import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity_controller.dart';
import '../../../core/storage/preferences.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../design/widgets/app_segmented.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_swatch.dart';
import '../../../design/widgets/app_switch.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../chronometer_preferences.dart';

// Las preferencias del cronómetro (maqueta de Más, cuadro 6): las 12 de la 2.3.1 (`cmp_preferences.dart`), en el estilo de
// eAuction. La superficie y el pelaje se eligen a la vista; cada color, en su hoja (nunca en combo); los sonidos y los botones,
// con interruptores. Local primero: cada cambio queda al instante en el teléfono y sube solo a la cuenta; sin red, sube al volver.
class ChronometerPreferencesScreen extends ConsumerWidget {
  const ChronometerPreferencesScreen({super.key});

  static String coatLabel(AppLocalizations l10n, UnassignedCoat coat) => switch (coat) {
    UnassignedCoat.unassigned => l10n.coatUnassigned,
    UnassignedCoat.black => l10n.coatBlack,
    UnassignedCoat.chestnut => l10n.coatChestnut,
    UnassignedCoat.brown => l10n.coatBrown,
    UnassignedCoat.grey => l10n.coatGrey,
    UnassignedCoat.white => l10n.coatWhite,
  };

  static Color coatColor(UnassignedCoat coat) => switch (coat) {
    UnassignedCoat.unassigned => AppChronometerPalette.coatUnassigned,
    UnassignedCoat.black => AppChronometerPalette.coatBlack,
    UnassignedCoat.chestnut => AppChronometerPalette.coatChestnut,
    UnassignedCoat.brown => AppChronometerPalette.coatBrown,
    UnassignedCoat.grey => AppChronometerPalette.coatGrey,
    UnassignedCoat.white => AppChronometerPalette.coatWhite,
  };

  static String colorLabel(AppLocalizations l10n, ChronometerColor which) => switch (which) {
    ChronometerColor.workout => l10n.prefWorkoutColor,
    ChronometerColor.lap => l10n.prefLapColor,
    ChronometerColor.partial => l10n.prefPartialColor,
    ChronometerColor.total => l10n.prefTotalColor,
    ChronometerColor.speed => l10n.prefSpeedColor,
  };

  // El color de una preferencia, en su hoja: las muestras a la vista, se aplica al tocarla.
  Future<void> _pickColor(BuildContext context, WidgetRef ref, ChronometerColor which) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(chronometerPreferencesProvider).colorOf(which);
    final picked = await showAppSheet<int>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: colorLabel(l10n, which),
        leading: const AppSheetIcon(Icons.palette_outlined),
        message: l10n.prefColorHint,
        children: [
          Wrap(
            spacing: AppSpace.m,
            runSpacing: AppSpace.m,
            children: [
              for (final color in AppChronometerPalette.options)
                Semantics(
                  button: true,
                  selected: color.toARGB32() == current,
                  label: '#${color.toARGB32().toRadixString(16).toUpperCase()}',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => Navigator.of(sheetContext).pop(color.toARGB32()),
                    child: AppSwatch(color: color, size: AppSize.swatchPick, selected: color.toARGB32() == current),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    await _apply(context, ref, ref.read(chronometerPreferencesProvider).withColor(which, picked));
  }

  // Todo cambio: al teléfono y a la cuenta, y lo confirma el aviso corto de abajo, como eAuction (`showAppToast`), en vez de un
  // mensaje fijo arriba que parpadeaba mientras subía (Luis, 8-Dic). Sin red o con el servidor caído, el aviso dice que quedó
  // en el teléfono y que sube al volver la conexión.
  static Future<void> _apply(BuildContext context, WidgetRef ref, ChronometerPreferences next) async {
    if (next == ref.read(chronometerPreferencesProvider)) return;
    final l10n = AppLocalizations.of(context);
    await ref.read(chronometerPreferencesProvider.notifier).change(next);
    if (!context.mounted) return;
    showAppToast(context, ref.read(connectivityProvider).isDown ? l10n.prefPending : l10n.prefSaved);
  }

  static String bigVideoLabel(AppLocalizations l10n, BigVideoUpload value) => switch (value) {
    BigVideoUpload.ask => l10n.prefBigVideoAsk,
    BigVideoUpload.always => l10n.prefBigVideoAlways,
    BigVideoUpload.wifiOnly => l10n.prefBigVideoWifi,
  };

  // Los videos grandes con datos móviles (doc 01, 9-Dic), en su hoja: solo de este teléfono, no sube a la cuenta.
  Future<void> _pickBigVideo(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<BigVideoUpload>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: l10n.prefBigVideo,
        leading: const AppSheetIcon(Icons.cloud_upload_outlined),
        message: l10n.prefBigVideoHint,
        children: [
          AppSegmented<BigVideoUpload>(
            options: [
              (BigVideoUpload.ask, Icons.help_outline_rounded, l10n.prefBigVideoAsk),
              (BigVideoUpload.always, Icons.signal_cellular_alt_rounded, l10n.prefBigVideoAlways),
              (BigVideoUpload.wifiOnly, Icons.wifi_rounded, l10n.prefBigVideoWifi),
            ],
            value: ref.read(bigVideoUploadProvider),
            onChanged: (value) => Navigator.of(sheetContext).pop(value),
          ),
        ],
      ),
    );
    if (picked == null || picked == ref.read(bigVideoUploadProvider) || !context.mounted) return;
    await ref.read(bigVideoUploadProvider.notifier).select(picked);
    if (context.mounted) showAppToast(context, l10n.prefSavedPhone);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(chronometerPreferencesProvider);
    void change(ChronometerPreferences next) => _apply(context, ref, next);

    Widget toggle(String label, bool value, ChronometerPreferences Function(bool) apply, {String? subtitle}) =>
        AppMenuRow(
          icon: Icons.music_note_outlined,
          label: label,
          subtitle: subtitle,
          // Todo el renglón responde, como `AppSwitchRow`.
          onTap: () => change(apply(!value)),
          trailing: AppSwitch(value: value, onChanged: (next) => change(apply(next))),
        );

    return AppFormPage(
      title: l10n.moreChronometer,
      subtitle: l10n.prefSubtitle,
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        AppMenuTitle(l10n.prefSurface),
        AppSegmented<WorkoutSurface>(
          options: [
            (WorkoutSurface.dirt, Icons.landscape_outlined, l10n.surfaceDirt),
            (WorkoutSurface.turf, Icons.grass_rounded, l10n.surfaceTurf),
            (WorkoutSurface.artificial, Icons.texture_rounded, l10n.surfaceArtificial),
          ],
          value: prefs.workoutSurface,
          onChanged: (surface) => change(prefs.copyWith(workoutSurface: surface)),
        ),
        const SizedBox(height: AppSpace.l),
        AppMenuTitle(l10n.prefUnassignedCoat),
        Wrap(
          spacing: AppSpace.s,
          runSpacing: AppSpace.s,
          children: [
            for (final coat in UnassignedCoat.values)
              AppChoiceChip(
                label: coatLabel(l10n, coat),
                selected: prefs.unassignedHorseColor == coat,
                leading: AppSwatch(color: coatColor(coat), size: AppSize.iconM),
                onTap: () => change(prefs.copyWith(unassignedHorseColor: coat)),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.l),
        AppMenuGroup(
          title: l10n.prefColors,
          children: [
            for (final which in ChronometerColor.values)
              AppMenuRow(
                icon: Icons.palette_outlined,
                label: colorLabel(l10n, which),
                trailing: AppSwatch(color: AppChronometerPalette.fromArgb(prefs.colorOf(which))),
                onTap: () => _pickColor(context, ref, which),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.l),
        AppMenuGroup(
          title: l10n.prefSounds,
          children: [
            toggle(l10n.prefFirstCall, prefs.isFirstCall, (value) => prefs.copyWith(isFirstCall: value)),
            toggle(l10n.prefPaddock, prefs.isPaddock, (value) => prefs.copyWith(isPaddock: value)),
            toggle(l10n.prefHorseRunning, prefs.isHorseRunning, (value) => prefs.copyWith(isHorseRunning: value)),
            toggle(l10n.prefSaveOnStop, prefs.isSaveOnStop, (value) => prefs.copyWith(isSaveOnStop: value)),
            toggle(
              l10n.prefVolumeButtons,
              prefs.useVolumeButtons,
              (value) => prefs.copyWith(useVolumeButtons: value),
              subtitle: l10n.prefVolumeButtonsHint,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.l),
        AppMenuGroup(
          title: l10n.prefVideos,
          children: [
            AppMenuRow(
              icon: Icons.cloud_upload_outlined,
              label: l10n.prefBigVideo,
              subtitle: l10n.prefBigVideoSubtitle,
              value: bigVideoLabel(l10n, ref.watch(bigVideoUploadProvider)),
              onTap: () => _pickBigVideo(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}
