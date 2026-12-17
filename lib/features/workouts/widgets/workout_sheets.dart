import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/router.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/failure_messages.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_button_pair.dart';
import '../../../design/widgets/app_error_message.dart';
import '../../../design/widgets/app_initials_circle.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_search_field.dart';
import '../../../design/widgets/app_segmented.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../design/widgets/app_swatch.dart';
import '../../../design/widgets/app_switch.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../horses/horse_labels.dart';
import '../../horses/horse_models.dart';
import '../../horses/horses_providers.dart';
import '../../horses/widgets/horse_widgets.dart';
import '../workout_labels.dart';
import '../workout_models.dart';
import '../workouts_api.dart';
import '../workouts_providers.dart';
import '../workouts_repository.dart';

// Las hojas de Trabajos (maqueta 2.1): toda selección va en hoja, nunca en combo; Eliminar en rojo y Cancelar con contorno.

// Una lista de valores para elegir (salida, superficie, condición, tipo). Devuelve el elegido.
Future<String?> showWorkoutOptionSheet(
  BuildContext context, {
  required String title,
  required IconData icon,
  required List<(String value, String label)> options,
  required String current,
}) => showAppSheet<String>(
  context: context,
  builder: (sheetContext) => AppSheetBody(
    title: title,
    leading: AppSheetIcon(icon),
    children: [
      AppMenuGroup(
        children: [
          for (final (value, label) in options)
            AppMenuRow(
              icon: Icons.circle_outlined,
              label: label,
              trailing: value == current ? Icon(Icons.check_rounded, color: sheetContext.colors.primary) : null,
              onTap: () => Navigator.of(sheetContext).pop(value),
            ),
        ],
      ),
    ],
  ),
);

