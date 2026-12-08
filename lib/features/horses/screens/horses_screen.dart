import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_async_view.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/widgets/app_logo.dart';
import '../../../design/widgets/app_pill_chip.dart';
import '../../../design/widgets/app_search_field.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../design/widgets/app_swipe_delete.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_sheet.dart';
import '../horse_actions.dart';
import '../horse_models.dart';
import '../horses_providers.dart';
import '../widgets/horse_card.dart';

// La lista de Caballos (360, 4.1; maqueta, entregas 1 y 2), la pestaña 1 de la barra. Sale del teléfono al instante (drift),
// sin esperar a la red: la sincronía corre aparte. Busca en local en nombre, registro, padre, madre y raza; las píldoras cuentan
// sobre el total; el orden es favoritos, nuevos y nombre. Deslizar es «Quitar de mi lista». Con cambios sin subir, el chip
// «N por subir» lleva a su pantalla.
enum HorsesFilter { all, favorites, fresh }

class HorsesScreen extends ConsumerStatefulWidget {
  const HorsesScreen({super.key});

  @override
  ConsumerState<HorsesScreen> createState() => _HorsesScreenState();
}

class _HorsesScreenState extends ConsumerState<HorsesScreen> {
  final _search = TextEditingController();
  HorsesFilter _filter = HorsesFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static bool matches(HorseItem item, String query) {
    if (query.isEmpty) return true;
    final horse = item.horse;
    return [
      horse.name,
      horse.registrationNumber,
      horse.sire,
      horse.dame,
      horse.breed,
    ].any((field) => (field ?? '').toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final horses = ref.watch(horsesProvider);
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final offline = ref.watch(connectivityProvider).isDown;
    final stuck = (ref.watch(pendingChangesProvider).value ?? const []).any((change) => change.quarantined);
    final all = horses.value ?? const <HorseItem>[];
    final query = _search.text.trim().toLowerCase();
    final shown = [
      for (final item in all)
        if (matches(item, query) &&
            switch (_filter) {
              HorsesFilter.all => true,
              HorsesFilter.favorites => item.isFavorite,
              HorsesFilter.fresh => item.isNew,
            })
          item,
    ];

    return Scaffold(
      backgroundColor: colors.screen,
      appBar: AppBar(
        backgroundColor: colors.card,
        surfaceTintColor: colors.card,
        automaticallyImplyLeading: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.bar)),
        ),
        title: Row(
          children: [
            const AppHeaderLogo(),
            const SizedBox(width: AppSpace.s),
            Flexible(
              child: Semantics(
                header: true,
                child: Text(l10n.navHorses, style: AppText.barTitle.copyWith(color: colors.ink)),
              ),
            ),
          ],
        ),
        actions: [
          AppHelpButton(semanticLabel: l10n.help, onPressed: () => showHelpSheet(context, l10n.helpHorses)),
          const SizedBox(width: AppSpace.s),
          AppButton(
            label: l10n.horsesAdd,
            icon: Icons.add_rounded,
            size: AppButtonSize.compact,
            expand: false,
            onPressed: () => context.push(AppRoutes.horseNew),
          ),
          const SizedBox(width: AppSpace.l),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
            child: switch (horses) {
              AsyncValue(hasValue: false, hasError: false) => const Center(child: AppSpinner()),
              _ when all.isEmpty => _Empty(offline: offline),
              _ => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.m, AppSpace.l, 0),
                    sliver: SliverList.list(
                      children: [
                        if (offline) ...[
                          Text(l10n.horsesOfflineNote, style: AppText.small.copyWith(color: colors.muted)),
                          const SizedBox(height: AppSpace.s),
                        ],
                        AppSearchField(
                          controller: _search,
                          hint: l10n.horsesSearchHint,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: AppSpace.s),
                        Wrap(
                          spacing: AppSpace.s,
                          runSpacing: AppSpace.s,
                          children: [
                            AppPillChip(
                              icon: Icons.format_list_bulleted_rounded,
                              label: l10n.horsesFilterAll(all.length),
                              active: _filter == HorsesFilter.all,
                              onTap: () => setState(() => _filter = HorsesFilter.all),
                            ),
                            AppPillChip(
                              icon: Icons.star_rounded,
                              label: l10n.horsesFilterFavorites(all.where((item) => item.isFavorite).length),
                              active: _filter == HorsesFilter.favorites,
                              onTap: () => setState(() => _filter = HorsesFilter.favorites),
                            ),
                            if (all.any((item) => item.isNew))
                              AppPillChip(
                                icon: Icons.fiber_new_outlined,
                                label: l10n.horsesFilterNew(all.where((item) => item.isNew).length),
                                active: _filter == HorsesFilter.fresh,
                                onTap: () => setState(() => _filter = HorsesFilter.fresh),
                              ),
                            // Solo cuando de verdad quedó atrás (sin red o con un error), no mientras sube (Luis, 8-Dic).
                            if (pending > 0 && (offline || stuck))
                              AppPillChip(
                                icon: Icons.cloud_upload_outlined,
                                label: l10n.horsesPendingChip(pending),
                                onTap: () => context.push(AppRoutes.horsesPending),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpace.m),
                      ],
                    ),
                  ),
                  if (shown.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppStateMessage(
                        icon: _filter == HorsesFilter.favorites ? Icons.star_border_rounded : Icons.search_off_rounded,
                        title: query.isNotEmpty
                            ? l10n.horsesNoResults(_search.text.trim())
                            : _filter == HorsesFilter.favorites
                            ? l10n.horsesNoFavorites
                            : l10n.horsesNoNew,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.l, 0, AppSpace.l, AppSpace.xl),
                      // Se arma al bajar, como la paginación de la 2.3.1 y eAuction, pero sobre lo que ya está en el teléfono.
                      sliver: SliverList.separated(
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
                        itemBuilder: (context, index) {
                          final item = shown[index];
                          return AppSwipeDelete(
                            id: item.id,
                            icon: Icons.playlist_remove_rounded,
                            label: l10n.horseRemove,
                            // Deslizar siempre es «Quitar de mi lista»; «Borrar para todos» va solo en «⋯» (360, 4.2).
                            confirm: () => confirmRemoveFromList(context, ref, item),
                            child: HorseCard(item: item),
                          );
                        },
                      ),
                    ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}

// Sin caballos: el vacío de la 2.3.1, traducido, con su botón.
class _Empty extends StatelessWidget {
  const _Empty({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppStateMessage(icon: Icons.inbox_outlined, title: l10n.horsesEmptyTitle, body: l10n.horsesEmptyBody),
            const SizedBox(height: AppSpace.l),
            AppButton(
              label: l10n.horsesAddFirst,
              icon: Icons.add_rounded,
              expand: false,
              onPressed: () => context.push(AppRoutes.horseNew),
            ),
            if (offline) ...[
              const SizedBox(height: AppSpace.m),
              Text(l10n.horsesOfflineNote, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
