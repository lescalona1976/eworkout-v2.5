import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_text_fit.dart';
import '../../../design/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../horse_actions.dart';
import '../horse_labels.dart';
import '../../workouts/workout_labels.dart';
import '../../workouts/workout_models.dart';
import '../../workouts/workouts_providers.dart';
import '../horse_models.dart';
import 'horse_widgets.dart';

// La tarjeta del caballo (360, 4.2; maqueta, entrega 2): la foto o las iniciales, el nombre con «Nuevo» y «Por subir», el
// pedigrí, los datos traducidos, el acceso, la estrella y «⋯»; abajo, los accesos directos que el nivel permite. Tocarla abre
// la ficha al instante. El bloqueado solo ve «Bloqueado desde» y puede quitarlo de su lista.
class HorseCard extends ConsumerWidget {
  const HorseCard({super.key, required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final level = item.level;
    final blocked = level == AccessLevel.blocked;
    // Con la letra grande del teléfono, los renglones que pida: nada se corta.
    final large = hasLargeText(context);
    final pedigreeText = blocked ? null : pedigree(l10n, item.horse.sire, item.horse.dame);
    final shortcuts = cardShortcuts(level);
    final offline = ref.watch(connectivityProvider).isDown;
    final last = ref.watch(lastWorkoutByHorseProvider.select((map) => map[item.id]));

    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: blocked ? null : () => context.push(AppRoutes.horseDetail(item.id)),
        child: Container(
          padding: const EdgeInsets.all(AppSpace.m),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: colors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HorseAvatar(item: item),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppWordText(
                          horseName(l10n, item.name),
                          maxLines: large ? null : 2,
                          style: AppText.title.copyWith(color: colors.ink),
                        ),
                        if (pedigreeText != null)
                          Text(
                            pedigreeText,
                            maxLines: large ? null : 1,
                            overflow: large ? null : TextOverflow.ellipsis,
                            style: AppText.small.copyWith(color: colors.muted),
                          ),
                        if (!blocked)
                          Text(horseSummary(context, item), style: AppText.small.copyWith(color: colors.muted)),
                        // Su último trabajo, con lo más importante (Luis, 8-Dic: «con Trabajos llega Último trabajo»).
                        if (!blocked && last != null)
                          Text(
                            l10n.horseCardLast(
                              [
                                if (last.date != null)
                                  DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(last.date!),
                                if (workoutStart(last).isNotEmpty) workoutStart(last),
                                if (last.totalMs > 0) formatLapTime(last.totalMs),
                              ].join(' · '),
                            ),
                            maxLines: large ? null : 1,
                            overflow: large ? null : TextOverflow.ellipsis,
                            style: AppText.small.copyWith(color: colors.ink),
                          ),
                        const SizedBox(height: AppSpace.xs),
                        Wrap(
                          spacing: AppSpace.xs,
                          runSpacing: AppSpace.xs,
                          children: [
                            if (!blocked) AccessBadge(level: level),
                            if (item.isNew && !blocked)
                              HorseTag(label: l10n.horseNewBadge, background: colors.primary, ink: colors.onPrimary),
                            // «Por subir» solo cuando de verdad quedó atrás: sin red o con un error. Mientras sube, nada parpadea (Luis, 8-Dic).
                            if (item.quarantined || (item.pending && offline))
                              HorseTag(
                                icon: item.quarantined ? Icons.error_outline_rounded : Icons.cloud_upload_outlined,
                                label: l10n.horsePendingBadge,
                                background: item.quarantined ? colors.errorContainer : colors.surfaceHigh,
                                ink: item.quarantined ? colors.error : colors.ink,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // La estrella y «⋯» separados como los accesos directos (Luis, 8-Dic).
                  if (!blocked) ...[_FavoriteButton(item: item), const SizedBox(width: AppSpace.m)],
                  _MoreButton(item: item),
                ],
              ),
              if (blocked) ...[
                const SizedBox(height: AppSpace.s),
                Row(
                  children: [
                    Icon(Icons.block_rounded, size: AppSize.iconM, color: colors.error),
                    const SizedBox(width: AppSpace.xs),
                    Expanded(
                      child: Text(
                        item.accessChangedAt == null
                            ? l10n.accessBlocked
                            : l10n.horseBlockedSince(shortDate(context, item.accessChangedAt!)),
                        style: AppText.small.copyWith(color: colors.error),
                      ),
                    ),
                  ],
                ),
              ],
              if (level.limitedHistory && item.firstAccessAt != null) ...[
                const SizedBox(height: AppSpace.s),
                Text(
                  l10n.horseGuestSince(shortDate(context, item.firstAccessAt!)),
                  style: AppText.small.copyWith(color: colors.muted),
                ),
              ],
              if (shortcuts.isNotEmpty) ...[
                const SizedBox(height: AppSpace.m),
                // Una sola fila de botones de solo ícono (Luis, 8-Dic).
                Row(
                  spacing: AppSpace.m,
                  children: [
                    for (final shortcut in shortcuts)
                      HorseShortcutButton(
                        iconOnly: true,
                        shortcut: shortcut,
                        onTap: () => runShortcut(context, ref, item, shortcut),
                        onDoubleTap: shortcut == HorseShortcut.train
                            ? () => openTraining(context, ref, item, doubleTap: true)
                            : null,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// La estrella, para todos menos el bloqueado (360, 4.2), en forma de botón de 38 como los demás (Luis, 8-Dic).
class _FavoriteButton extends ConsumerWidget {
  const _FavoriteButton({required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => HorseFavoriteButton(item: item);
}

class _MoreButton extends ConsumerWidget {
  const _MoreButton({required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppIconButton(
    icon: Icons.more_horiz_rounded,
    semanticLabel: AppLocalizations.of(context).horseMoreActions,
    onPressed: () => showHorseMoreSheet(context, ref, item),
  );
}
