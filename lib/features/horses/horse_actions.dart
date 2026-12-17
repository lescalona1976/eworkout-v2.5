import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/router.dart';
import '../../core/api/api_failure.dart';
import '../../core/files/file_uploads.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/network/load_state.dart';
import '../../core/session/profile_photo.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_async_view.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_button_pair.dart';
import '../../design/widgets/app_error_message.dart';
import '../../design/widgets/app_menu.dart';
import '../../design/widgets/app_segmented.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../calendar/reminders/reminders_host.dart';
import '../calendar/schedule_sheet.dart';
import '../chronometer/chrono_request.dart';
import '../photos/photo_actions.dart';
import 'horse_labels.dart';
import 'horse_models.dart';
import 'horses_api.dart';
import 'horses_providers.dart';
import 'horses_repository.dart';
import 'widgets/horse_widgets.dart';

// Lo que hacen los botones de un caballo, igual desde la tarjeta y desde la ficha.

// Si el caballo tiene trabajos: decide a dónde va «Entrenar». Hoy no hay trabajos en el teléfono (llegan con su tramo), así
// que siempre es false; Trabajos lo reemplaza por la consulta a su tabla.
final horseHasWorkoutsProvider = Provider.family<bool, String>((ref, idHorse) => false);

enum TrainTarget { workouts, chronometer }

// La regla de la 2.3.1 (`horselist_page.dart`, `_handleHorseTap` y `_handleHorseDoubleTap`, líneas 236-280; Luis, 8-Dic): un
// toque va a la lista de trabajos del caballo si tiene, y si no, directo a entrenar con el caballo precargado; el doble toque
// siempre va a entrenar. Sin permiso para entrenar, el botón ni se muestra.
TrainTarget trainTarget({required bool hasWorkouts, required bool doubleTap}) =>
    doubleTap || !hasWorkouts ? TrainTarget.chronometer : TrainTarget.workouts;

// «Trabajos» abre la pestaña Trabajos de la ficha; «entrenar» va a la pestaña del cronómetro con el caballo puesto (fase 6:
// antes abría una pantalla provisional).
void openTraining(BuildContext context, WidgetRef ref, HorseItem item, {bool doubleTap = false}) {
  if (!item.level.canTrain) return;
  final target = trainTarget(hasWorkouts: ref.read(horseHasWorkoutsProvider(item.id)), doubleTap: doubleTap);
  switch (target) {
    case TrainTarget.chronometer:
      openChronometer(context, ref, ChronoRequest(horses: [item.id]));
    case TrainTarget.workouts:
      context.push(AppRoutes.horseDetail(item.id, tab: HorseTab.workouts.name));
  }
}

// Las pestañas de la ficha.
enum HorseTab { data, workouts, trends }

// La foto del caballo como se ve (maqueta de fotos y archivos, Luis 9-Dic): la que espera en el teléfono manda.
PhotoView watchHorsePhoto(WidgetRef ref, HorseItem item) =>
    watchPhoto(ref, purpose: FilePurpose.horse, target: item.id, serverUrl: profilePhotoUrl(item.horse.media));

// Cambiar o quitar la foto del caballo, desde la portada de la ficha o el formulario: solo quien puede editarlo (Owner y
// Trainer; decisión del 9-Dic, punto 4). La misma hoja y la misma cola de la foto del perfil.
Future<void> changeHorsePhoto(BuildContext context, WidgetRef ref, HorseItem item) {
  final l10n = AppLocalizations.of(context);
  return changePhoto(
    context,
    ref,
    purpose: FilePurpose.horse,
    target: item.id,
    title: l10n.horsePhoto,
    message: l10n.horsePhotoHint,
    shownHasPhoto: watchHorsePhoto(ref, item).url.isNotEmpty,
    serverHasPhoto: profilePhotoUrl(item.horse.media).isNotEmpty,
  );
}

void runShortcut(BuildContext context, WidgetRef ref, HorseItem item, HorseShortcut shortcut) {
  switch (shortcut) {
    case HorseShortcut.train:
      openTraining(context, ref, item);
    case HorseShortcut.edit:
      context.push(AppRoutes.horseEdit(item.id));
    case HorseShortcut.workouts:
      context.push(AppRoutes.horseDetail(item.id, tab: HorseTab.workouts.name));
    case HorseShortcut.trends:
      context.push(AppRoutes.horseDetail(item.id, tab: HorseTab.trends.name));
    case HorseShortcut.users:
      context.push(AppRoutes.horseUsers(item.id));
    case HorseShortcut.share:
      showShareSheet(context, item);
  }
}

// Las de «⋯»: lo poco frecuente (maqueta, entrega 2).
enum HorseMoreAction { schedule, remove, deleteForAll }

List<HorseMoreAction> moreActions(AccessLevel level) => [
  if (level.canSchedule) HorseMoreAction.schedule,
  HorseMoreAction.remove,
  if (level.canDeleteForAll) HorseMoreAction.deleteForAll,
];

