import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../l10n/app_localizations.dart';
import '../../tokens.dart';
import '../app_button.dart';
import '../app_message.dart';
import '../app_sheet.dart';
import '../app_spinner.dart';

// Copiado de eAuction 2.0 (8-Dic, Luis: los videos dentro de la app, como allá), con el dorado en lugar del azul.
// El reproductor de la app (opción recomendada, Luis 11-Nov, maqueta https://claude.ai/artifact/XEdfbF7o5Krw8rnbf9zdtB):
// propio, sobre `video_player` (el oficial de Flutter), en lugar de Chewie, que usaba la 1.0 (`videoview.dart`).
// Conserva lo de la 1.0: no arranca solo, controles, silencio, velocidad, pantalla completa y reintento. Agrega atrás
// y adelante una décima de segundo, para revisar cada paso de la marcha.
class AppVideoPlayer extends StatefulWidget {
  const AppVideoPlayer({
    super.key,
    required this.source,
    this.isFile = false,
    this.title,
    this.onOpenElsewhere,
    this.onPlay,
    this.autoplay = false,
    this.onEnded,
    this.failedMessage,
  });

  // La URL del video, o la ruta en el teléfono si `isFile` (lo tuyo que todavía no se subió).
  final String source;
  final bool isFile;
  // Arriba en la pantalla completa.
  final String? title;
  // Si no se puede reproducir: abrirlo fuera (el navegador de la app).
  final VoidCallback? onOpenElsewhere;
  // Cada vez que arranca (le diste play): «lo que ya viste» (27-Nov). Desmarcado, vuelve a marcar en el próximo play.
  final VoidCallback? onPlay;
  // La ayuda (maqueta de la ayuda, 9-Dic): arranca sola al abrir y avisa al terminar, para ofrecer el siguiente video.
  final bool autoplay;
  final VoidCallback? onEnded;
  // El aviso cuando no carga; si no, el general.
  final String? failedMessage;

  // Los formatos que el iPhone no reproduce (3 videos WEBM en `eauction_test`).
  static bool canPlay(String source) => !(Platform.isIOS && source.toLowerCase().split('?').first.endsWith('.webm'));

  @override
  State<AppVideoPlayer> createState() => AppVideoPlayerState();
}

class AppVideoPlayerState extends State<AppVideoPlayer> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _wasPlaying = false;
  bool _playWhenReady = false;
  bool _ended = false;
  final _frame = GlobalKey();

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (!AppVideoPlayer.canPlay(widget.source)) return;
    final controller = widget.isFile
        ? VideoPlayerController.file(File(widget.source))
        : VideoPlayerController.networkUrl(Uri.parse(widget.source));
    controller.addListener(() {
      final value = controller.value;
      final playing = value.isPlaying;
      if (playing && !_wasPlaying) widget.onPlay?.call();
      _wasPlaying = playing;
      // Terminó: una sola vez, hasta que vuelva a correr.
      final atEnd = value.isInitialized && value.duration > Duration.zero && value.position >= value.duration;
      if (atEnd && !playing && !_ended) {
        _ended = true;
        widget.onEnded?.call();
      } else if (!atEnd) {
        _ended = false;
      }
    });
    setState(() {
      _controller = controller;
      _failed = false;
    });
    try {
      await controller.initialize();
      if (widget.autoplay || _playWhenReady) await controller.play();
      if (mounted) setState(() {});
    } catch (error) {
      debugPrint('AppVideoPlayer._open => $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _retry() async {
    final old = _controller;
    _controller = null;
    await old?.dispose();
    await _open();
  }

  // Para quien lo contiene: detenerlo (al pasar a otro video) y tomar el cuadro actual (el lápiz).
  Future<void> pause() async {
    _playWhenReady = false;
    await _controller?.pause();
  }

  // Reproducir desde quien lo contiene (la ayuda, al pasar a este video); si aún carga, arranca al estar listo.
  Future<void> play() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      _playWhenReady = true;
      return;
    }
    await controller.play();
  }

  // Ver otra vez, desde el principio.
  Future<void> replay() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    await controller.seekTo(Duration.zero);
    await controller.play();
  }

  Future<ui.Image?> captureFrame() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return null;
    await controller.pause();
    await WidgetsBinding.instance.endOfFrame;
    final boundary = _frame.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final scale = controller.value.size.width / boundary.size.width;
    return boundary.toImage(pixelRatio: scale.clamp(1.0, 4.0));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = _controller;
    if (!AppVideoPlayer.canPlay(widget.source)) {
      return _Problem(message: l10n.videoUnsupported, onOpenElsewhere: widget.onOpenElsewhere);
    }
    if (_failed || (controller?.value.hasError ?? false)) {
      return _Problem(
        message: widget.failedMessage ?? l10n.videoLoadFailed,
        onRetry: _retry,
        onOpenElsewhere: widget.onOpenElsewhere,
      );
    }
    if (controller == null || !controller.value.isInitialized) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: AppPalette.night,
          child: Center(
            child: AppSpinner(size: AppSpinnerSize.large, color: AppPalette.white),
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: _VideoSurface(controller: controller, frameKey: _frame),
        ),
        VideoControls(
          controller: controller,
          onFullScreen: () => Navigator.of(context, rootNavigator: true).push(
            PageRouteBuilder<void>(
              opaque: true,
              pageBuilder: (_, _, _) => _FullScreenVideo(controller: controller, title: widget.title),
            ),
          ),
        ),
      ],
    );
  }
}

