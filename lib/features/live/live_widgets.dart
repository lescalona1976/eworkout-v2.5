import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../design/tokens.dart';
import '../../design/track_tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_pick_chip.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_text_fit.dart';
import '../../l10n/app_localizations.dart';
import '../horses/horse_actions.dart';
import '../horses/horse_labels.dart';
import '../horses/horse_models.dart';
import 'live_api.dart';
import 'live_now.dart';

// Las piezas del en vivo (fase 7; `maqueta_en_vivo_entrega1_20261212.html`).

const liveIcon = Icons.sensors_rounded;

/// El botón «EN VIVO» junto al clima (cuadros 4 a 6): apagado, con contorno; encendido, rojo y con cuántos miran. Mide 28 de alto y
/// el toque ocupa 38 (Luis, 12-Dic).
class LiveButton extends StatelessWidget {
  const LiveButton({super.key, required this.on, required this.viewers, required this.onPressed});

  final bool on;
  final int viewers;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = on
        ? AppPalette.white
        : dark
        ? AppPalette.liveSoft
        : AppPalette.live;
    final text = AppText.counter.copyWith(color: ink);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: on ? '${l10n.liveButton}, ${l10n.liveWatching(viewers)}' : l10n.liveButtonOff,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          height: AppSize.control,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: AppSize.liveButton,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.ms),
              decoration: BoxDecoration(
                color: on ? AppPalette.live : context.colors.card,
                borderRadius: BorderRadius.circular(AppRadius.plate),
                border: Border.all(color: on ? AppPalette.live : ink, width: AppSize.borderWidth),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(liveIcon, size: AppSize.iconS, color: ink),
                  const SizedBox(width: AppSpace.xs),
                  Text(l10n.liveButton, style: text),
                  if (on) ...[
                    const SizedBox(width: AppSpace.s),
                    Icon(Icons.visibility_outlined, size: AppSize.iconS, color: ink),
                    const SizedBox(width: AppSpace.xxs),
                    Text('$viewers', style: text),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La marca del visor: «EN VIVO» en rojo o «TERMINÓ» en gris.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key, this.ended = false});

  final bool ended;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final ink = ended ? colors.muted : AppPalette.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xs),
      decoration: BoxDecoration(
        color: ended ? colors.surfaceHigh : AppPalette.live,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!ended) ...[Icon(Icons.circle, size: AppSize.unreadDot, color: ink), const SizedBox(width: AppSpace.xs)],
          Text(ended ? l10n.liveEndedBadge : l10n.liveButton, style: AppText.counter.copyWith(color: ink)),
        ],
      ),
    );
  }
}

/// La marca sobre la cámara (cuadro 8): sale en el video. En vertical, solo con el número, para que quepa junto al logo.
class LiveCameraTag extends StatelessWidget {
  const LiveCameraTag({super.key, required this.viewers, required this.compact});

  final int viewers;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = ChronoText.cameraNote.copyWith(color: CameraOverlayColors.ink, fontWeight: FontWeight.w800);
    return DecoratedBox(
      decoration: BoxDecoration(color: AppPalette.live, borderRadius: BorderRadius.circular(AppRadius.field)),
      child: Padding(
        padding: CameraOverlaySize.scrimPadding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.circle, size: AppSize.unreadDot, color: CameraOverlayColors.ink),
            const SizedBox(width: AppSpace.xs),
            Text(compact ? '${l10n.liveButton} · $viewers' : l10n.liveWithWatching(viewers), style: style),
          ],
        ),
      ),
    );
  }
}

