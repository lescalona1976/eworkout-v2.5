import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity_controller.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_async_view.dart';
import '../../../design/widgets/app_bar_back_button.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_card_tabs.dart';
import '../../../design/widgets/app_logo.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';
import '../horse_actions.dart';
import '../horse_labels.dart';
import '../horse_models.dart';
import '../horses_providers.dart';
import '../widgets/horse_detail_parts.dart';
import '../widgets/horse_widgets.dart';

// La ficha del caballo (NUEVO; 360, 4.3; maqueta, entregas 1 y 2), la de eAuction (`hip_detail` con `AppCardTabs`): la cabecera
// con la foto, el nombre, el acceso y la estrella; los accesos directos del nivel; y las pestañas Datos, Trabajos y Tendencias.
// Trabajos y Tendencias llegan con su tramo. El Guest ve el aviso «desde el {fecha}». Al abrirla se limpia «Nuevo».
class HorseDetailScreen extends ConsumerStatefulWidget {
  const HorseDetailScreen({super.key, required this.id, this.tab});

  final String id;
  // `workouts` o `trends`: los accesos directos de la tarjeta abren su pestaña.
  final String? tab;

  @override
  ConsumerState<HorseDetailScreen> createState() => _HorseDetailScreenState();
}

class _HorseDetailScreenState extends ConsumerState<HorseDetailScreen> {
  bool _seen = false;

  int get _initialTab => switch (widget.tab) {
    'workouts' => HorseTab.workouts.index,
    'trends' => HorseTab.trends.index,
    _ => HorseTab.data.index,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final horse = ref.watch(horseProvider(widget.id));
    final item = horse.value;
    // «Nuevo» se limpia al abrir la ficha y se sincroniza (360, 4.2).
    if (item != null && item.isNew && !_seen && item.level.canSee) {
      _seen = true;
      Future.microtask(() => ref.read(horsesActionsProvider).markSeen(item.id));
    }

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.m, AppSpace.xs, AppSpace.l, AppSpace.xs),
              child: Row(
                children: [
                  AppBarBackButton(onPressed: () => Navigator.of(context).maybePop(), label: l10n.back),
                  const Spacer(),
                  // La estrella de favorito va sobre la portada (entrega 3, Luis 9-Dic).
                  if (item != null) ...[
                    AppIconButton(
                      icon: Icons.more_horiz_rounded,
                      semanticLabel: l10n.horseMoreActions,
                      onPressed: () => showHorseMoreSheet(context, ref, item),
                    ),
                    const SizedBox(width: AppSpace.m),
                  ],
                  // La ayuda, antes del logo (doc 01, 7-Dic): «Funciones para caballos» (maqueta de la ayuda, 9-Dic).
                  AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.horse)),
                  const SizedBox(width: AppSpace.m),
                  const AppHeaderLogo(),
                ],
              ),
            ),
            Expanded(
              child: switch (horse) {
                AsyncValue(hasValue: false) => const Center(child: AppSpinner()),
                _ when item == null => AppStateMessage(icon: Icons.search_off_rounded, title: l10n.horseGone),
                _ => _Body(item: item, initialTab: _initialTab),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.item, required this.initialTab});

  final HorseItem item;
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final shortcuts = detailShortcuts(item.level);
    if (item.level == AccessLevel.blocked) {
      return AppStateMessage(
        icon: Icons.block_rounded,
        title: item.accessChangedAt == null
            ? l10n.accessBlocked
            : l10n.horseBlockedSince(shortDate(context, item.accessChangedAt!)),
        body: l10n.accessBlockedHint,
      );
    }
    return DefaultTabController(
      length: HorseTab.values.length,
      initialIndex: initialTab,
      child: Builder(
        builder: (context) {
          final controller = DefaultTabController.of(context);
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.xs, AppSpace.l, AppSpace.xl),
            children: [
              // La ficha de la entrega 3 (Luis, 9-Dic): portada, accesos directos, tres cifras y pestañas.
              HorseCover(item: item),
              if (item.quarantined || (item.pending && ref.watch(connectivityProvider).isDown)) ...[
                const SizedBox(height: AppSpace.s),
                Align(
                  alignment: Alignment.centerLeft,
                  child: HorseTag(
                    icon: item.quarantined ? Icons.error_outline_rounded : Icons.cloud_upload_outlined,
                    label: l10n.horsePendingBadge,
                    background: item.quarantined ? colors.errorContainer : colors.surfaceHigh,
                    ink: item.quarantined ? colors.error : colors.ink,
                  ),
                ),
              ],
              if (shortcuts.isNotEmpty) ...[
                const SizedBox(height: AppSpace.m),
                // Una sola fila de botones de solo ícono, como en la tarjeta (Luis, 8-Dic).
                Row(
                  spacing: AppSpace.m,
                  children: [
                    for (final shortcut in shortcuts)
                      HorseShortcutButton(
                        shortcut: shortcut,
                        iconOnly: true,
                        onTap: () => runShortcut(context, ref, item, shortcut),
                        onDoubleTap: shortcut == HorseShortcut.train
                            ? () => openTraining(context, ref, item, doubleTap: true)
                            : null,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpace.m),
              HorseStatsRow(item: item, onOpenWorkouts: () => controller.animateTo(HorseTab.workouts.index)),
              const SizedBox(height: AppSpace.l),
              AppCardTabs(
                labels: [l10n.horseTabData, l10n.horseWorkouts, l10n.horseTrends],
                icons: const [
                  AppKarelisIcon(AppNavIcons.horse, size: AppSize.tabIcon),
                  AppKarelisIcon(AppNavIcons.chronometer, size: AppSize.tabIcon),
                  AppKarelisIcon(AppNavIcons.trends, size: AppSize.tabIcon),
                ],
              ),
              const SizedBox(height: AppSpace.m),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => switch (HorseTab.values[controller.index]) {
                  HorseTab.data => HorseDataSections(item: item),
                  HorseTab.workouts => HorseWorkoutsTab(item: item),
                  HorseTab.trends => _ComingTab(item: item, image: AppNavIcons.trends),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// Tendencias: llega con su tramo. El Guest ya ve desde cuándo verá los trabajos.
class _ComingTab extends StatelessWidget {
  const _ComingTab({required this.item, required this.image});

  final HorseItem item;
  final String image;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.level.limitedHistory && item.firstAccessAt != null) ...[
          AppMessage(text: l10n.horseGuestNotice(shortDate(context, item.firstAccessAt!))),
          const SizedBox(height: AppSpace.m),
        ],
        const SizedBox(height: AppSpace.l),
        Center(child: AppKarelisIcon(image, size: AppSize.emptyIcon)),
        const SizedBox(height: AppSpace.m),
        Text(
          l10n.horseComingWithWorkouts,
          textAlign: TextAlign.center,
          style: AppText.title.copyWith(color: colors.ink),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          l10n.horseComingWithWorkoutsBody,
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}
