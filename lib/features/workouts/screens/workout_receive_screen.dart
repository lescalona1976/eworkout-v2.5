import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../core/network/load_state.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_async_view.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_button_pair.dart';
import '../../../design/widgets/app_error_message.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../horses/horse_labels.dart';
import '../../legacy/legacy_values.dart';
import '../workout_labels.dart';
import '../workout_models.dart';
import '../workouts_api.dart';
import '../workouts_providers.dart';
import '../workouts_repository.dart';

// Recibir un trabajo por enlace (04-TRABAJOS 4.7b; maqueta del 14-Dic, aprobada con «pantalla» y «abrir directo»). Si ya lo veo
// (lo creé, soy Owner o Trainer, es de mi ventana de Guest, o ya lo había agregado), abre Trabajos en ese trabajo sin preguntar.
// Si no, la misma pantalla de «Te compartieron un caballo»: lo que verá y «Agregar». Nada se agrega al abrir. El bloqueado no
// puede agregarlo (decisión 2) y el Guest agrega como compartido uno de antes de su entrada (decisión 1).
final workoutSharePreviewProvider = FutureProvider.autoDispose.family<WorkoutSharePreview, String>(
  (ref, code) => ref.watch(workoutsApiProvider).previewShare(code),
);

class WorkoutReceiveScreen extends ConsumerStatefulWidget {
  const WorkoutReceiveScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<WorkoutReceiveScreen> createState() => _WorkoutReceiveScreenState();
}