// El video con su relación de aspecto; tocarlo reproduce o pausa, y en pausa lleva el botón grande.
class _VideoSurface extends StatelessWidget {
  const _VideoSurface({required this.controller, this.frameKey});

  final VideoPlayerController controller;
  final Key? frameKey;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => controller.value.isPlaying ? controller.pause() : controller.play(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(key: frameKey, child: VideoPlayer(controller)),
                ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    if (value.isBuffering && value.isPlaying) {
                      return const Center(
                        child: AppSpinner(size: AppSpinnerSize.large, color: AppPalette.white),
                      );
                    }
                    if (value.isPlaying) return const SizedBox.shrink();
                    return Center(
                      child: Container(
                        width: AppSize.playButton,
                        height: AppSize.playButton,
                        decoration: const BoxDecoration(color: AppPalette.scrim, shape: BoxShape.circle),
                        child: const Icon(Icons.play_arrow_rounded, color: AppPalette.white, size: AppSize.iconXxl),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _clock(Duration d) {
  final minutes = d.inMinutes;
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String speedLabel(AppLocalizations l10n, double speed) =>
    speed == 1 ? '1×' : '${speed.toString().replaceAll('.', l10n.localeName.startsWith('es') ? ',' : '.')}×';

const videoSpeeds = [0.25, 0.5, 1.0, 1.5, 2.0];

// Los controles: la barra de avance con los tiempos, y abajo atrás, reproducir, adelante, velocidad, sonido y
// pantalla completa. `onDark` en la pantalla completa, sobre el video.
class VideoControls extends StatelessWidget {
  const VideoControls({
    super.key,
    required this.controller,
    this.onFullScreen,
    this.onDark = false,
    this.exitFullScreen,
  });

  final VideoPlayerController controller;
  final VoidCallback? onFullScreen;
  final bool onDark;
  final VoidCallback? exitFullScreen;

  // Una décima de segundo: un paso de la marcha a la vista.
  static const step = Duration(milliseconds: 100);

  Future<void> _seekBy(Duration delta) async {
    final value = controller.value;
    await controller.pause();
    var target = value.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (target > value.duration) target = value.duration;
    await controller.seekTo(target);
  }

  Future<void> _pickSpeed(BuildContext context) async {
    final speed = await showAppSheet<double>(
      context: context,
      builder: (_) => _SpeedSheet(current: controller.value.playbackSpeed),
    );
    if (speed != null) await controller.setPlaybackSpeed(speed);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final ink = onDark ? AppPalette.white : colors.ink;
    final muted = onDark ? AppPalette.onDarkSoft : colors.muted;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final total = value.duration.inMilliseconds;
        final at = value.position.inMilliseconds.clamp(0, total == 0 ? 0 : total);
        return Container(
          color: onDark ? null : colors.card,
          padding: const EdgeInsets.fromLTRB(AppSpace.m, AppSpace.xs, AppSpace.m, AppSpace.s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: onDark ? AppPalette.white : colors.primary,
                  inactiveTrackColor: onDark ? AppPalette.onDarkFaint : colors.line,
                  thumbColor: onDark ? AppPalette.white : colors.primary,
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                ),
                child: Semantics(
                  label: l10n.videoPosition,
                  child: Slider(
                    value: total == 0 ? 0 : at / total,
                    onChanged: total == 0
                        ? null
                        : (fraction) => controller.seekTo(Duration(milliseconds: (fraction * total).round())),
                  ),
                ),
              ),
              Row(
                children: [
                  Text(_clock(value.position), style: AppText.label.copyWith(color: ink)),
                  const Spacer(),
                  Text(_clock(value.duration), style: AppText.label.copyWith(color: muted)),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ControlButton(
                    label: l10n.videoStepBack,
                    icon: Icons.fast_rewind_rounded,
                    onDark: onDark,
                    onTap: () => _seekBy(-step),
                  ),
                  _ControlButton(
                    label: value.isPlaying ? l10n.videoPause : l10n.videoPlay,
                    icon: value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    onDark: onDark,
                    filled: true,
                    onTap: () => value.isPlaying ? controller.pause() : controller.play(),
                  ),
                  _ControlButton(
                    label: l10n.videoStepForward,
                    icon: Icons.fast_forward_rounded,
                    onDark: onDark,
                    onTap: () => _seekBy(step),
                  ),
                  _ControlButton(
                    label: l10n.videoSpeed,
                    icon: Icons.speed_rounded,
                    text: speedLabel(l10n, value.playbackSpeed),
                    onDark: onDark,
                    onTap: () => _pickSpeed(context),
                  ),
                  _ControlButton(
                    label: value.volume == 0 ? l10n.videoUnmute : l10n.videoMute,
                    icon: value.volume == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    onDark: onDark,
                    onTap: () => controller.setVolume(value.volume == 0 ? 1 : 0),
                  ),
                  if (exitFullScreen != null)
                    _ControlButton(
                      label: l10n.videoExitFullScreen,
                      icon: Icons.fullscreen_exit_rounded,
                      onDark: onDark,
                      onTap: exitFullScreen!,
                    )
                  else if (onFullScreen != null)
                    _ControlButton(
                      label: l10n.videoFullScreen,
                      icon: Icons.fullscreen_rounded,
                      onDark: onDark,
                      onTap: onFullScreen!,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.text,
    this.filled = false,
    this.onDark = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? text;
  final bool filled;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = onDark ? AppPalette.white : colors.primary;
    final ink = filled ? (onDark ? AppPalette.black : colors.onPrimary) : light;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      // Sin relleno, transparente: un `Material` sin color toma el fondo blanco del tema, y en la pantalla completa los
      // botones salían como cajas blancas con el ícono blanco encima (captura de Luis, 11-Nov).
      child: Material(
        color: filled ? light : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: filled ? BorderSide.none : BorderSide(color: onDark ? AppPalette.onDarkLine : colors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: text == null ? 0 : AppSpace.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: AppSize.iconSmall, color: ink),
                  if (text != null) ...[
                    const SizedBox(width: AppSpace.xxs),
                    Text(
                      text!,
                      style: AppText.chip.copyWith(color: ink, fontWeight: FontWeight.w700),
                    ),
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

class _SpeedSheet extends StatelessWidget {
  const _SpeedSheet({required this.current});

  final double current;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return AppSheetBody(
      title: l10n.videoSpeed,
      message: l10n.videoSpeedHint,
      leading: const AppSheetIcon(Icons.speed_rounded),
      children: [
        for (final speed in videoSpeeds)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s),
            child: Material(
              color: colors.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.tile),
                side: speed == current
                    ? BorderSide(color: colors.primary, width: AppSize.borderWidth)
                    : BorderSide.none,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.tile),
                onTap: () => Navigator.of(context).pop(speed),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSize.touch),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.ml),
                    child: Row(
                      children: [
                        Icon(Icons.speed_rounded, size: AppSize.iconSmall, color: colors.primary),
                        const SizedBox(width: AppSpace.m),
                        Expanded(
                          child: Text(
                            speed == 1 ? l10n.videoSpeedNormal : speedLabel(l10n, speed),
                            style: AppText.body.copyWith(color: colors.ink, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (speed == current)
                          Text(l10n.checkCurrent, style: AppText.label.copyWith(color: colors.primary)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        AppButton(
          label: l10n.cancel,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// Si no se puede reproducir: lo dice, y ofrece reintentar y abrirlo fuera.
class _Problem extends StatelessWidget {
  const _Problem({required this.message, this.onRetry, this.onOpenElsewhere});

  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenElsewhere;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppMessage(text: message),
          const SizedBox(height: AppSpace.l),
          if (onRetry != null) AppButton(label: l10n.videoRetry, icon: Icons.refresh_rounded, onPressed: onRetry),
          if (onOpenElsewhere != null) ...[
            const SizedBox(height: AppSpace.s),
            AppButton(
              label: l10n.docOpenInBrowser,
              icon: Icons.open_in_new_rounded,
              variant: AppButtonVariant.outline,
              onPressed: onOpenElsewhere,
            ),
          ],
        ],
      ),
    );
  }
}

// La pantalla completa: el teléfono de lado, sin barras del sistema; los controles se esconden al reproducir y
// vuelven al tocar. Al salir, la orientación y las barras vuelven a como estaban.
class _FullScreenVideo extends StatefulWidget {
  const _FullScreenVideo({required this.controller, this.title});

  final VideoPlayerController controller;
  final String? title;

  @override
  State<_FullScreenVideo> createState() => _FullScreenVideoState();
}

class _FullScreenVideoState extends State<_FullScreenVideo> {
  bool _showControls = true;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _scheduleHide();
  }

  @override
  void dispose() {
    _hide?.cancel();
    SystemChrome.setPreferredOrientations(const []);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _scheduleHide() {
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 3), () {
      if (mounted && widget.controller.value.isPlaying) setState(() => _showControls = false);
    });
  }

  void _toggle() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _scheduleHide();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      backgroundColor: AppPalette.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(aspectRatio: controller.value.aspectRatio, child: VideoPlayer(controller)),
            ),
            if (_showControls) ...[
              if (widget.title != null)
                Positioned(
                  left: AppSpace.l,
                  right: AppSpace.l,
                  top: AppSpace.m,
                  child: SafeArea(
                    child: Text(
                      widget.title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.barTitle.copyWith(color: AppPalette.white),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: AppPalette.scrim),
                  child: SafeArea(
                    top: false,
                    child: VideoControls(
                      controller: controller,
                      onDark: true,
                      exitFullScreen: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