// El color del trazo: las muestras de la preferencia del cronómetro, como la 2.3.1. Devuelve el número de color de Flutter.
Future<int?> showWorkoutColorSheet(BuildContext context, {required int? current}) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<int>(
    context: context,
    builder: (sheetContext) => AppSheetBody(
      title: l10n.workoutFieldColor,
      message: l10n.workoutColorHint,
      leading: const AppSheetIcon(Icons.palette_outlined),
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
}

// Mi comentario (N2): el texto y si lo ven todos. Privado por defecto (decisión N2 para el Guest; la 2.3.1 lo guardaba privado).
Future<void> showCommentSheet(BuildContext context, WidgetRef ref, WorkoutItem item, WorkoutComment? mine) =>
    showAppSheet<void>(
      context: context,
      builder: (_) => _CommentSheet(item: item, mine: mine),
    );

class _CommentSheet extends ConsumerStatefulWidget {
  const _CommentSheet({required this.item, required this.mine});

  final WorkoutItem item;
  final WorkoutComment? mine;

  @override
  ConsumerState<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends ConsumerState<_CommentSheet> {
  late final _text = TextEditingController(text: widget.mine?.text ?? '');
  late bool _visible = widget.mine?.visible ?? false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_text.text.trim().isEmpty) return;
    await ref.read(workoutsActionsProvider).saveComment(widget.item.id, text: _text.text, visible: _visible);
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppToast(context, l10n.commentSaved);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    await ref.read(workoutsActionsProvider).deleteComment(widget.item.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppToast(context, l10n.commentDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return AppSheetBody(
      title: l10n.commentYours,
      leading: const AppSheetIcon(Icons.chat_bubble_outline_rounded),
      children: [
        AppTextField(label: l10n.commentField, controller: _text, kind: AppFieldKind.multiline, autofocus: true),
        const SizedBox(height: AppSpace.s),
        AppSwitchRow(
          label: l10n.commentVisibleSwitch,
          value: _visible,
          onChanged: (value) => setState(() => _visible = value),
        ),
        Text(l10n.commentVisibleHint, style: AppText.small.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.l),
        AppButton(label: l10n.commentSave, icon: Icons.check_rounded, onPressed: _save),
        if (widget.mine != null) ...[
          const SizedBox(height: AppSpace.s),
          AppButton(
            label: l10n.commentDelete,
            icon: Icons.delete_outline_rounded,
            variant: AppButtonVariant.dangerOutline,
            onPressed: _delete,
          ),
        ],
      ],
    );
  }
}

// Eliminar (cuadro 8): para todos, en la hoja de confirmar. Devuelve si se borró.
Future<bool> showDeleteWorkoutSheet(BuildContext context, WidgetRef ref, WorkoutItem item) async {
  final l10n = AppLocalizations.of(context);
  final name = item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName);
  final confirmed = await showAppConfirmSheet(
    context: context,
    title: l10n.workoutDeleteTitle,
    message:
        '$name · ${workoutWhen(context, item.date, utcOffset: item.workout.utcOffset)}\n\n${l10n.workoutDeleteMessage}',
    icon: Icons.delete_outline_rounded,
    confirmLabel: l10n.workoutDeleteConfirm,
    confirmIcon: Icons.delete_outline_rounded,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!confirmed) return false;
  await ref.read(workoutsActionsProvider).delete(item.id);
  if (context.mounted) showAppToast(context, l10n.workoutDeleted);
  return true;
}

// El «⋯» de un trabajo recibido por enlace (maqueta del 14-Dic, marco 6): solo lectura, así que solo la estrella y «Quitar de mi
// cuenta», en rojo. Las dos van al teléfono ya y suben solas.
Future<void> showReceivedWorkoutMenu(BuildContext context, WidgetRef ref, WorkoutItem item) async {
  final l10n = AppLocalizations.of(context);
  final name = item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName);
  final favorite = item.isFavorite;
  final picked = await showAppSheet<bool>(
    context: context,
    builder: (sheetContext) => AppSheetBody(
      title: name,
      message: workoutWhen(context, item.date, utcOffset: item.workout.utcOffset),
      leading: WorkoutHorseAvatar(item: item, size: AppSize.iconTile),
      children: [
        AppMenuGroup(
          children: [
            AppMenuRow(
              icon: favorite ? Icons.star_rounded : Icons.star_border_rounded,
              label: favorite ? l10n.horseFavoriteRemove : l10n.horseFavoriteAdd,
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
            AppMenuRow(
              icon: Icons.remove_circle_outline_rounded,
              label: l10n.workoutReceivedRemove,
              subtitle: l10n.workoutReceivedRemoveHint,
              danger: true,
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
          ],
        ),
      ],
    ),
  );
  if (picked == null || !context.mounted) return;
  final actions = ref.read(workoutsActionsProvider);
  if (picked) {
    await actions.removeReceived(item.id);
    if (context.mounted) showAppToast(context, l10n.workoutReceivedRemoved);
  } else {
    await actions.setReceivedFavorite(item.id, !favorite);
  }
}

// Compartir (cuadro 9): los cinco interruptores de la 2.3.1, solo con lo público, y un enlace por trabajo. Pide red.
Future<void> showWorkoutShareSheet(BuildContext context, WorkoutItem item) => showAppSheet<void>(
  context: context,
  builder: (_) => _ShareSheet(item: item),
);

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({required this.item});

  final WorkoutItem item;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

enum _ShareAction { copy, send }

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  var _options = const WorkoutShareOptions(photos: true, videos: true, details: true);
  // El botón que espera: solo ese muestra la ruedita; el otro se apaga mientras tanto (Luis, 9-Dic).
  _ShareAction? _busy;
  String? _error;

  int _public(MediaKind kind) =>
      widget.item.media.where((file) => file.kind == kind && file.audience == MediaAudience.public).length;

  Future<void> _run(_ShareAction action, Future<void> Function(String url) then) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = action;
      _error = null;
    });
    try {
      final url = await ref.read(workoutsActionsProvider).shareLink(widget.item.id, _options);
      if (!mounted) return;
      setState(() => _busy = null);
      await then(url);
    } on ApiFailure catch (failure) {
      debugPrint('WorkoutShare => $failure');
      if (!mounted) return;
      setState(() {
        _busy = null;
        _error = failureMessage(l10n, failure, network: ref.read(connectivityProvider)) ?? l10n.shareNeedsNetwork;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    final name = item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName);
    final subtitle = [
      name,
      workoutWhen(context, item.date, utcOffset: item.workout.utcOffset),
      if (item.totalMs > 0) formatLapTime(item.totalMs),
      if (workoutStart(item).isNotEmpty) workoutStart(item),
    ].join(' · ');
    final photos = _public(MediaKind.photo);
    final videos = _public(MediaKind.video);
    final audios = _public(MediaKind.audio);
    return AppSheetBody(
      title: l10n.workoutShare,
      message: subtitle,
      leading: const AppSheetIcon(Icons.share_outlined),
      children: [
        // Lo básico va siempre: el interruptor está encendido y fijo, como la 2.3.1.
        _Option(label: l10n.shareBasic, hint: l10n.shareBasicHint, value: true, onChanged: null),
        _Option(
          label: l10n.shareMore,
          hint: l10n.shareMoreHint,
          value: _options.details,
          onChanged: (value) => setState(() => _options = _options.copyWith(details: value)),
        ),
        _Option(
          label: l10n.sharePhotos(photos),
          value: _options.photos && photos > 0,
          onChanged: photos == 0 ? null : (value) => setState(() => _options = _options.copyWith(photos: value)),
        ),
        _Option(
          label: l10n.shareVideos(videos),
          value: _options.videos && videos > 0,
          onChanged: videos == 0 ? null : (value) => setState(() => _options = _options.copyWith(videos: value)),
        ),
        _Option(
          label: l10n.shareAudios(audios),
          value: _options.audios && audios > 0,
          onChanged: audios == 0 ? null : (value) => setState(() => _options = _options.copyWith(audios: value)),
        ),
        const SizedBox(height: AppSpace.s),
        AppMessage(text: l10n.shareNote),
        const SizedBox(height: AppSpace.m),
        AppButtonPair(
          secondary: AppButton(
            label: l10n.shareCopy,
            icon: Icons.copy_rounded,
            variant: AppButtonVariant.outline,
            loading: _busy == _ShareAction.copy,
            onPressed: _busy != null
                ? null
                : () => _run(_ShareAction.copy, (url) async {
                    await Clipboard.setData(ClipboardData(text: url));
                    // Copiar es el último paso: se cierra la hoja para que el aviso se vea (la hoja lo tapaba; Luis, 16-Dic).
                    if (!context.mounted) return;
                    showAppToast(context, l10n.shareCopied);
                    Navigator.of(context).pop();
                  }),
          ),
          primary: AppButton(
            label: l10n.shareSend,
            icon: Icons.send_rounded,
            loading: _busy == _ShareAction.send,
            onPressed: _busy != null
                ? null
                : () => _run(
                    _ShareAction.send,
                    (url) => SharePlus.instance.share(
                      ShareParams(
                        text:
                            '${l10n.shareWorkoutText(name, workoutWhen(context, item.date, utcOffset: item.workout.utcOffset), formatLapTime(item.totalMs))}\n$url',
                      ),
                    ),
                  ),
          ),
        ),
        if (_error != null) ...[const SizedBox(height: AppSpace.m), AppErrorMessage(text: _error!)],
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.label, this.hint, required this.value, required this.onChanged});

  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppText.link.copyWith(color: onChanged == null && !value ? colors.muted : colors.ink),
                ),
                if (hint != null) Text(hint!, style: AppText.small.copyWith(color: colors.muted)),
              ],
            ),
          ),
          AppSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

