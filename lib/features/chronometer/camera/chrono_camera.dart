import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// La cámara trasera del cronómetro (fase 5; doc 01, 9-Dic, maqueta 2, punto 6), la de eAuction 2.0 sin cambios, detrás de
// una interfaz: las pruebas no tienen cámara. Como la 2.3.1 (inventario 02, P1.b): solo la trasera, sin audio en la vista
// (el audio del video lo pone la grabación) y en JPEG. Calidad `high` (1080p): la vista y la foto se ven bien y no cargan de
// más al teléfono mientras cronometra.

/// Por qué no se abrió la cámara.
enum ChronoCameraProblem {
  /// El usuario no dio el permiso, o está restringido: solo desde los ajustes del teléfono.
  denied,

  /// No hay cámara trasera o falló al abrir.
  unavailable,
}

class ChronoCameraException implements Exception {
  const ChronoCameraException(this.problem);

  final ChronoCameraProblem problem;

  @override
  String toString() => 'ChronoCameraException($problem)';
}

abstract interface class ChronoCamera {
  /// La abre. El sistema pide el permiso la primera vez. Lanza [ChronoCameraException].
  Future<void> open();

  double get minZoom;
  double get maxZoom;

  Future<void> setZoom(double level);

  /// Toma la foto y devuelve la ruta del archivo (temporal).
  Future<String> takePicture();

  /// La vista, cubriendo todo el espacio que le den.
  Widget preview();

  Future<void> close();
}

class DeviceChronoCamera implements ChronoCamera {
  CameraController? _controller;
  double _min = 1;
  double _max = 1;

  @override
  double get minZoom => _min;

  @override
  double get maxZoom => _max;

  @override
  Future<void> open() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.where((camera) => camera.lensDirection == CameraLensDirection.back).firstOrNull;
      if (back == null) throw const ChronoCameraException(ChronoCameraProblem.unavailable);
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      _controller = controller;
      await controller.initialize();
      _min = await controller.getMinZoomLevel();
      _max = await controller.getMaxZoomLevel();
    } on CameraException catch (error) {
      debugPrint('DeviceChronoCamera.open => ${error.code} ${error.description}');
      await close();
      throw ChronoCameraException(
        error.code.startsWith('CameraAccess') ? ChronoCameraProblem.denied : ChronoCameraProblem.unavailable,
      );
    }
  }

  @override
  Future<void> setZoom(double level) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setZoomLevel(level.clamp(_min, _max));
    } on CameraException catch (error) {
      debugPrint('DeviceChronoCamera.setZoom => ${error.code}');
    }
  }

  @override
  Future<String> takePicture() async => (await _controller!.takePicture()).path;

  @override
  Widget preview() {
    final controller = _controller;
    if (controller == null) return const SizedBox.expand();
    return _CoverPreview(controller: controller);
  }

  @override
  Future<void> close() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}

/// La vista de la cámara cubriendo la pantalla, sin franjas, en vertical y en horizontal.
class _CoverPreview extends StatelessWidget {
  const _CoverPreview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<CameraValue>(
    valueListenable: controller,
    builder: (context, value, _) {
      final size = value.previewSize;
      if (!value.isInitialized || size == null) return const SizedBox.expand();
      // `previewSize` viene siempre en horizontal: en vertical se cambian ancho y alto.
      final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: portrait ? size.height : size.width,
            height: portrait ? size.width : size.height,
            child: CameraPreview(controller),
          ),
        ),
      );
    },
  );
}

/// Una cámara nueva cada vez que se abre la vista.
final chronoCameraProvider = Provider<ChronoCamera Function()>((ref) => DeviceChronoCamera.new);
