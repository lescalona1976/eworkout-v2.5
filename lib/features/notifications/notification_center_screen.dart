import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';
import '../../core/api/api_failure.dart';
import '../../core/api/failure_messages.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/network/load_state.dart';
import '../../core/session/session_controller.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_async_view.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_form_page.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_network_image.dart';
import '../../design/widgets/app_segmented.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_swipe_action.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workout_models.dart';
import '../workouts/workouts_providers.dart';
import 'notifications_api.dart';
import 'notifications_providers.dart';
import 'open_notification.dart';
import 'push_service.dart';

// La bandeja «Notificaciones» (tramo 3c; 360_BANDEJA_20261211; maqueta aprobada el 11-Dic), el centro de avisos de eAuction 2.0
// (`notification_center_screen.dart`) con lo que la 2.3.1 tenía y sí servía:
// - Activas y Archivadas, de 50 en 50 al bajar; «Marcar todas» arriba, apagado si no queda nada sin leer.
// - Cada aviso con el ícono de su tipo (Karelis), el texto en el idioma de la app, el caballo, la fecha del trabajo y, si el
//   trabajo ya está en el teléfono, su distancia. Sin leer: punto y fondo suave.
// - Tocar marca leído y abre lo mismo que el push (`openWorkoutNotice`); uno del panel abre una hoja con el texto y su foto.
// - Deslizar archiva con «Deshacer»; en Archivadas, recupera.
// - Solo en línea (abierto 4): sin red, el mensaje de eAuction. Al volver la red, se vuelve a pedir.
class NotificationCenterScreen extends ConsumerStatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  ConsumerState<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends ConsumerState<NotificationCenterScreen> {
  bool _archived = false;
  final List<AppNotification> _items = [];
  int _page = 0;
  int _total = 0;
  int _unread = 0;
  bool _loading = false;
  ApiFailure? _error;
  // Cada pedido lleva su número: el de una pestaña que ya se dejó no pisa la lista nueva.
  int _request = 0;