// Filtros (cuadro 11): caballo o «Sin caballo», superficie, distancia y fecha, combinables. Muestra cuántos quedan.
Future<void> showWorkoutFilterSheet(BuildContext context) =>
    showAppSheet<void>(context: context, builder: (_) => const _FilterSheet());

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late var _filter = ref.read(workoutFilterProvider);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final all = ref.watch(workoutsProvider).value ?? const <WorkoutItem>[];
    final now = DateTime.now();
    final count = all.where((item) => _filter.matches(item, now)).length;
    // Los caballos que tienen trabajos, por nombre, cada uno con un trabajo suyo para mostrar su cara.
    final samples = <String, WorkoutItem>{
      for (final item in all)
        if (item.workout.idHorse != null && item.horse != null) item.workout.idHorse!: item,
    };
    final horses = [
      for (final entry in samples.entries)
        (id: entry.key, name: horseName(l10n, entry.value.horseName), item: entry.value),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    Widget section(String title, List<Widget> chips) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: AppText.label.copyWith(color: colors.muted)),
          const SizedBox(height: AppSpace.s),
          Wrap(spacing: AppSpace.s, runSpacing: AppSpace.s, children: chips),
        ],
      ),
    );
    return AppSheetBody(
      title: l10n.filterTitle,
      message: l10n.filterHint,
      leading: const AppSheetIcon(Icons.filter_list_rounded),
      children: [
        section(l10n.filterHorse, [
          AppChoiceChip(
            label: l10n.filterAll,
            selected: _filter.idHorses.isEmpty && !_filter.horseless,
            onTap: () => setState(() => _filter = _filter.copyWith(idHorses: const {}, horseless: false)),
          ),
          // Los elegidos, cada uno con su chip: tocarlo lo quita.
          for (final horse in horses)
            if (_filter.idHorses.contains(horse.id))
              AppChoiceChip(
                label: horse.name,
                selected: true,
                onTap: () =>
                    setState(() => _filter = _filter.copyWith(idHorses: {..._filter.idHorses}..remove(horse.id))),
              ),
          AppChoiceChip(
            label: l10n.workoutNoHorse,
            selected: _filter.horseless,
            onTap: () => setState(() => _filter = _filter.copyWith(horseless: !_filter.horseless)),
          ),
          AppChoiceChip(
            label: l10n.filterPick,
            selected: false,
            onTap: () async {
              final picked = await _showHorsesPickSheet(context, horses: horses, selected: _filter.idHorses);
              if (picked != null && mounted) setState(() => _filter = _filter.copyWith(idHorses: picked));
            },
          ),
        ]),
        section(l10n.workoutFieldSurface, [
          AppChoiceChip(
            label: l10n.filterAllFem,
            selected: _filter.surface == null,
            onTap: () => setState(() => _filter = _filter.copyWith(surface: null)),
          ),
          for (final surface in WorkoutValues.surfaces)
            AppChoiceChip(
              label: surface,
              selected: _filter.surface == surface,
              onTap: () => setState(() => _filter = _filter.copyWith(surface: surface)),
            ),
        ]),
        section(l10n.filterDistance, [
          AppChoiceChip(
            label: l10n.filterAllFem,
            selected: _filter.band == null,
            onTap: () => setState(() => _filter = _filter.copyWith(band: null)),
          ),
          for (final (band, label) in [
            (DistanceBand.short, l10n.filterShort),
            (DistanceBand.middle, l10n.filterMiddle),
            (DistanceBand.gates, l10n.filterGates),
          ])
            AppChoiceChip(
              label: label,
              selected: _filter.band == band,
              onTap: () => setState(() => _filter = _filter.copyWith(band: band)),
            ),
        ]),
        section(l10n.filterDate, [
          for (final (window, label) in [
            (DateWindow.always, l10n.filterAlways),
            (DateWindow.days7, l10n.filterDays(7)),
            (DateWindow.days30, l10n.filterDays(30)),
            (DateWindow.days90, l10n.filterDays(90)),
          ])
            AppChoiceChip(
              label: label,
              selected: _filter.window == window,
              onTap: () => setState(() => _filter = _filter.copyWith(window: window)),
            ),
        ]),
        AppButtonPair(
          secondary: AppButton(
            label: l10n.filterClear,
            icon: Icons.clear_all_rounded,
            variant: AppButtonVariant.outline,
            onPressed: () => setState(() => _filter = WorkoutFilter.none),
          ),
          primary: AppButton(
            label: l10n.filterApply(count),
            icon: Icons.check_rounded,
            onPressed: count == 0
                ? null
                : () {
                    ref.read(workoutFilterProvider.notifier).set(_filter);
                    Navigator.of(context).pop();
                  },
          ),
        ),
      ],
    );
  }
}

