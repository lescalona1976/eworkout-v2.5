import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_spinner.dart';

// Qué pasa con una foto que espera en el teléfono (maqueta de fotos y archivos, cuadro 5; Luis, 9-Dic): ya se ve, y sube sola.
enum AppPhotoStatus {
  // Subida, o nada pendiente.
  none,
  // Subiendo ahora, o a punto (hay señal).
  uploading,
  // Se intentó y no subió, o no hay señal: sube sola al volver.
  notUploaded,
}

// El círculo de una foto (la del perfil, la del caballo) con su estado: un anillo que gira mientras sube, y la nube tachada
// arriba a la derecha si quedó sin subir. Sin estado, el círculo tal cual.
class AppPhotoStatusFrame extends StatelessWidget {
  const AppPhotoStatusFrame({super.key, required this.size, required this.status, required this.child, this.label});

  final double size;
  final AppPhotoStatus status;
  final Widget child;
  // Lo que dice el lector de pantalla del estado.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (status == AppPhotoStatus.none) return child;
    return Semantics(
      label: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (status == AppPhotoStatus.uploading)
            Positioned.fill(
              child: IgnorePointer(
                child: AppSpinner(size: AppSpinnerSize.medium, dimension: size),
              ),
            )
          else
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: AppSize.avatarBadge,
                height: AppSize.avatarBadge,
                decoration: BoxDecoration(
                  color: colors.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.card, width: AppSize.borderWidth),
                ),
                child: Icon(Icons.cloud_off_rounded, size: AppSize.iconM, color: colors.onError),
              ),
            ),
        ],
      ),
    );
  }
}

// El aviso chico sobre la portada del caballo: «Subiendo…» en vidrio oscuro con su ruedita, o «Sin subir» en rojo.
class AppPhotoStatusChip extends StatelessWidget {
  const AppPhotoStatusChip({
    super.key,
    required this.status,
    required this.uploadingLabel,
    required this.notUploadedLabel,
  });

  final AppPhotoStatus status;
  final String uploadingLabel;
  final String notUploadedLabel;

  @override
  Widget build(BuildContext context) {
    if (status == AppPhotoStatus.none) return const SizedBox.shrink();
    final uploading = status == AppPhotoStatus.uploading;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xs),
      decoration: BoxDecoration(
        color: uploading ? AppPalette.coverShade : AppPalette.networkOffline,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (uploading)
            const AppSpinner(color: AppPalette.white)
          else
            const Icon(Icons.cloud_off_rounded, size: AppSize.iconM, color: AppPalette.white),
          const SizedBox(width: AppSpace.xs),
          Flexible(
            child: Text(
              uploading ? uploadingLabel : notUploadedLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.chip.copyWith(color: AppPalette.white),
            ),
          ),
        ],
      ),
    );
  }
}
