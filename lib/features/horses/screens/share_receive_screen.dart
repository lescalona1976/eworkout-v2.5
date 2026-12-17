import '../../../design/widgets/app_help_button.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';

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
import '../horse_labels.dart';
import '../horse_models.dart';
import '../horses_api.dart';
import '../horses_repository.dart';
import '../widgets/horse_widgets.dart';

// Recibir un caballo por enlace (360, 4.6; maqueta, entrega 1, cuadro 10): vista previa y «Aceptar», como eAuction. Al subir
// dice de qué nivel a cuál, y si ya lo tengo igual o mayor, «Ver caballo» (maqueta del aviso de subir de nivel, 14-Dic-2026). Nunca se
// agrega al abrir, nunca baja un nivel y nunca desbloquea (lo cuida el servidor). Sirve también para los enlaces viejos de la
// 2.3.1 (`?ref=`).
final sharePreviewProvider = FutureProvider.autoDispose.family<SharePreview, ShareToken>(
  (ref, token) => ref.watch(horsesApiProvider).previewShare(token),
);

class ShareReceiveScreen extends ConsumerStatefulWidget {
  const ShareReceiveScreen({super.key, required this.token});

  final ShareToken token;

  @override
  ConsumerState<ShareReceiveScreen> createState() => _ShareReceiveScreenState();
}

class _ShareReceiveScreenState extends ConsumerState<ShareReceiveScreen> {
  bool _busy = false;
  String? _error;

  void _leave() => context.go(AppRoutes.horses);

  // Ya lo tengo: si está en el teléfono, abre su ficha sin llamar al servidor (también sin red). Si todavía no llegó (por ejemplo,
  // con la primera sincronización a medias), lo trae aceptando, que en este caso no cambia nada en el servidor.
  Future<void> _view(SharePreview preview) async {
    final id = '${preview.horse['id'] ?? ''}';
    final idUser = ref.read(sessionProvider).user?.id;
    final local = id.isEmpty || idUser == null ? null : await ref.read(horsesRepositoryProvider).horse(idUser, id);
    if (!mounted) return;
    if (local == null) return _accept(preview);
    context.go(AppRoutes.horseDetail(id));
  }

  Future<void> _accept(SharePreview preview) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(horsesApiProvider).acceptShare(widget.token);
      final idUser = ref.read(sessionProvider).user?.id;
      Map<String, dynamic>? map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : null;
      // Lo que respondió el servidor entra ya al teléfono; la sincronía trae lo demás.
      if (idUser != null) {
        await ref.read(horsesRepositoryProvider).applyServer(idUser, map(result['horse']), map(result['access']));
      }
      ref.read(syncControllerProvider.notifier).kick();
      if (!mounted) return;
      final name = horseName(l10n, preview.horseName);
      final message = switch (result['outcome']) {
        'upgrade' => l10n.shareUpgraded(accessLabel(l10n, preview.level), name),
        'same' => l10n.shareSame(name),
        _ => l10n.shareAccepted(name),
      };
      showAppToast(context, message);
      final id = '${map(result['horse'])?['id'] ?? preview.horse['id'] ?? ''}';
      context.go(id.isEmpty ? AppRoutes.horses : AppRoutes.horseDetail(id));
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failure.code == 'ACCESS_BLOCKED'
            ? l10n.shareBlocked
            : horseFailure(l10n, failure, ref.read(connectivityProvider));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final preview = ref.watch(sharePreviewProvider(widget.token));
    final failure = preview.error;
    return AppFormPage(
      title: l10n.shareReceiveTitle,
      subtitle: preview.value == null || preview.value!.sharedBy.isEmpty
          ? null
          : l10n.shareReceiveFrom(preview.value!.sharedBy),
      action: AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.horseShare)),
      backLabel: l10n.back,
      onBack: _leave,
      children: [
        if (failure is ApiFailure && failure.kind == FailureKind.api)
          AppStateMessage(
            icon: Icons.link_off_rounded,
            title: failure.code == 'SHARE_LINK_EXPIRED' ? l10n.shareExpired : l10n.shareNotFound,
          )
        else
          AppAsyncView(
            state: loadStateOf<SharePreview>(preview, isEmpty: (_) => false),
            emptyMessage: l10n.shareNotFound,
            onRetry: () => ref.invalidate(sharePreviewProvider(widget.token)),
            builder: (context) {
              final data = preview.requireValue;
              final horse = data.horse;
              final summary = [
                genderLabel(l10n, HorseGender.parse(horse['gender'] as String?)),
                coatLabel(l10n, coatOf(horse['color'] as String?)),
              ].join(' · ');
              final blocked = data.outcome == 'blocked';
              final expired = data.outcome == 'expired';
              final same = data.outcome == 'same';
              final current = data.myAccess;
              final name = horseName(l10n, data.horseName);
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
                              Text(horseName(l10n, data.horseName), style: AppText.title.copyWith(color: colors.ink)),
                              Text(summary, style: AppText.small.copyWith(color: colors.muted)),
                              if (pedigree(l10n, horse['sire'] as String?, horse['dame'] as String?) case final text?)
                                Text(text, style: AppText.small.copyWith(color: colors.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.l),
                  Text(
                    l10n.shareReceiveAs(accessLabel(l10n, data.level)),
                    style: AppText.title.copyWith(color: colors.ink),
                  ),
                  Text(accessHint(l10n, data.level), style: AppText.small.copyWith(color: colors.muted)),
                  if (blocked || expired || same) ...[
                    const SizedBox(height: AppSpace.m),
                    AppMessage(
                      text: blocked
                          ? l10n.shareBlocked
                          : expired
                          ? l10n.shareExpired
                          : current == null
                          ? l10n.shareSame(name)
                          : l10n.shareSameNotice(name, accessLabel(l10n, current)),
                      kind: blocked || expired ? AppMessageKind.error : AppMessageKind.info,
                    ),
                  ],
                  // Sube: de qué nivel a cuál, antes de tocar «Aceptar» (maqueta del 14-Dic, marcos 2 y 6).
                  if (data.outcome == 'upgrade' && current != null) ...[
                    const SizedBox(height: AppSpace.m),
                    AppMessage(
                      text: l10n.shareUpgradeNotice(name, accessLabel(l10n, current), accessLabel(l10n, data.level)),
                      footer: Wrap(
                        spacing: AppSpace.s,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AccessBadge(level: current),
                          Icon(Icons.arrow_forward_rounded, size: AppSize.iconSmall, color: colors.muted),
                          AccessBadge(level: data.level),
                        ],
                      ),
                    ),
                  ],
                  if (_error != null) ...[const SizedBox(height: AppSpace.m), AppErrorMessage(text: _error!)],
                  const SizedBox(height: AppSpace.xl),
                  AppButtonPair(
                    secondary: AppButton(
                      label: l10n.shareReceiveLater,
                      icon: Icons.close_rounded,
                      variant: AppButtonVariant.outline,
                      onPressed: _busy ? null : _leave,
                    ),
                    // Si ya lo tengo con ese nivel o uno mayor, aceptar no cambia nada: el botón abre su ficha (marco 4).
                    primary: same
                        ? AppButton(
                            label: l10n.shareViewHorse,
                            icon: Icons.arrow_forward_rounded,
                            loading: _busy,
                            onPressed: () => _view(data),
                          )
                        : AppButton(
                            label: l10n.shareReceiveAccept,
                            icon: Icons.check_rounded,
                            loading: _busy,
                            onPressed: blocked || expired ? null : () => _accept(data),
                          ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}