/// Apagar (cuadro 7): true si se deja de transmitir.
Future<bool> confirmStopLive(BuildContext context, {required int viewers, required bool timing}) async {
  final l10n = AppLocalizations.of(context);
  final stop = await showAppSheet<bool>(
    context: context,
    builder: (sheet) => AppSheetBody(
      title: l10n.liveStopTitle,
      message: l10n.liveStopWatching(viewers),
      leading: const AppSheetIcon(liveIcon, destructive: true),
      children: [
        Text(
          timing ? l10n.liveStopBody : l10n.liveStopBodyReady,
          style: AppText.body.copyWith(color: sheet.colors.ink),
        ),
        const SizedBox(height: AppSpace.m),
        AppButton(
          label: l10n.liveStopConfirm,
          icon: Icons.stop_circle_outlined,
          variant: AppButtonVariant.danger,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.liveStopKeep,
          icon: liveIcon,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
      ],
    ),
  );
  return stop ?? false;
}

/// Nadie más tiene acceso a esos caballos (cuadro 5): lo explica y, si puedo, ofrece compartir el caballo.
Future<void> showLiveNoAudience(BuildContext context, {required HorseItem? shareable}) async {
  final l10n = AppLocalizations.of(context);
  final share = await showAppSheet<bool>(
    context: context,
    builder: (sheet) => AppSheetBody(
      title: l10n.liveNoAudienceTitle,
      message: l10n.liveNoAudienceBody,
      leading: const AppSheetIcon(liveIcon),
      children: [
        if (shareable != null)
          AppButton(
            label: l10n.liveNoAudienceShare,
            icon: Icons.ios_share_rounded,
            onPressed: () => Navigator.of(sheet).pop(true),
          )
        else
          Text(l10n.liveNoAudienceAsk, style: AppText.body.copyWith(color: sheet.colors.ink)),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.close,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
      ],
    ),
  );
  if ((share ?? false) && shareable != null && context.mounted) await showShareSheet(context, shareable);
}

/// Sin caballo no hay a quién transmitir: true si quiere elegir uno.
Future<bool> showLiveNoHorse(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppConfirmSheet(
    context: context,
    title: l10n.liveNoHorseTitle,
    message: l10n.liveNoHorseBody,
    icon: liveIcon,
    confirmLabel: l10n.liveNoHorsePick,
    confirmIcon: Icons.check_rounded,
    cancelLabel: l10n.cancel,
  );
}

/// Los nombres de los caballos: «Luna Tormenta + Bravo Real».
String liveHorseNames(AppLocalizations l10n, LiveView live) =>
    [for (final horse in live.horses) horseName(l10n, horse.name)].join(' + ');

/// Pregunta cada 15 s quién transmite («En vivo ahora»), mientras el cronómetro en reposo está a la vista. No ocupa lugar: lo que
/// encuentra lo muestra [LiveNowChip].
class LiveNowPoller extends ConsumerStatefulWidget {
  const LiveNowPoller({super.key});

  static const every = Duration(seconds: 15);

  @override
  ConsumerState<LiveNowPoller> createState() => _LiveNowPollerState();
}

class _LiveNowPollerState extends ConsumerState<LiveNowPoller> {
  Timer? _timer;
  bool _visible = false;
  bool _foreground = true;
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onStateChange: (state) {
      _foreground = state == AppLifecycleState.resumed;
      _sync();
    },
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  // Solo con la pestaña a la vista y la app abierta.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    _sync();
  }

  void _sync() {
    final wanted = _visible && _foreground;
    if (wanted && _timer == null) {
      _timer = Timer.periodic(LiveNowPoller.every, (_) => _refresh());
      // Consultar cambia el provider: después de construir.
      scheduleMicrotask(_refresh);
    } else if (!wanted) {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _refresh() {
    if (mounted) unawaited(ref.read(liveNowProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// «En vivo ahora: 1», entre los botones de arriba del cronómetro (maqueta del reloj, 13-Dic): las transmisiones de otros que puedo
/// ver. Abre la hoja con la lista.
class LiveNowChip extends StatelessWidget {
  const LiveNowChip({super.key, required this.count});

  final int count;

  Future<void> _open(BuildContext context) async {
    final id = await showAppSheet<String>(context: context, builder: (_) => const LiveNowSheet());
    if (id != null && context.mounted) unawaited(context.push(AppRoutes.live(id)));
  }

  @override
  Widget build(BuildContext context) => AppNoticeChip(
    leading: const Icon(liveIcon, size: AppSize.iconM, color: AppPalette.live),
    label: AppLocalizations.of(context).liveNowCount(count),
    fill: context.colors.card,
    line: AppPalette.live,
    onTap: () => unawaited(_open(context)),
  );
}

/// La hoja de quién transmite: tocar uno lo devuelve para abrir su visor. Si todos terminan, se cierra.
class LiveNowSheet extends ConsumerWidget {
  const LiveNowSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    ref.listen(liveNowProvider, (_, next) {
      if (next.isEmpty && (ModalRoute.of(context)?.isCurrent ?? false)) Navigator.of(context).pop();
    });
    return AppSheetBody(
      title: l10n.liveNowTitle,
      message: l10n.liveNowHint,
      leading: const AppSheetIcon(liveIcon),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpace.s),
          decoration: BoxDecoration(
            color: colors.surfaceMid,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppPalette.live, width: AppSize.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final live in ref.watch(liveNowProvider)) _LiveNowRow(live: live)],
          ),
        ),
      ],
    );
  }
}

class _LiveNowRow extends StatelessWidget {
  const _LiveNowRow({required this.live});

  final LiveView live;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    // Con la letra grande, la marca va debajo: al lado no dejaba leer el nombre.
    final large = hasLargeText(context);
    final names = liveHorseNames(l10n, live);
    final by = live.createdByName.isEmpty ? '' : l10n.liveTimedBy(live.createdByName);
    return Semantics(
      button: true,
      label: [names, by].where((part) => part.isNotEmpty).join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(live.id),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.control),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppWordText(
                      names,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: colors.ink),
                    ),
                    if (by.isNotEmpty) Text(by, style: AppText.small.copyWith(color: colors.muted)),
                    if (large)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpace.xs),
                        child: LiveBadge(),
                      ),
                  ],
                ),
              ),
              if (!large) const LiveBadge(),
              Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