// Elegir varios caballos para el filtro (Luis, 8-Dic): la búsqueda arriba, cada caballo con su marca y «Listo (N)» fijo abajo.
// Devuelve los elegidos; null si se cierra sin «Listo».
Future<Set<String>?> _showHorsesPickSheet(
  BuildContext context, {
  required List<({String id, String name, WorkoutItem item})> horses,
  required Set<String> selected,
}) => showAppSheet<Set<String>>(
  context: context,
  builder: (_) => _HorsesPickSheet(horses: horses, selected: selected),
);

class _HorsesPickSheet extends StatefulWidget {
  const _HorsesPickSheet({required this.horses, required this.selected});

  final List<({String id, String name, WorkoutItem item})> horses;
  final Set<String> selected;

  @override
  State<_HorsesPickSheet> createState() => _HorsesPickSheetState();
}

class _HorsesPickSheetState extends State<_HorsesPickSheet> {
  final _search = TextEditingController();
  late final Set<String> _picked = {...widget.selected};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final query = _search.text.trim().toLowerCase();
    final shown = widget.horses.where((horse) => horse.name.toLowerCase().contains(query)).toList();
    return AppSheetBody(
      title: l10n.filterHorses,
      message: l10n.filterHorsesHint,
      leading: const AppSheetIcon(Icons.checklist_rounded),
      footer: AppButtonPair(
        secondary: AppButton(
          label: l10n.filterClear,
          icon: Icons.clear_all_rounded,
          variant: AppButtonVariant.outline,
          onPressed: _picked.isEmpty ? null : () => setState(_picked.clear),
        ),
        primary: AppButton(
          label: l10n.filterHorsesDone(_picked.length),
          icon: Icons.check_rounded,
          onPressed: () => Navigator.of(context).pop(_picked),
        ),
      ),
      children: [
        AppSearchField(controller: _search, hint: l10n.assignSearch, onChanged: (_) => setState(() {})),
        const SizedBox(height: AppSpace.m),
        AppMenuGroup(
          children: [
            for (final horse in shown)
              AppMenuRow(
                icon: Icons.circle,
                glyph: WorkoutHorseAvatar(item: horse.item, size: AppSize.iconXl),
                label: horse.name,
                trailing: Icon(
                  _picked.contains(horse.id) ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                  color: _picked.contains(horse.id) ? colors.primary : colors.muted,
                ),
                onTap: () =>
                    setState(() => _picked.contains(horse.id) ? _picked.remove(horse.id) : _picked.add(horse.id)),
              ),
          ],
        ),
      ],
    );
  }
}

