import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';

import '../../../core/network/connectivity_controller.dart';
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
import '../horse_actions.dart';
import '../horse_labels.dart';
import '../horse_models.dart';
import '../horses_providers.dart';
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
                  if (item != null && item.level.canSee) ...[
                    HorseFavoriteButton(item: item),
                    // La misma separación de los accesos directos: los botones no se tocan (Luis, 8-Dic).
                    const SizedBox(width: AppSpace.m),
                  ],
                  if (item != null) ...[
                    AppIconButton(
                      icon: Icons.more_horiz_rounded,
                      semanticLabel: l10n.horseMoreActions,
                      onPressed: () => showHorseMoreSheet(context, ref, item),
                    ),
                    const SizedBox(width: AppSpace.m),
                  ],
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
              Row(
                children: [
                  HorseAvatar(item: item, size: AppSize.horseAvatarHero),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(horseName(l10n, item.name), style: AppText.headline.copyWith(color: colors.ink)),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Wrap(
                          spacing: AppSpace.xs,
                          runSpacing: AppSpace.xs,
                          children: [
                            AccessBadge(level: item.level),
                            if (item.quarantined || (item.pending && ref.watch(connectivityProvider).isDown))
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
                ],
              ),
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
                  HorseTab.data => _DataTab(item: item),
                  HorseTab.workouts => _WorkoutsTab(item: item),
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

class _DataTab extends StatelessWidget {
  const _DataTab({required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final horse = item.horse;
    final dob = item.dob;
    final age = item.ageAt(DateTime.now());
    String? text(String? value) => (value ?? '').trim().isEmpty ? null : value!.trim();
    String number(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toString();
    final weightHeight = [
      if (horse.weight != null) l10n.horseWeightValue(number(horse.weight!)),
      if (horse.height != null) l10n.horseHeightValue(number(horse.height!)),
    ].join(' · ');
    final rows = <(String, String?)>[
      (l10n.horseFieldGender, genderLabel(l10n, item.gender)),
      (
        l10n.horseFieldBirth,
        dob == null ? null : l10n.horseBirthValue(shortDate(context, dob), age == null ? '' : l10n.horseAge(age)),
      ),
      (l10n.horseFieldCoat, coatLabel(l10n, item.coat)),
      (l10n.horseFieldRegistration, text(horse.registrationNumber)),
      (l10n.horseFieldSire, text(horse.sire)),
      (l10n.horseFieldDame, text(horse.dame)),
      // La raza no tiene campo en el formulario: se muestra si la base la trae (360, 4.4).
      (l10n.horseFieldBreed, text(horse.breed)),
      (l10n.horseFieldWeightHeight, weightHeight.isEmpty ? null : weightHeight),
    ];
    return Container(
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: context.colors.line),
      ),
      child: Column(
        children: [
          for (final (label, value) in rows)
            if (value != null) _DataRow(label: label, value: value),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.ms),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: AppText.small.copyWith(color: colors.muted)),
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            flex: 2,
            child: Text(value, style: AppText.body.copyWith(color: colors.ink)),
          ),
        ],
      ),
    );
  }
}

// Trabajos: el historial del caballo es el mismo carrusel, filtrado por él (doc 01, 8-Dic). El Guest ve desde cuándo los ve.
class _WorkoutsTab extends StatelessWidget {
  const _WorkoutsTab({required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.level.limitedHistory && item.firstAccessAt != null) ...[
          AppMessage(text: l10n.horseGuestNotice(shortDate(context, item.firstAccessAt!))),
          const SizedBox(height: AppSpace.m),
        ],
        AppButton(
          label: l10n.horseSeeWorkouts,
          icon: Icons.keyboard_double_arrow_right_rounded,
          onPressed: () => context.push(AppRoutes.workoutsOf(idHorse: item.id)),
        ),
      ],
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
