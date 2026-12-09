import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sync/outbox.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_async_view.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../horse_labels.dart';
import '../horse_models.dart';
import '../horses_providers.dart';
import '../horses_repository.dart';
import '../../workouts/workouts_repository.dart';

// «Por subir» (NUEVO; 360, 5.5; maqueta, entrega 1, cuadro 12): lo que espera la red y lo que el servidor rechazó, con su motivo
// traducido por `code`. Nada se borra solo: «Reintentar ahora» lo manda de nuevo y «Descartar» (solo en la cuarentena) renuncia
// al cambio, que vuelve con la copia de la nube. Precedente: la marca «Sin subir» de eAuction.
class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  static String kindOf(AppLocalizations l10n, PendingChange change) => switch ((change.row.entity, change.row.op)) {
    (OutboxEntity.horse, _) when change.horseVersion == 0 => l10n.pendingNewHorse,
    (OutboxEntity.horse, _) => l10n.pendingEdit,
    (OutboxEntity.access, OutboxOp.delete) => l10n.pendingRemove,
    (WorkoutEntity.workout, OutboxOp.delete) => l10n.pendingWorkoutDelete,
    (WorkoutEntity.workout, _) when (change.workout?.version ?? 0) == 0 => l10n.pendingNewWorkout,
    (WorkoutEntity.workout, _) => l10n.pendingWorkoutEdit,
    (WorkoutEntity.comment, _) => l10n.pendingComment,
    _ => l10n.pendingMark,
  };

  // El nombre de la fila: el caballo; en un trabajo, su caballo (o «Sin caballo») y su fecha.
  static String titleOf(BuildContext context, AppLocalizations l10n, PendingChange change) {
    final workout = change.workout;
    if (!WorkoutEntity.all.contains(change.row.entity) || workout == null) return horseName(l10n, change.horseName);
    final name = workout.idHorse == null ? l10n.workoutNoHorse : horseName(l10n, change.horseName);
    final date = DateTime.tryParse(workout.date);
    return date == null ? name : '$name · ${dateTime(context, date)}';
  }

  Future<void> _discard(BuildContext context, WidgetRef ref, PendingChange change) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmSheet(
      context: context,
      title: l10n.pendingDiscardTitle,
      message: l10n.pendingDiscardMessage,
      icon: Icons.undo_rounded,
      confirmLabel: l10n.pendingDiscard,
      confirmIcon: Icons.undo_rounded,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(syncEngineProvider).discard(change.row);
    ref.read(syncControllerProvider.notifier).kick();
    if (context.mounted) showAppToast(context, l10n.pendingDiscarded);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final changes = ref.watch(pendingChangesProvider);
    final running = ref.watch(syncControllerProvider).running;
    final list = changes.value ?? const <PendingChange>[];
    return AppFormPage(
      title: l10n.pendingTitle,
      subtitle: l10n.pendingSubtitle,
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        if (!changes.hasValue)
          const Center(child: AppSpinner())
        else if (list.isEmpty)
          AppStateMessage(icon: Icons.cloud_done_outlined, title: l10n.pendingEmpty)
        else ...[
          for (final change in list) ...[
            _PendingTile(
              change: change,
              kind: kindOf(l10n, change),
              title: titleOf(context, l10n, change),
              onDiscard: change.quarantined ? () => _discard(context, ref, change) : null,
            ),
            const SizedBox(height: AppSpace.s),
          ],
          const SizedBox(height: AppSpace.m),
          AppButton(
            label: l10n.pendingRetry,
            icon: Icons.refresh_rounded,
            loading: running,
            onPressed: () {
              showAppToast(context, l10n.pendingRetried, icon: Icons.cloud_upload_outlined);
              ref.read(syncControllerProvider.notifier).retryAll();
            },
          ),
          const SizedBox(height: AppSpace.s),
          Text(l10n.pendingSubtitle, style: AppText.small.copyWith(color: colors.muted)),
        ],
      ],
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile({required this.change, required this.kind, required this.title, this.onDiscard});

  final PendingChange change;
  final String kind;
  final String title;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final quarantined = change.quarantined;
    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: quarantined ? colors.error : colors.line),
      ),
      child: Row(
        children: [
          Icon(
            quarantined ? Icons.error_outline_rounded : Icons.cloud_upload_outlined,
            color: quarantined ? colors.error : colors.primary,
            size: AppSize.iconXl,
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.link.copyWith(color: colors.ink)),
                Text(
                  '$kind · ${dateTime(context, change.row.createdAt)}',
                  style: AppText.small.copyWith(color: colors.muted),
                ),
                Text(
                  quarantined ? syncReason(l10n, change.row.lastCode) : l10n.pendingWaiting,
                  style: AppText.small.copyWith(color: quarantined ? colors.error : colors.muted),
                ),
              ],
            ),
          ),
          if (onDiscard != null) ...[
            const SizedBox(width: AppSpace.s),
            AppButton(
              label: l10n.pendingDiscard,
              icon: Icons.undo_rounded,
              variant: AppButtonVariant.dangerOutline,
              size: AppButtonSize.compact,
              expand: false,
              onPressed: onDiscard,
            ),
          ],
        ],
      ),
    );
  }
}