Future<void> showHorseMoreSheet(BuildContext context, WidgetRef ref, HorseItem item) async {
  final l10n = AppLocalizations.of(context);
  final picked = await showAppSheet<HorseMoreAction>(
    context: context,
    builder: (sheetContext) => AppSheetBody(
      title: horseName(l10n, item.name),
      message: accessLabel(l10n, item.level),
      leading: HorseAvatar(item: item, size: AppSize.iconTile),
      children: [
        AppMenuGroup(
          children: [
            for (final action in moreActions(item.level))
              switch (action) {
                HorseMoreAction.schedule => AppMenuRow(
                  icon: Icons.event_outlined,
                  label: l10n.scheduleTitle,
                  subtitle: l10n.scheduleMenuHint,
                  onTap: () => Navigator.of(sheetContext).pop(action),
                ),
                HorseMoreAction.remove => AppMenuRow(
                  icon: Icons.playlist_remove_rounded,
                  label: l10n.horseRemove,
                  subtitle: l10n.horseRemoveHint,
                  onTap: () => Navigator.of(sheetContext).pop(action),
                ),
                HorseMoreAction.deleteForAll => AppMenuRow(
                  icon: Icons.delete_outline_rounded,
                  label: l10n.horseDeleteAll,
                  subtitle: l10n.horseDeleteAllHint,
                  danger: true,
                  onTap: () => Navigator.of(sheetContext).pop(action),
                ),
              },
          ],
        ),
      ],
    ),
  );
  if (picked == null || !context.mounted) return;
  switch (picked) {
    case HorseMoreAction.schedule:
      // Agendar con este caballo (fase 6, maqueta del programado, entrega 1, cuadro 1).
      final count = await showScheduleSheet(context, horses: [item.id]);
      if (count != null && context.mounted) {
        showAppToast(context, l10n.scheduleDone(count));
        // La primera vez, la hoja de los recordatorios (maqueta de los recordatorios, cuadro 1).
        await askReminders(context, ref);
      }
    case HorseMoreAction.remove:
      final removed = await confirmRemoveFromList(context, ref, item);
      // Desde la ficha, se vuelve a la lista.
      if (removed && context.mounted && GoRouterState.of(context).uri.path != AppRoutes.horses) {
        context.go(AppRoutes.horses);
      }
    case HorseMoreAction.deleteForAll:
      await showDeleteForAllSheet(context, ref, item);
  }
}

// Quitar de mi lista, con su hoja (también al deslizar). Devuelve true si se quitó.
Future<bool> confirmRemoveFromList(BuildContext context, WidgetRef ref, HorseItem item) async {
  final l10n = AppLocalizations.of(context);
  final name = horseName(l10n, item.name);
  final confirmed = await showAppConfirmSheet(
    context: context,
    title: l10n.horseRemoveTitle(name),
    message: l10n.horseRemoveMessage,
    icon: Icons.playlist_remove_rounded,
    confirmLabel: l10n.horseRemoveConfirm,
    confirmIcon: Icons.playlist_remove_rounded,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;
  try {
    await ref.read(horsesActionsProvider).removeFromList(item.id);
  } on LastOwnerException {
    if (context.mounted) showAppToast(context, l10n.horseLastOwner, icon: Icons.error_outline_rounded, long: true);
    return false;
  }
  if (context.mounted) showAppToast(context, l10n.horseRemoved(name));
  return true;
}

// Borrar para todos: la hoja roja con lo que se pierde (`GET /impact`). Pide red.
Future<void> showDeleteForAllSheet(BuildContext context, WidgetRef ref, HorseItem item) async {
  final deleted = await showAppSheet<bool>(
    context: context,
    builder: (_) => _DeleteForAllSheet(item: item),
  );
  if (deleted != true || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  showAppToast(context, l10n.horseDeleted(horseName(l10n, item.name)));
  // Si se borró desde la ficha, se vuelve a la lista.
  if (GoRouterState.of(context).uri.path != AppRoutes.horses) context.go(AppRoutes.horses);
}

class _DeleteForAllSheet extends ConsumerStatefulWidget {
  const _DeleteForAllSheet({required this.item});

  final HorseItem item;

  @override
  ConsumerState<_DeleteForAllSheet> createState() => _DeleteForAllSheetState();
}

class _DeleteForAllSheetState extends ConsumerState<_DeleteForAllSheet> {
  ({int users, int workouts})? _impact;
  // La carga del impacto que falló: se pinta como en «Mis dispositivos», con reintentar.
  AppLoadState? _loadFailure;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loadFailure != null) setState(() => _loadFailure = null);
    try {
      final impact = await ref.read(horsesApiProvider).impact(widget.item.id);
      if (mounted) setState(() => _impact = impact);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _loadFailure = loadStateOfError(failure));
    }
  }

  String _message(ApiFailure failure) =>
      horseFailure(AppLocalizations.of(context), failure, ref.read(connectivityProvider));

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(horsesApiProvider).deleteForAll(widget.item.id);
      await ref.read(horsesActionsProvider).forget(widget.item.id);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _message(failure);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final impact = _impact;
    // Al volver la señal, el impacto que no cargó se pide solo.
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (NetworkStatus.recovered(previous, next) && _loadFailure != null) _load();
    });
    return AppSheetBody(
      title: l10n.horseDeleteTitle(horseName(l10n, widget.item.name)),
      message: impact == null ? null : l10n.horseDeleteImpact(impact.users, impact.workouts),
      leading: const AppSheetIcon(Icons.delete_outline_rounded, destructive: true),
      footer: AppSheetActions(
        cancelLabel: l10n.cancel,
        onCancel: () => Navigator.of(context).pop(false),
        confirmLabel: l10n.horseDeleteConfirm,
        confirmIcon: Icons.delete_outline_rounded,
        destructive: true,
        loading: _busy,
        // Sin saber cuánto se pierde, no se borra.
        onConfirm: impact == null ? null : _delete,
      ),
      children: [
        Text(l10n.horseDeleteHint, style: AppText.small.copyWith(color: context.colors.muted)),
        if (_loadFailure != null) AppLoadFailure(state: _loadFailure!, onRetry: _load),
        if (_error != null) ...[const SizedBox(height: AppSpace.m), AppErrorMessage(text: _error!)],
      ],
    );
  }
}

