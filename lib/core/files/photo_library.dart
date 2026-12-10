import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';

// Las fotos del teléfono: la foto y el video de la cámara del cronómetro se guardan ahí una vez (maqueta del cronómetro,
// entrega 2; Luis, 9-Dic), como eAuction 2.0 (`photo_library.dart`) y la 1.0 de eAuction (`guardarEnGaleria`). Con `gal`
// (BSD-3), que pide el permiso en los dos sistemas: en iOS, solo el de agregar fotos; en Android 10 o más nuevo no hace
// falta (en el 9 o anterior, `WRITE_EXTERNAL_STORAGE`, declarado en el manifiesto).
abstract interface class PhotoLibrary {
  // true si quedó guardado.
  Future<bool> saveFile(String path, {required bool video});
}

class GalPhotoLibrary implements PhotoLibrary {
  const GalPhotoLibrary();

  @override
  Future<bool> saveFile(String path, {required bool video}) async {
    try {
      if (!await Gal.hasAccess() && !await Gal.requestAccess()) return false;
      video ? await Gal.putVideo(path) : await Gal.putImage(path);
      return true;
    } catch (error) {
      debugPrint('GalPhotoLibrary.saveFile => $error');
      return false;
    }
  }
}

final photoLibraryProvider = Provider<PhotoLibrary>((ref) => const GalPhotoLibrary());