// Asignar caballo (cuadro 10): mis caballos donde puedo cronometrar, con búsqueda, o crear uno. «Crear caballo» va fijo abajo,
// siempre a la vista (Luis, 8-Dic). El caballo que se crea desde aquí queda asignado de una vez: si no estaba en la lista, es
// porque se está creando para este trabajo (Luis, 8-Dic). Si se cancela el alta, vuelve la hoja. Sin red también: el trabajo
// espera a que suba su caballo. El alta tiene su ruta bajo `/workouts`: empujar `/horses/new`, que vive dentro de las
// pestañas, duplicaba la página de la pestaña.
//
// Con caballo, la misma hoja lo cambia (Luis, 9-Dic; maqueta «Cambiar caballo», cuadros 2 a 5): el actual sale marcado
// «Actual» y no se toca; elegir otro, o crear uno, pide confirmar antes de guardar.
Future<void> showAssignHorseSheet(BuildContext context, WorkoutItem item) async {
  final picked = await showAppSheet<_AssignPick>(
    context: context,
    builder: (_) => _AssignSheet(item: item),
  );
  if (picked == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final actions = container.read(workoutsActionsProvider);
  var target = picked.horse;
  if (target == null) {
    final idHorse = await context.push<String>(AppRoutes.workoutsHorseNew);
    if (!context.mounted) return;
    if (idHorse == null) return showAssignHorseSheet(context, item);
    if (item.horseless) {
      await actions.assignHorse(item.id, idHorse);
      if (context.mounted) showAppToast(context, l10n.assignCreatedDone);
      return;
    }
    final row = await container.read(workoutsRepositoryProvider).horseRow(idHorse);
    if (!context.mounted) return;
    target = _HorseTarget(id: idHorse, name: row?.name ?? '', onServer: (row?.version ?? 0) > 0);
  }
  if (item.horseless) {
    await actions.assignHorse(item.id, target.id);
    if (context.mounted) showAppToast(context, l10n.assignDone);
    return;
  }
  if (!await _showChangeHorseSheet(context, item, target)) return;
  if (!context.mounted) return;
  // El aviso va primero: el carrusel de la ficha del caballo anterior deja de mostrar el trabajo, y esta página se va con él.
  showAppToast(context, l10n.changeHorseDone(horseName(l10n, target.name)));
  await actions.assignHorse(item.id, target.id);
}

// El caballo elegido en la hoja: uno de la lista, o null para crear uno.
class _AssignPick {
  const _AssignPick(this.horse);

  final _HorseTarget? horse;
}

class _HorseTarget {
  const _HorseTarget({required this.id, required this.name, required this.onServer});

  final String id;
  final String name;
  // Ya subió: el API puede decir quién deja de ver el trabajo.
  final bool onServer;
}

class _AssignSheet extends ConsumerStatefulWidget {
  const _AssignSheet({required this.item});

  final WorkoutItem item;

  @override
  ConsumerState<_AssignSheet> createState() => _AssignSheetState();
}

class _AssignSheetState extends ConsumerState<_AssignSheet> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final item = widget.item;
    final current = item.horseless ? null : item.workout.idHorse;
    final query = _search.text.trim().toLowerCase();
    final horses =
        (ref.watch(horsesProvider).value ?? const <HorseItem>[])
            .where((horse) => horse.level.canTrain && horse.name.toLowerCase().contains(query))
            .toList()
          // El actual, primero.
          ..sort((a, b) => (b.id == current ? 1 : 0) - (a.id == current ? 1 : 0));
    return AppSheetBody(
      title: current == null ? l10n.assignTitle : l10n.changeHorseTitle,
      message: l10n.assignHint,
      leading: AppSheetIcon(current == null ? Icons.link_rounded : Icons.swap_horiz_rounded),
      footer: AppButton(
        label: l10n.assignCreate,
        icon: Icons.add_rounded,
        variant: AppButtonVariant.outline,
        onPressed: () => Navigator.of(context).pop(const _AssignPick(null)),
      ),
      children: [
        AppSearchField(controller: _search, hint: l10n.assignSearch, onChanged: (_) => setState(() {})),
        const SizedBox(height: AppSpace.m),
        if (horses.isEmpty)
          Text(l10n.assignNone, style: AppText.small.copyWith(color: colors.muted))
        else
          AppMenuGroup(
            children: [
              for (final horse in horses)
                if (horse.id == current)
                  AppMenuRow(
                    icon: Icons.circle,
                    glyph: HorseAvatar(item: horse, size: AppSize.iconXl),
                    label: horseName(l10n, horse.name),
                    value: l10n.assignCurrent,
                    trailing: Icon(Icons.check_rounded, color: colors.primary, size: AppSize.iconXl),
                  )
                else
                  AppMenuRow(
                    icon: Icons.circle,
                    glyph: HorseAvatar(item: horse, size: AppSize.iconXl),
                    label: horseName(l10n, horse.name),
                    onTap: () => Navigator.of(
                      context,
                    ).pop(_AssignPick(_HorseTarget(id: horse.id, name: horse.name, onServer: horse.horse.version > 0))),
                  ),
            ],
          ),
      ],
    );
  }
}

