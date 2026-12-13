import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_avatar.dart';
import 'app_network_image.dart';

// La foto en círculo, o las iniciales sobre un color propio (el pelaje del caballo, 360 de Caballos, 4.2). La tinta de las
// iniciales se elige clara u oscura según el fondo, para que se lean también sobre el blanco y el negro.
class AppInitialsCircle extends StatelessWidget {
  const AppInitialsCircle({
    super.key,
    required this.initials,
    required this.color,
    required this.size,
    this.photoUrl = '',
    this.onEdit,
    this.editLabel,
  });

  final String initials;
  final Color color;
  final double size;
  final String photoUrl;
  // Con [onEdit], el botón de la cámara encima, como la foto del perfil (`AppAvatar`).
  final VoidCallback? onEdit;
  final String? editLabel;

  // Por encima de esta luminosidad, el fondo es claro y la tinta va oscura.
  static const _lightBackground = 0.5;

  @override
  Widget build(BuildContext context) {
    final ink = color.computeLuminance() > _lightBackground ? AppPalette.night : AppPalette.white;
    final fallback = ColoredBox(
      color: color,
      child: Center(
        child: Text(
          initials,
          // Son parte del dibujo: su tamaño sale del círculo, no de la letra del teléfono.
          textScaler: TextScaler.noScaling,
          style: AppText.title.copyWith(color: ink, fontSize: size * AppSize.avatarInitialsFactor),
        ),
      ),
    );
    return AppPhotoEditBadge(
      onEdit: onEdit,
      label: editLabel,
      child: ExcludeSemantics(
        child: ClipOval(
          child: SizedBox.square(
            dimension: size,
            child: photoUrl.isEmpty ? fallback : AppNetworkImage(photoUrl, error: (_) => fallback),
          ),
        ),
      ),
    );
  }
}