  NotificationsApi get _api => ref.read(notificationsApiProvider);

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading && !reset) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _items.clear();
        _page = 0;
        _total = 0;
      }
    });
    try {
      final page = await _api.list(archived: _archived, page: _page + 1);
      if (!mounted || request != _request) return;
      setState(() {
        _items.addAll(page.items);
        _page++;
        _total = page.total;
        _unread = page.unread;
        _loading = false;
      });
    } on ApiFailure catch (failure) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _error = failure;
      });
    }
  }

  String _failureText(ApiFailure failure) {
    final l10n = AppLocalizations.of(context);
    return failureMessage(l10n, failure, network: ref.read(connectivityProvider)) ?? l10n.errorGeneric;
  }

  Future<void> _open(AppNotification item) async {
    final index = _items.indexOf(item);
    if (!item.read && index >= 0) {
      setState(() {
        _items[index] = item.asRead();
        _unread = _unread > 0 ? _unread - 1 : 0;
      });
      // Sin esperar: abrir no depende del API.
      unawaited(markNoticeRead(ref, item.id));
    }
    final message = item.message;
    if (!message.known) {
      await _showGeneral(item);
      return;
    }
    await openWorkoutNotice(
      ref,
      ref.read(routerProvider),
      message,
      stillHere: () => mounted && ref.read(sessionProvider).isSignedIn,
    );
  }

  // Un aviso del panel: el texto completo y la foto, si la trae (maqueta, cuadro 5). En la 2.3.1 no hacía nada.
  Future<void> _showGeneral(AppNotification item) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final photo = item.photoUrl;
    return showAppSheet<void>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: item.title.isNotEmpty ? item.title : l10n.notifTypeGeneral,
        message: _whenLong(item.sentAt),
        leading: const AppSheetIcon(Icons.notifications_none_rounded),
        footer: AppButton(
          label: l10n.close,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheetContext).pop(),
        ),
        children: [
          if (item.body.isNotEmpty) Text(item.body, style: AppText.body.copyWith(color: colors.ink)),
          if (photo != null) ...[
            const SizedBox(height: AppSpace.m),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: AppNetworkImage(photo, semanticLabel: item.title),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _readAll() async {
    final l10n = AppLocalizations.of(context);
    try {
      await _api.markAllRead();
      ref.invalidate(unreadNotificationsProvider);
      if (!mounted) return;
      setState(() {
        for (var i = 0; i < _items.length; i++) {
          _items[i] = _items[i].asRead();
        }
        _unread = 0;
      });
      showAppToast(context, l10n.notifAllRead);
    } on ApiFailure catch (failure) {
      if (mounted) showAppToast(context, _failureText(failure), icon: Icons.error_outline_rounded, long: true);
    }
  }

  // Archivar no borra: el aviso corto ofrece «Deshacer». En Archivadas, deslizar recupera.
  Future<void> _move(AppNotification item) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _items.remove(item);
      _total = _total > 0 ? _total - 1 : 0;
      if (!_archived && !item.read) _unread = _unread > 0 ? _unread - 1 : 0;
    });
    try {
      if (_archived) {
        await _api.restore(item.id);
        if (mounted) showAppToast(context, l10n.notifRestored);
      } else {
        await _api.archive(item.id);
        if (mounted) {
          showAppToast(
            context,
            l10n.notifArchivedDone,
            icon: Icons.archive_outlined,
            actionLabel: l10n.notifUndo,
            onAction: () => _undo(item),
          );
        }
      }
      ref.invalidate(unreadNotificationsProvider);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      showAppToast(context, _failureText(failure), icon: Icons.error_outline_rounded, long: true);
      _load(reset: true);
    }
  }

  Future<void> _undo(AppNotification item) async {
    try {
      await _api.restore(item.id);
      ref.invalidate(unreadNotificationsProvider);
    } on ApiFailure catch (failure) {
      if (mounted) showAppToast(context, _failureText(failure), icon: Icons.error_outline_rounded, long: true);
    }
    if (mounted) _load(reset: true);
  }

  String get _locale => Localizations.localeOf(context).toString();

  // A la derecha de la fila: la hora si es de hoy, «ayer», o el día (maqueta, cuadro 2).
  String _when(DateTime? at) {
    if (at == null) return '';
    final local = at.toLocal();
    final today = DateUtils.dateOnly(DateTime.now());
    final days = today.difference(DateUtils.dateOnly(local)).inDays;
    if (days == 0) return DateFormat.jm(_locale).format(local);
    if (days == 1) return AppLocalizations.of(context).notifYesterday;
    return DateFormat.MMMd(_locale).format(local);
  }

  String? _whenLong(DateTime? at) {
    if (at == null) return null;
    final local = at.toLocal();
    return '${DateFormat.yMMMEd(_locale).format(local)}, ${DateFormat.jm(_locale).format(local)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    // Los trabajos que ya están en el teléfono: de ahí sale la distancia de «terminó» (el payload no la trae).
    final workouts = {for (final item in ref.watch(calendarProvider).value ?? const <WorkoutItem>[]) item.id: item};
    // Sin red se ve el mensaje; al volver, se pide de nuevo.
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (next == NetworkStatus.online && previous != NetworkStatus.online && _error != null) _load(reset: true);
    });

    return AppFormPage(
      title: l10n.notifTitle,
      subtitle: _archived || _error != null ? null : l10n.notifUnread(_unread),
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      action: _archived
          ? null
          : AppIconButton(
              icon: Icons.done_all_rounded,
              semanticLabel: l10n.notifReadAll,
              onPressed: _unread > 0 && _error == null ? _readAll : null,
            ),
      onNearEnd: () {
        if (!_loading && _error == null && _items.length < _total) _load();
      },
      children: [
        AppSegmented<bool>(
          options: [
            (false, Icons.notifications_none_rounded, l10n.notifActive),
            (true, Icons.archive_outlined, l10n.notifArchivedTab),
          ],
          value: _archived,
          onChanged: (value) {
            if (value == _archived) return;
            setState(() => _archived = value);
            _load(reset: true);
          },
        ),
        const SizedBox(height: AppSpace.l),
        // Sin red o sin servidor, el mismo mensaje de «Mis dispositivos», con reintentar.
        if (_error != null && _items.isEmpty)
          AppLoadFailure(state: loadStateOfError(_error), onRetry: () => _load(reset: true))
        else if (_items.isEmpty && !_loading)
          Text(
            _archived ? l10n.notifEmptyArchived : l10n.notifEmpty,
            style: AppText.small.copyWith(color: colors.muted),
          )
        else if (_items.isNotEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              border: Border.all(color: colors.line),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: Column(
                children: [
                  for (final (index, item) in _items.indexed) ...[
                    if (index > 0) Divider(height: AppSize.hairline, thickness: AppSize.hairline, color: colors.line),
                    AppSwipeAction(
                      id: '${_archived ? 'a' : 'n'}-${item.id}',
                      icon: _archived ? Icons.unarchive_outlined : Icons.archive_outlined,
                      label: _archived ? l10n.notifRestore : l10n.notifArchive,
                      onSwiped: () => _move(item),
                      child: _NotificationTile(
                        item: item,
                        title: _title(l10n, item),
                        detail: _detail(item, workouts[item.message.workoutId]),
                        when: _when(item.sentAt),
                        onTap: () => _open(item),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(AppSpace.l),
            child: Center(child: AppSpinner(size: AppSpinnerSize.medium)),
          ),
      ],
    );
  }

  // «Karla Mora agendó un trabajo», como el aviso corto del push; lo del panel, con su título.
  String _title(AppLocalizations l10n, AppNotification item) {
    final message = item.message;
    if (!message.known) return item.title.isNotEmpty ? item.title : l10n.notifTypeGeneral;
    final who = message.byName.isEmpty ? l10n.pushSomeone : message.byName;
    return message.type == PushType.scheduled ? l10n.pushScheduledBy(who) : l10n.pushExecutedBy(who);
  }

  // «Bravo Real · sáb 12, 6:30 a. m. · 4F»: el caballo, la hora del trabajo (la del lugar) y la distancia si ya está aquí.
  String _detail(AppNotification item, WorkoutItem? workout) {
    final message = item.message;
    if (!message.known) return item.body;
    final date = message.date;
    return [
      if (message.horseName.isNotEmpty) message.horseName,
      if (date != null) '${DateFormat.MMMEd(_locale).format(date)}, ${DateFormat.jm(_locale).format(date)}',
      if (message.type == PushType.executed && workout != null && workoutStart(workout).isNotEmpty)
        workoutStart(workout),
    ].join(' · ');
  }
}

// La fila de un aviso, como la maqueta: el punto y el fondo suave mientras no se lee, el ícono de su tipo, el texto y cuándo
// llegó.
class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.title,
    required this.detail,
    required this.when,
    required this.onTap,
  });

  final AppNotification item;
  final String title;
  final String detail;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final glyph = switch (item.message.known ? item.message.type : '') {
      PushType.executed => const AppKarelisIcon(AppNavIcons.chronometer, size: AppSize.iconXl),
      PushType.scheduled => const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconXl),
      _ => Icon(Icons.notifications_none_rounded, color: colors.primary, size: AppSize.iconXl),
    };
    return Semantics(
      button: true,
      label: [title, detail, if (!item.read) l10n.notifUnreadOne, when].where((part) => part.isNotEmpty).join(', '),
      excludeSemantics: true,
      child: Material(
        color: item.read ? colors.card : colors.surfaceLow,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.ms, vertical: AppSpace.m),
            child: Row(
              children: [
                // Leído, el lugar del punto queda vacío: los íconos siguen alineados.
                SizedBox.square(
                  dimension: AppSize.unreadDot,
                  child: item.read
                      ? null
                      : DecoratedBox(
                          key: const ValueKey('notif-unread-dot'),
                          decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                        ),
                ),
                const SizedBox(width: AppSpace.s),
                Container(
                  width: AppSize.control,
                  height: AppSize.control,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                  ),
                  child: glyph,
                ),
                const SizedBox(width: AppSpace.ms),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.link.copyWith(color: colors.ink)),
                      if (detail.isNotEmpty)
                        Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.small.copyWith(color: colors.muted),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s),
                Text(when, style: AppText.label.copyWith(color: colors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
