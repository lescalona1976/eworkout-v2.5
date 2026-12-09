import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_spinner.dart';

// Toda imagen del bucket, la de eAuction 2.0 (`app_network_image.dart`; Luis, 11-Nov: en la galería no se veía que cargaban).
// Las fotos pesan varios MB y con poca señal tardan:
// - mientras bajan, un fondo suave con la ruedita; con cifra cuando se sabe cuánto falta;
// - al llegar, aparece con un fundido;
// - si falla, un ícono que lo dice (o lo que pida quien la usa).
// Se guardan en el teléfono (`cached_network_image`): la segunda vez no se bajan, también sin señal.
// Una sola forma de cargar imágenes en toda la app. También la foto que espera en el teléfono para subir (`file://`, la cola de
// archivos): se ve al instante, sin red.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.background = true,
    this.semanticLabel,
    this.error,
  });

  // En las pruebas no hay base de datos del caché (es nativa): se apaga y la imagen se pide directo, con la misma
  // espera (`test/flutter_test_config.dart`).
  static bool diskCache = true;

  final String url;
  final BoxFit fit;
  // En las miniaturas, el ancho al que se decodifica: no se guarda en memoria la foto entera por cada cuadro.
  final int? cacheWidth;
  // Sin fondo: la imagen va sobre el de la pantalla (el visor).
  final bool background;
  final String? semanticLabel;
  // Si falla: lo que se muestra en lugar del ícono (el avatar vuelve a las iniciales).
  final WidgetBuilder? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget box(Widget child) => background
        ? ColoredBox(
            color: colors.surfaceMid,
            child: Center(child: child),
          )
        : Center(child: child);
    Widget waiting(int? loaded, int? total) =>
        box(AppSpinner(size: AppSpinnerSize.medium, value: total == null || total == 0 ? null : (loaded ?? 0) / total));
    Widget failed(BuildContext context) =>
        error?.call(context) ??
        box(Icon(Icons.image_not_supported_outlined, color: colors.muted, size: AppSize.iconXl));

    if (url.startsWith('file://')) {
      return Image.file(
        File.fromUri(Uri.parse(url)),
        fit: fit,
        cacheWidth: cacheWidth,
        semanticLabel: semanticLabel,
        errorBuilder: (context, cause, _) {
          debugPrint('AppNetworkImage.file => $cause');
          return failed(context);
        },
      );
    }

    if (diskCache) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        memCacheWidth: cacheWidth,
        fadeInDuration: AppDuration.imageFade,
        // Desde el primer momento, también antes del primer byte.
        progressIndicatorBuilder: (context, _, progress) => waiting(progress.downloaded, progress.totalSize),
        // El caché es para ir más rápido, nunca un motivo para no ver la imagen (eAuction, Luis 11-Nov). Si falla (por ejemplo, su base de datos nativa no quedó en la compilación), se baja directo;
        // la causa queda en la consola.
        errorWidget: (context, _, cause) {
          debugPrint('AppNetworkImage.cache => $cause');
          return _direct(context, waiting, failed);
        },
        imageBuilder: semanticLabel == null
            ? null
            : (context, image) => Semantics(
                label: semanticLabel,
                image: true,
                child: Image(image: image, fit: fit),
              ),
      );
    }

    return _direct(context, waiting, failed);
  }

  // La imagen pedida directo, sin el caché del teléfono.
  Widget _direct(
    BuildContext context,
    Widget Function(int? loaded, int? total) waiting,
    Widget Function(BuildContext context) failed,
  ) {
    return Image.network(
      url,
      fit: fit,
      cacheWidth: cacheWidth,
      semanticLabel: semanticLabel,
      // Antes del primer byte, la ruedita sin cifra (Flutter no informa avance hasta entonces); al llegar el primer
      // cuadro, la imagen aparece con un fundido. Ocupa todo el espacio que le den: en el visor, la imagen todavía
      // no tiene tamaño y la ruedita no se vería.
      frameBuilder: (context, child, frame, synchronous) => synchronous
          ? child
          : Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                if (frame == null) waiting(null, null),
                AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: AppDuration.imageFade,
                  curve: Curves.easeOut,
                  child: child,
                ),
              ],
            ),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : waiting(progress.cumulativeBytesLoaded, progress.expectedTotalBytes),
      errorBuilder: (context, cause, _) {
        debugPrint('AppNetworkImage.network => $cause');
        return failed(context);
      },
    );
  }
}
