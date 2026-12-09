import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_frame/video_frame.dart';
import 'package:video_player/video_player.dart';

import '../../tokens.dart';
import '../app_spinner.dart';

// Copiado tal cual de eAuction 2.0 el 9-Dic (Luis: «búscalo como se solventó en eAuction»); solo cambian los colores y el
// tamaño del ícono por los tokens de eWorkout.
//
// La miniatura de un video (Luis, 13-Nov: «el preview, para saber de qué video se trata sin reproducirlo»).
//
// Desde el 16-Nov (con el sí de Luis), primero el cuadro del segundo 3 que entrega el plugin propio `video_frame`, el mismo
// del PDF del dossier: una imagen fija, sin abrir un reproductor (el video del HIP 30 se quedaba con la ruedita). Los últimos
// cuadros quedan en memoria, para no pedirlos otra vez al recorrer la galería.
//
// Si el plugin no lo da, el camino de antes, como la 1.0 (`galleryview.dart:392-396`): el propio video con `video_player`,
// sin sonido, en el cuadro de los 0,5 s y en pausa. Mientras carga, la ruedita; si no carga, el ícono de video.

class AppVideoThumb extends StatefulWidget {
  const AppVideoThumb({super.key, required this.source, this.isFile = false});

  /// La URL del video, o la ruta del archivo en el teléfono si [isFile].
  final String source;
  final bool isFile;

  /// En las pruebas no hay reproductor nativo: se apaga en `flutter_test_config.dart` y queda el ícono.
  static bool enabled = true;

  /// El cuadro que se muestra con el reproductor, si el plugin no dio el suyo.
  static const frameAt = Duration(milliseconds: 500);

  /// El ancho del cuadro del plugin: de sobra para la miniatura más grande, la de la galería.
  static const frameWidth = 480;

  /// Cuántos cuadros quedan en memoria (unos 30 KB cada uno).
  static const cachedFrames = 40;

  static final _frames = <String, Uint8List>{};

  @visibleForTesting
  static void clearFrames() => _frames.clear();

  @override
  State<AppVideoThumb> createState() => _AppVideoThumbState();
}

class _AppVideoThumbState extends State<AppVideoThumb> {
  VideoPlayerController? _controller;
  Uint8List? _frame;
  bool _ready = false;
  bool _failed = false;

  String get _key => '${widget.isFile}|${widget.source}';

  @override
  void initState() {
    super.initState();
    if (AppVideoThumb.enabled) _load();
  }

  @override
  void didUpdateWidget(AppVideoThumb old) {
    super.didUpdateWidget(old);
    if (old.source != widget.source || old.isFile != widget.isFile) {
      _controller?.dispose();
      _controller = null;
      _frame = null;
      _ready = false;
      _failed = false;
      if (AppVideoThumb.enabled) _load();
    }
  }

  Future<void> _load() async {
    final key = _key;
    final cached = AppVideoThumb._frames.remove(key);
    if (cached != null) {
      // Al final: el más reciente.
      AppVideoThumb._frames[key] = cached;
      _frame = cached;
      return;
    }
    final frame = await VideoFrame.at(widget.source, isFile: widget.isFile, maxWidth: AppVideoThumb.frameWidth);
    if (!mounted || key != _key) return;
    if (frame != null) {
      AppVideoThumb._frames[key] = frame;
      if (AppVideoThumb._frames.length > AppVideoThumb.cachedFrames) {
        AppVideoThumb._frames.remove(AppVideoThumb._frames.keys.first);
      }
      setState(() => _frame = frame);
      return;
    }
    debugPrint('AppVideoThumb => sin cuadro del plugin, con el reproductor: ${widget.source}');
    await _loadPlayer();
  }

  Future<void> _loadPlayer() async {
    final controller = widget.isFile
        ? VideoPlayerController.file(File(widget.source))
        : VideoPlayerController.networkUrl(Uri.parse(widget.source));
    _controller = controller;
    try {
      // Con tope: si el video no responde, queda el ícono y no una ruedita sin fin. Cada paso deja su tiempo en la consola,
      // para saber dónde se detiene un video que no carga (Luis, 16-Nov).
      final clock = Stopwatch()..start();
      await controller.initialize().timeout(AppDuration.videoThumbTimeout);
      debugPrint('AppVideoThumb => listo en ${clock.elapsedMilliseconds} ms: ${widget.source}');
      await controller.setVolume(0);
      final duration = controller.value.duration;
      try {
        await controller
            .seekTo(duration > AppVideoThumb.frameAt ? AppVideoThumb.frameAt : Duration.zero)
            .timeout(AppDuration.videoThumbTimeout);
      } on TimeoutException {
        // Sin el salto, se queda el primer cuadro: mejor que nada.
        debugPrint(
          'AppVideoThumb => el salto a ${AppVideoThumb.frameAt.inMilliseconds} ms no terminó: ${widget.source}',
        );
      }
      if (mounted && _controller == controller) setState(() => _ready = true);
    } catch (error) {
      debugPrint('AppVideoThumb => $error: ${widget.source}');
      if (mounted && _controller == controller) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final frame = _frame;
    if (frame != null) {
      return Image.memory(
        frame,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => ColoredBox(
          color: colors.surfaceHigh,
          child: Center(
            child: Icon(Icons.play_circle_outline_rounded, color: colors.ink, size: AppSize.iconXl),
          ),
        ),
      );
    }
    final controller = _controller;
    if (_ready && controller != null) {
      final size = controller.value.size;
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.width > 0 ? size.width : 16,
            height: size.height > 0 ? size.height : 9,
            child: VideoPlayer(controller),
          ),
        ),
      );
    }
    return ColoredBox(
      color: colors.surfaceHigh,
      child: Center(
        child: _failed || !AppVideoThumb.enabled
            ? Icon(Icons.play_circle_outline_rounded, color: colors.ink, size: AppSize.iconXl)
            : const AppSpinner(),
      ),
    );
  }
}
