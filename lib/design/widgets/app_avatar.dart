import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_network_image.dart';

// La foto del perfil en un círculo, o las iniciales si no hay foto, la de eAuction 2.0 (`app_avatar.dart`). La dirección sale de
// `profilePhotoUrl`, como la arma la 2.3.1 (Luis, 8-Dic). Si la foto no carga, también las iniciales.
// Con [onEdit], el botón de la cámara encima, abajo a la derecha.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.photoUrl = '',
    required this.initials,
    required this.size,
    this.onEdit,
    this.editLabel,
  });

  // Vacía: sin foto.
  final String photoUrl;
  final String initials;
  final double size;
  final VoidCallback? onEdit;
  // El nombre del botón de la cámara para el lector de pantalla.
  final String? editLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final initialsCircle = ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: initials.isEmpty
            ? Icon(Icons.person_outline_rounded, color: colors.onPrimaryContainer, size: AppSize.iconXl)
            : Text(
                initials,
                style: AppText.title.copyWith(
                  color: colors.onPrimaryContainer,
                  fontSize: size * AppSize.avatarInitialsFactor,
                ),
              ),
      ),
    );
    final circle = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: photoUrl.isEmpty ? initialsCircle : AppNetworkImage(photoUrl, error: (_) => initialsCircle),
      ),
    );
    if (onEdit == null) return ExcludeSemantics(child: circle);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ExcludeSemantics(child: circle),
        Positioned(
          right: 0,
          bottom: 0,
          child: Semantics(
            button: true,
            label: editLabel,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onEdit,
              child: Container(
                width: AppSize.avatarBadge,
                height: AppSize.avatarBadge,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.card, width: AppSize.borderWidth),
                ),
                child: Icon(Icons.photo_camera_rounded, size: AppSize.iconM, color: colors.onPrimary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// «LE»: las iniciales del nombre y el apellido.
String initialsOf(String? firstName, String? lastName) => [
  firstName,
  lastName,
].map((part) => (part ?? '').trim()).where((part) => part.isNotEmpty).map((part) => part[0]).join().toUpperCase();
