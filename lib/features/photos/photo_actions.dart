import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/files/file_uploads.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/session/profile_photo.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/session_models.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_photo_status.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';

// La foto del perfil y la del caballo (maqueta de fotos y archivos, cuadros 1 a 5; Luis, 9-Dic): la misma hoja (tomar,
// elegir, quitar) y la misma cola. Lo elegido se ve al instante y sube solo; sin señal, espera «Sin subir».

enum PhotoChoice { camera, gallery, remove }

// La hoja de la foto, la de eAuction para el avatar. «Quitar» solo si hay foto, en rojo con contorno.
Future<PhotoChoice?> showPhotoSheet(
  BuildContext context, {
  required String title,
  required String message,
  required bool hasPhoto,
}) => showAppSheet<PhotoChoice>(
  context: context,
  builder: (sheetContext) {
    final l10n = AppLocalizations.of(sheetContext);
    return AppSheetBody(
      title: title,
      leading: const AppSheetIcon(Icons.photo_camera_outlined),
      message: message,
      children: [
        AppButton(
          label: l10n.profilePhotoCamera,
          icon: Icons.photo_camera_outlined,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheetContext).pop(PhotoChoice.camera),
        ),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.profilePhotoGallery,
          icon: Icons.photo_library_outlined,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheetContext).pop(PhotoChoice.gallery),
        ),
        if (hasPhoto) ...[
          const SizedBox(height: AppSpace.s),
          AppButton(
            label: l10n.profilePhotoRemove,
            icon: Icons.delete_outline_rounded,
            variant: AppButtonVariant.dangerOutline,
            onPressed: () => Navigator.of(sheetContext).pop(PhotoChoice.remove),
          ),
        ],
      ],
    );
  },
);

// La foto del perfil y la del caballo: de sobra para un círculo y una portada, y liviana para subir (eAuction; 360, P6). El
// selector entrega JPEG también desde HEIC al pedir tamaño y calidad.
abstract final class _Photo {
  static const maxPixels = 1024.0;
  static const jpegQuality = 85;
}

// Toma o elige la foto. Null si el usuario no eligió nada.
Future<Uint8List?> pickPhoto(PhotoChoice choice) async {
  final picked = await ImagePicker().pickImage(
    source: choice == PhotoChoice.camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: _Photo.maxPixels,
    imageQuality: _Photo.jpegQuality,
  );
  return picked?.readAsBytes();
}

// La hoja y la foto elegida. Null si no eligió nada; con `bytes` null, quitar la foto.
Future<({Uint8List? bytes})?> choosePhoto(
  BuildContext context, {
  required String title,
  required String message,
  required bool hasPhoto,
}) async {
  final choice = await showPhotoSheet(context, title: title, message: message, hasPhoto: hasPhoto);
  if (choice == null) return null;
  if (choice == PhotoChoice.remove) return (bytes: null);
  final bytes = await pickPhoto(choice);
  return bytes == null ? null : (bytes: bytes);
}

// Deja la foto en la cola (o quitarla) y la manda a subir. [serverHasPhoto]: si la nube tiene una, para saber si quitar debe
// esperar la red.
Future<void> queuePhoto(
  WidgetRef ref, {
  required String purpose,
  required String target,
  required Uint8List? bytes,
  required bool serverHasPhoto,
}) async {
  final idUser = ref.read(sessionProvider).user?.id;
  if (idUser == null) return;
  await ref
      .read(fileUploadsProvider)
      .setPhoto(idUser: idUser, purpose: purpose, target: target, bytes: bytes, hasServerPhoto: serverHasPhoto);
  ref.read(fileUploadControllerProvider.notifier).kick();
}

// Abre la hoja y deja la foto (o quitarla) en la cola. [shownHasPhoto]: si hoy se ve una foto (la del servidor o la que
// espera). Confirma con el aviso corto.
Future<void> changePhoto(
  BuildContext context,
  WidgetRef ref, {
  required String purpose,
  required String target,
  required String title,
  required String message,
  required bool shownHasPhoto,
  required bool serverHasPhoto,
}) async {
  final l10n = AppLocalizations.of(context);
  final picked = await choosePhoto(context, title: title, message: message, hasPhoto: shownHasPhoto);
  if (picked == null || !context.mounted) return;
  await queuePhoto(ref, purpose: purpose, target: target, bytes: picked.bytes, serverHasPhoto: serverHasPhoto);
  if (context.mounted) {
    showAppToast(
      context,
      picked.bytes == null ? l10n.photoRemoved : l10n.photoSaved,
      icon: picked.bytes == null ? Icons.delete_outline_rounded : Icons.check_circle_outline_rounded,
    );
  }
}

// Lo que se ve de una foto: la dirección (la del teléfono si espera) y su estado.
typedef PhotoView = ({String url, AppPhotoStatus status});

PhotoView watchPhoto(WidgetRef ref, {required String purpose, required String target, required String serverUrl}) {
  final pending = ref.watch(pendingPhotoProvider((purpose, target))).value;
  final url = shownPhoto(serverUrl, pending);
  if (pending == null) return (url: url, status: AppPhotoStatus.none);
  final busy = ref.watch(fileUploadControllerProvider).containsKey(pending.id);
  final down = ref.watch(connectivityProvider).isDown;
  final status = !busy && (pending.tried || down) ? AppPhotoStatus.notUploaded : AppPhotoStatus.uploading;
  return (url: url, status: status);
}

// Tu foto como se ve en Más, en el menú y en tu perfil: la que espera en el teléfono manda.
PhotoView watchAvatar(WidgetRef ref, AuthUser? user) => user == null
    ? (url: '', status: AppPhotoStatus.none)
    : watchPhoto(ref, purpose: FilePurpose.avatar, target: user.id, serverUrl: profilePhotoUrl(user.profileMedia));