// Confirmar el cambio de caballo (maqueta, cuadros 3 y 4): qué pasa antes de guardar. Con señal, el API dice quiénes dejan de
// verlo (con nombre al Owner del caballo actual; a los demás, cuántos). Sin señal, o si no contesta, el texto general: el cambio
// igual se guarda en el teléfono y sube solo. Cambiar es el botón principal: no borra nada. Devuelve si se confirmó.
Future<bool> _showChangeHorseSheet(BuildContext context, WorkoutItem item, _HorseTarget target) async {
  final confirmed = await showAppSheet<bool>(
    context: context,
    builder: (_) => _ChangeHorseSheet(item: item, target: target),
  );
  return confirmed ?? false;
}

class _ChangeHorseSheet extends ConsumerStatefulWidget {
  const _ChangeHorseSheet({required this.item, required this.target});

  final WorkoutItem item;
  final _HorseTarget target;

  @override
  ConsumerState<_ChangeHorseSheet> createState() => _ChangeHorseSheetState();
}

class _ChangeHorseSheetState extends ConsumerState<_ChangeHorseSheet> {
  HorseChangePreview? _preview;
  late bool _loading;
  late final bool _offline;

  @override
  void initState() {
    super.initState();
    final network = ref.read(connectivityProvider);
    _offline = network != NetworkStatus.online && network != NetworkStatus.unknown;
    // Solo si el trabajo y el caballo nuevo ya están en el servidor; si no, el API no los conoce.
    _loading = !_offline && widget.item.workout.version > 0 && widget.target.onServer;
    if (_loading) _load();
  }