class _WorkoutReceiveScreenState extends ConsumerState<WorkoutReceiveScreen> {
  bool _busy = false;
  bool _opening = false;
  String? _error;

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.home);

  // Abre Trabajos en ese trabajo, sin filtros que lo escondan. Si todavía no llegó al teléfono, la sincronía lo trae y el
  // carrusel lo sigue por su id.
  void _open(String idWorkout) {
    ref.read(workoutFilterProvider.notifier).clear();
    ref.read(syncControllerProvider.notifier).kick();
    context.go(AppRoutes.workoutsOf(id: idWorkout));
  }

  Future<void> _accept(WorkoutSharePreview preview) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(workoutsApiProvider).acceptShare(widget.code);
      final idUser = ref.read(sessionProvider).user?.id;
      final received = result['received'];
      // Lo que respondió el servidor entra ya al teléfono; la sincronía lo mantiene al día.
      if (result['outcome'] == 'added' && received is Map && idUser != null) {
        await ref.read(workoutsRepositoryProvider).addReceived(idUser, Map<String, dynamic>.from(received));
      }
      if (!mounted) return;
      if (result['outcome'] == 'added') showAppToast(context, l10n.workoutReceiveAdded);
      _open(preview.idWorkout);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      if (failure.code == 'SHARE_LINK_NOT_FOUND') {
        ref.invalidate(workoutSharePreviewProvider(widget.code));
        return setState(() => _busy = false);
      }
      setState(() {
        _busy = false;
        _error = failure.code == 'ACCESS_BLOCKED'
            ? l10n.workoutReceiveBlocked(horseName(l10n, preview.horseName ?? ''))
            : horseFailure(l10n, failure, ref.read(connectivityProvider));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preview = ref.watch(workoutSharePreviewProvider(widget.code));
    final failure = preview.error;
    // Ya lo veo: directo al trabajo, sin aviso (maqueta, marco 1).
    final data = preview.value;
    if (data != null && data.outcome == 'open' && !_opening) {
      _opening = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open(data.idWorkout);
      });
    }
    return AppFormPage(
      title: l10n.workoutReceiveTitle,
      subtitle: data == null || data.sharedBy.isEmpty || data.outcome == 'open'
          ? null
          : l10n.shareReceiveFrom(data.sharedBy),
      backLabel: l10n.back,
      onBack: _leave,
      children: [
        if (failure is ApiFailure && failure.kind == FailureKind.api)
          AppStateMessage(
            icon: Icons.link_off_rounded,
            title: l10n.workoutReceiveNotFound,
            body: l10n.workoutReceiveNotFoundBody,
          )
        else
          AppAsyncView(
            state: loadStateOf<WorkoutSharePreview>(preview, isEmpty: (_) => false),
            emptyMessage: l10n.workoutReceiveNotFound,
            onRetry: () => ref.invalidate(workoutSharePreviewProvider(widget.code)),
            builder: (context) => _opening ? const SizedBox.shrink() : _body(context, preview.requireValue),
          ),
      ],
    );
  }

  Widget _body(BuildContext context, WorkoutSharePreview data) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final blocked = data.outcome == 'blocked';
    final name = data.horseName == null ? l10n.workoutNoHorse : horseName(l10n, data.horseName!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpace.l),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            children: [
              const AppKarelisIcon(AppNavIcons.horse, size: AppSize.iconTile),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.title.copyWith(color: colors.ink)),
                    Text(receiveSummary(context, data), style: AppText.small.copyWith(color: colors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.l),
        for (final line in [
          l10n.workoutReceiveSee,
          l10n.workoutReceiveChose(data.sharedBy, receiveList(l10n, data.options)),
          l10n.workoutReceiveReadOnly,
          l10n.workoutReceiveNoAccess,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.xxs),
                  child: Icon(Icons.check_rounded, size: AppSize.iconSmall, color: colors.muted),
                ),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Text(line, style: AppText.body.copyWith(color: colors.ink)),
                ),
              ],
            ),
          ),
        // Guest, y el trabajo es de antes de su entrada (maqueta, marco 3): por qué no lo veía.
        if (data.outcome == 'before') ...[
          const SizedBox(height: AppSpace.m),
          AppMessage(text: l10n.workoutReceiveBefore(name)),
        ],
        // Bloqueado en el caballo (marco 4): aviso en rojo y «Agregar» apagado, como el enlace del caballo.
        if (blocked) ...[
          const SizedBox(height: AppSpace.m),
          AppMessage(text: l10n.workoutReceiveBlocked(name), kind: AppMessageKind.error),
        ],
        if (_error != null && !blocked) ...[const SizedBox(height: AppSpace.m), AppErrorMessage(text: _error!)],
        const SizedBox(height: AppSpace.xl),
        AppButtonPair(
          secondary: AppButton(
            label: l10n.shareReceiveLater,
            icon: Icons.close_rounded,
            variant: AppButtonVariant.outline,
            onPressed: _busy ? null : _leave,
          ),
          primary: AppButton(
            label: l10n.workoutReceiveAdd,
            icon: Icons.add_rounded,
            loading: _busy,
            onPressed: blocked ? null : () => _accept(data),
          ),
        ),
      ],
    );
  }
}

// «Lunes 7 dic 2026 · 5F en 1:01.60»: la fecha del lugar, la salida corta y el tiempo final.
String receiveSummary(BuildContext context, WorkoutSharePreview data) {
  final l10n = AppLocalizations.of(context);
  final date = workoutWhen(context, DateTime.tryParse(data.date.replaceFirst(' ', 'T')), utcOffset: data.utcOffset);
  final ms = legacyClock(data.workoutTime);
  if (ms == null || ms <= 0 || data.distance.isEmpty) return date;
  return l10n.workoutReceiveSummary(date, distanceShort(data.distance), formatLapTime(ms));
}

// Lo que eligió compartir: los parciales siempre; «Más información», fotos, videos y audios si se encendieron.
String receiveList(AppLocalizations l10n, WorkoutShareOptions options) {
  final parts = [
    l10n.workoutReceiveLaps,
    if (options.details) l10n.workoutReceiveDetails,
    if (options.photos) l10n.workoutReceivePhotos,
    if (options.videos) l10n.workoutReceiveVideos,
    if (options.audios) l10n.workoutReceiveAudios,
  ];
  if (parts.length == 1) return parts.first;
  return '${parts.sublist(0, parts.length - 1).join(', ')} ${l10n.workoutReceiveAnd} ${parts.last}';
}
