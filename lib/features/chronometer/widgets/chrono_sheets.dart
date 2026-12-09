import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../design/widgets/app_search_field.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../horses/horse_labels.dart';
import '../../horses/horse_models.dart';
import '../../horses/horses_providers.dart';
import '../../horses/widgets/horse_widgets.dart';

// Las hojas del cronómetro (maqueta, entrega 2): los caballos del trabajo y la distancia que hizo.

/// Caballos por trabajo: uno por caballo, en la misma sesión (la 2.3.1, hasta 6).
const int chronoMaxHorses = 6;

/// Los caballos del trabajo: varios entre mis caballos donde puedo cronometrar, con búsqueda; «Sin caballo» los quita todos.
/// «Crear caballo» abre el alta y, al volver, el nuevo queda marcado y vuelve la hoja. Devuelve la lista, o null si se cerró.
Future<List<String>?> showChronoHorsesSheet(BuildContext context, {required List<String> selected}) async {
  final picked = await showAppSheet<_HorsesPick>(
    context: context,
    builder: (_) => _HorsesSheet(selected: selected),
  );
  if (picked == null || !context.mounted) return null;
  if (!picked.create) return picked.horses;
  final idHorse = await context.push<String>(AppRoutes.workoutsHorseNew);
  if (!context.mounted) return null;
  final next = [...picked.horses, if (idHorse != null && picked.horses.length < chronoMaxHorses) idHorse];
  return showChronoHorsesSheet(context, selected: next);
}

class _HorsesPick {
  const _HorsesPick(this.horses, {this.create = false});

  final List<String> horses;
  final bool create;
}

class _HorsesSheet extends ConsumerStatefulWidget {
  const _HorsesSheet({required this.selected});

  final List<String> selected;

  @override
  ConsumerState<_HorsesSheet> createState() => _HorsesSheetState();
}

class _HorsesSheetState extends ConsumerState<_HorsesSheet> {
  final _search = TextEditingController();
  // En el orden en que se marcan: el primero pinta el caballo de la pista.
  late final List<String> _picked = [...widget.selected];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggle(String id) => setState(() {
    if (!_picked.remove(id) && _picked.length < chronoMaxHorses) _picked.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final query = _search.text.trim().toLowerCase();
    final horses = (ref.watch(horsesProvider).value ?? const <HorseItem>[])
        .where((horse) => horse.level.canTrain && horse.name.toLowerCase().contains(query))
        .toList();
    final full = _picked.length >= chronoMaxHorses;
    return AppSheetBody(
      title: l10n.chronoHorsesTitle,
      message: full ? l10n.chronoHorsesMax(chronoMaxHorses) : l10n.chronoHorsesHint(chronoMaxHorses),
      leading: const AppSheetIcon(Icons.checklist_rounded),
      footer: Row(
        children: [
          Expanded(
            child: AppButton(
              label: l10n.assignCreate,
              icon: Icons.add_rounded,
              variant: AppButtonVariant.outline,
              onPressed: full ? null : () => Navigator.of(context).pop(_HorsesPick(_picked, create: true)),
            ),
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: AppButton(
              label: l10n.chronoHorsesDone(_picked.length),
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(_HorsesPick(_picked)),
            ),
          ),
        ],
      ),
      children: [
        AppSearchField(controller: _search, hint: l10n.assignSearch, onChanged: (_) => setState(() {})),
        const SizedBox(height: AppSpace.m),
        AppMenuGroup(
          children: [
            AppMenuRow(
              icon: Icons.do_not_disturb_on_outlined,
              label: l10n.workoutNoHorse,
              subtitle: l10n.chronoNoHorseHint,
              trailing: _Check(checked: _picked.isEmpty),
              onTap: () => setState(_picked.clear),
            ),
            for (final horse in horses)
              AppMenuRow(
                icon: Icons.circle,
                glyph: HorseAvatar(item: horse, size: AppSize.iconXl),
                label: horseName(l10n, horse.name),
                trailing: _Check(checked: _picked.contains(horse.id)),
                onTap: full && !_picked.contains(horse.id) ? null : () => _toggle(horse.id),
              ),
          ],
        ),
        if (horses.isEmpty) ...[
          const SizedBox(height: AppSpace.m),
          Text(l10n.assignNone, style: AppText.small.copyWith(color: colors.muted)),
        ],
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Icon(
      checked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
      color: checked ? colors.primary : colors.muted,
    );
  }
}

/// La distancia que hizo, cuando se tomaron menos lapsos de los que pide la salida (la 2.3.1, CP:3724): de 1 furlong a la
/// distancia de la salida, marcada esta. Como la 2.3.1, no se cierra tocando fuera: un solo «Guardar». Devuelve los furlongs.
Future<int> showChronoDistanceSheet(BuildContext context, {required int laps, required int expected}) async {
  final picked = await showAppSheet<int>(
    context: context,
    isDismissible: false,
    builder: (_) => _DistanceSheet(laps: laps, expected: expected),
  );
  return picked ?? expected;
}

class _DistanceSheet extends StatefulWidget {
  const _DistanceSheet({required this.laps, required this.expected});

  final int laps;
  final int expected;

  @override
  State<_DistanceSheet> createState() => _DistanceSheetState();
}

class _DistanceSheetState extends State<_DistanceSheet> {
  late int _furlongs = widget.expected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return AppSheetBody(
      title: l10n.chronoDistanceTitle,
      message: l10n.chronoDistanceHint(widget.laps, widget.expected),
      leading: const AppSheetIcon(Icons.straighten_rounded),
      footer: AppButton(
        label: l10n.chronoGestureSave,
        icon: Icons.check_rounded,
        onPressed: () => Navigator.of(context).pop(_furlongs),
      ),
      children: [
        AppMenuGroup(
          children: [
            for (var furlongs = widget.expected; furlongs >= 1; furlongs--)
              AppMenuRow(
                icon: Icons.circle_outlined,
                label: l10n.chronoDistanceOption(furlongs),
                value: furlongs == widget.expected
                    ? l10n.chronoDistanceStart
                    : furlongs == widget.laps
                    ? l10n.chronoDistancePerLap
                    : null,
                trailing: Icon(
                  furlongs == _furlongs ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: furlongs == _furlongs ? colors.primary : colors.muted,
                ),
                onTap: () => setState(() => _furlongs = furlongs),
              ),
          ],
        ),
      ],
    );
  }
}