  Future<void> _load() async {
    try {
      final preview = await ref.read(workoutsActionsProvider).horseChangePreview(widget.item.id, widget.target.id);
      if (mounted) setState(() => _preview = preview);
    } on ApiFailure catch (failure) {
      debugPrint('HorseChangePreview => $failure');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _losing(AppLocalizations l10n, String from, String to) {
    final preview = _preview;
    if (preview == null) return l10n.changeHorseLosingGeneral(from, to);
    if (preview.count == 0) return l10n.changeHorseLosingNone(from, to);
    final names = preview.names;
    if (names == null || names.isEmpty) return l10n.changeHorseLosingCount(preview.count, from, to);
    return l10n.changeHorseLosingNames(joinNames(l10n, names), from, to);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final item = widget.item;
    final from = horseName(l10n, item.horseName);
    final to = horseName(l10n, widget.target.name);
    final strong = AppText.body.copyWith(color: colors.ink, fontWeight: FontWeight.w700);
    final plain = AppText.body.copyWith(color: colors.ink);
    return AppSheetBody(
      title: l10n.changeHorseConfirmTitle(to),
      message: '${workoutWhen(context, item.date, utcOffset: item.workout.utcOffset)} · ${l10n.changeHorseNow(from)}',
      leading: const AppSheetIcon(Icons.swap_horiz_rounded),
      footer: AppSheetActions(
        cancelLabel: l10n.cancel,
        onCancel: () => Navigator.of(context).pop(false),
        confirmLabel: l10n.changeHorseTitle,
        confirmIcon: Icons.swap_horiz_rounded,
        onConfirm: () => Navigator.of(context).pop(true),
      ),
      children: [
        Text(l10n.changeHorseLosingLabel, style: strong),
        const SizedBox(height: AppSpace.xs),
        if (_loading)
          const Align(alignment: Alignment.centerLeft, child: AppSpinner())
        else
          Text(_losing(l10n, from, to), style: plain),
        const SizedBox(height: AppSpace.m),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${l10n.changeHorseGainingLabel} ', style: strong),
              TextSpan(text: l10n.changeHorseGaining(to), style: plain),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.m),
        AppMessage(text: _offline ? l10n.changeHorseOffline : l10n.changeHorseTravels),
      ],
    );
  }
}

// «Ana Rojas y Pedro Mora»; con muchos, los primeros y cuántos más.
String joinNames(AppLocalizations l10n, List<String> names, {int max = 5}) {
  if (names.length == 1) return names.first;
  if (names.length > max) {
    return l10n.namesAnd(names.take(max).join(', '), l10n.namesMore(names.length - max));
  }
  return l10n.namesAnd(names.take(names.length - 1).join(', '), names.last);
}

// Sesión compartida (cuadro 12): los trabajos cronometrados juntos; tocar uno salta a él. Devuelve su id.
Future<String?> showSessionSheet(BuildContext context, WorkoutItem item, List<WorkoutItem> session) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<String>(
    context: context,
    builder: (sheetContext) => AppSheetBody(
      title: l10n.workoutSessionTitle(session.length),
      message: l10n.workoutSessionBody(workoutWhen(context, item.date, utcOffset: item.workout.utcOffset)),
      leading: const AppSheetIcon(Icons.groups_outlined),
      children: [
        AppMenuGroup(
          children: [
            for (final other in session)
              AppMenuRow(
                icon: Icons.circle,
                glyph: WorkoutHorseAvatar(item: other, size: AppSize.iconXl),
                label: other.horseless ? l10n.workoutNoHorse : horseName(l10n, other.horseName),
                value: other.totalMs == 0 ? '—' : formatLapTime(other.totalMs),
                trailing: other.id == item.id ? Icon(Icons.check_rounded, color: sheetContext.colors.primary) : null,
                onTap: () => Navigator.of(sheetContext).pop(other.id),
              ),
          ],
        ),
      ],
    ),
  );
}

// La cara del caballo de un trabajo: su foto o sus iniciales (`HorseAvatar`), o «?» si no tiene caballo. La usan la cabecera del
// carrusel y las listas de las hojas (Luis, 8-Dic: no un círculo vacío).
class WorkoutHorseAvatar extends StatelessWidget {
  const WorkoutHorseAvatar({super.key, required this.item, this.size = AppSize.horseAvatar});

  final WorkoutItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (item.horseless || item.horse == null || item.access == null) {
      return AppInitialsCircle(initials: '?', color: context.colors.muted, size: size);
    }
    return HorseAvatar(
      item: HorseItem(horse: item.horse!, access: item.access!),
      size: size,
    );
  }
}