// Compartir por enlace (solo el Owner): el nivel en hoja, el enlace de 72 h, copiar y compartir. Pide red: sin red lo dice,
// nunca muestra un enlace muerto (360, 4.6).
Future<void> showShareSheet(BuildContext context, HorseItem item) => showAppSheet<void>(
  context: context,
  builder: (_) => _ShareSheet(item: item),
);

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({required this.item});

  final HorseItem item;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  AccessLevel _level = AccessLevel.guest;
  ShareLink? _link;
  String? _error;
  bool _busy = false;

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final link = await ref.read(horsesApiProvider).createShareLink(widget.item.id, _level);
      if (mounted) {
        setState(() {
          _busy = false;
          _link = link;
        });
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = horseFailure(AppLocalizations.of(context), failure, ref.read(connectivityProvider));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final name = horseName(l10n, widget.item.name);
    final link = _link;
    return AppSheetBody(
      title: l10n.horseShareTitle(name),
      message: l10n.horseShareMessage,
      leading: const AppSheetIcon(Icons.ios_share_rounded),
      children: [
        AppSegmented<AccessLevel>(
          options: [
            for (final level in const [AccessLevel.guest, AccessLevel.trainer, AccessLevel.owner])
              (level, accessIcon(level), accessLabel(l10n, level)),
          ],
          value: _level,
          // Otro nivel, otro enlace.
          onChanged: (level) => setState(() {
            _level = level;
            _link = null;
          }),
        ),
        const SizedBox(height: AppSpace.s),
        Text(l10n.horseShareLevels, style: AppText.small.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.l),
        if (link == null)
          AppButton(label: l10n.horseShareCreate, icon: Icons.link_rounded, loading: _busy, onPressed: _create)
        else ...[
          SelectableText(link.url, style: AppText.body.copyWith(color: colors.ink)),
          if (link.expiresAt != null) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              l10n.horseShareExpires(dateTime(context, link.expiresAt!)),
              style: AppText.small.copyWith(color: colors.muted),
            ),
          ],
          const SizedBox(height: AppSpace.m),
          AppButtonPair(
            secondary: AppButton(
              label: l10n.horseShareCopy,
              icon: Icons.copy_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: link.url));
                // Copiar es el último paso: se cierra la hoja para que el aviso se vea (la hoja lo tapaba; Luis, 16-Dic).
                if (!context.mounted) return;
                showAppToast(context, l10n.horseShareCopied);
                Navigator.of(context).pop();
              },
            ),
            primary: AppButton(
              label: l10n.horseShareSend,
              icon: Icons.ios_share_rounded,
              onPressed: () => SharePlus.instance.share(
                ShareParams(text: l10n.horseShareText(name, accessLabel(l10n, link.level), link.url)),
              ),
            ),
          ),
        ],
        if (_error != null) ...[const SizedBox(height: AppSpace.m), AppErrorMessage(text: _error!)],
      ],
    );
  }
}

// La estrella, en la tarjeta y en la ficha. Se guarda al instante en el teléfono y se confirma con el aviso corto, como toda acción
// hecha: «Agregado a favoritos» o «Quitado de favoritos», con red o sin ella. Al usuario le importa que el cambio quedó hecho, no si
// ya subió: la sincronía es cosa de la app (Luis, 8-Dic).
Future<void> toggleFavorite(BuildContext context, WidgetRef ref, HorseItem item) async {
  final l10n = AppLocalizations.of(context);
  final next = !item.isFavorite;
  await ref.read(horsesActionsProvider).setFavorite(item.id, next);
  if (!context.mounted) return;
  showAppToast(
    context,
    next ? l10n.horseFavoriteAdded : l10n.horseFavoriteRemoved,
    icon: next ? Icons.star_rounded : Icons.star_border_rounded,
  );
}
