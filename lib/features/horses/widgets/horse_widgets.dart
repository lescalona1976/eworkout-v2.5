import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_initials_circle.dart';
import '../../../design/widgets/app_mdi_icon.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../horse_actions.dart';
import '../horse_labels.dart';
import '../horse_models.dart';

// Las piezas de Caballos: la foto o las iniciales con el color del pelaje, la insignia del acceso, las marcas «Nuevo» y «Por
// subir», y los botones de acceso directo.

// La primera imagen del caballo (la regla del bucket, la misma de la foto del perfil), o sus iniciales sobre el color del pelaje
// (360, 4.2). El dibujo de las iniciales elige tinta clara u oscura según el pelaje.
// La que espera en el teléfono (la cola de archivos) manda sobre la del servidor.
class HorseAvatar extends ConsumerWidget {
  const HorseAvatar({super.key, required this.item, this.size = AppSize.horseAvatar});

  final HorseItem item;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppInitialsCircle(
    initials: item.initials,
    color: coatColor(item.coat),
    size: size,
    photoUrl: watchHorsePhoto(ref, item).url,
  );
}

// El símbolo del sexo con su color, como eAuction 2.0 (`trends_pedigree.dart`, Luis 8-Dic): macho y potro ♂ azul, yegua y
// potra ♀ rosada, castrado con el doble símbolo en gris; sin asignar, la interrogación en el gris de la pantalla.
class HorseGenderIcon extends StatelessWidget {
  const HorseGenderIcon(this.gender, {super.key, this.size});

  final HorseGender gender;
  final double? size;

  @override
  Widget build(BuildContext context) => switch (gender) {
    HorseGender.stallion ||
    HorseGender.colt => AppMdiIcon('gender-male', size: size, color: AppChronometerPalette.sexMale),
    HorseGender.mare ||
    HorseGender.filly => AppMdiIcon('gender-female', size: size, color: AppChronometerPalette.sexFemale),
    HorseGender.gelding => AppMdiIcon('gender-male-female', size: size, color: AppChronometerPalette.sexGelding),
    HorseGender.unassigned => Icon(Icons.help_outline_rounded, size: size, color: context.colors.muted),
  };
}

// La insignia del acceso, con su ícono y su color por nivel.
class AccessBadge extends StatelessWidget {
  const AccessBadge({super.key, required this.level});

  final AccessLevel level;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final (background, ink) = switch (level) {
      AccessLevel.owner => (colors.primaryContainer, colors.onPrimaryContainer),
      AccessLevel.trainer => (colors.tertiaryContainer, colors.ink),
      AccessLevel.guest => (colors.secondaryContainer, colors.onSecondaryContainer),
      AccessLevel.blocked => (colors.errorContainer, colors.error),
    };
    return HorseTag(icon: accessIcon(level), label: accessLabel(l10n, level), background: background, ink: ink);
  }
}

// Una marca pequeña: «NUEVO», «Por subir» o el acceso.
class HorseTag extends StatelessWidget {
  const HorseTag({super.key, required this.label, required this.background, required this.ink, this.icon});

  final String label;
  final Color background;
  final Color ink;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xxs),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.pill)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: AppSize.iconS, color: ink), const SizedBox(width: AppSpace.xs)],
        Text(label, style: AppText.counter.copyWith(color: ink)),
      ],
    ),
  );
}

// Los accesos directos de la tarjeta y de la ficha (maqueta, entrega 2).
enum HorseShortcut { train, edit, workouts, trends, users, share }

// Lo que cada nivel ve en la tarjeta (Luis, 8-Dic).
List<HorseShortcut> cardShortcuts(AccessLevel level) => switch (level) {
  AccessLevel.owner => const [
    HorseShortcut.train,
    HorseShortcut.edit,
    HorseShortcut.trends,
    HorseShortcut.users,
    HorseShortcut.share,
  ],
  AccessLevel.trainer => const [HorseShortcut.train, HorseShortcut.edit, HorseShortcut.workouts, HorseShortcut.trends],
  AccessLevel.guest => const [HorseShortcut.workouts, HorseShortcut.trends],
  AccessLevel.blocked => const [],
};

// Y en la ficha: Trabajos y Tendencias son pestañas.
List<HorseShortcut> detailShortcuts(AccessLevel level) => switch (level) {
  AccessLevel.owner => const [HorseShortcut.train, HorseShortcut.edit, HorseShortcut.users, HorseShortcut.share],
  AccessLevel.trainer => const [HorseShortcut.train, HorseShortcut.edit],
  _ => const [],
};

// Un botón de 38 con ícono y texto (la ficha), o solo con el ícono ([iconOnly], la tarjeta: Luis, 8-Dic, «que quepan todos en una
// sola línea… solo íconos, en forma de botón»). Sin texto, el nombre sale al mantener el dedo y lo lee el lector de pantalla.
// «Entrenar» lleva el cronómetro de Karelis y responde también al doble toque (la 2.3.1,
// `horselist_page.dart`, `_handleHorseDoubleTap`; Luis, 8-Dic): el doble toque va solo en este botón, nunca en toda la
// tarjeta, para que tocar la tarjeta abra la ficha al instante.
class HorseShortcutButton extends StatelessWidget {
  const HorseShortcutButton({
    super.key,
    required this.shortcut,
    required this.onTap,
    this.onDoubleTap,
    this.iconOnly = false,
  });

  final HorseShortcut shortcut;
  final VoidCallback onTap;
  final VoidCallback? onDoubleTap;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, icon, karelis) = switch (shortcut) {
      HorseShortcut.train => (l10n.horseTrain, null, AppNavIcons.chronometer),
      HorseShortcut.edit => (l10n.horseEdit, Icons.edit_outlined, null),
      HorseShortcut.workouts => (l10n.horseWorkouts, Icons.format_list_bulleted_rounded, null),
      HorseShortcut.trends => (l10n.horseTrends, null, AppNavIcons.trends),
      HorseShortcut.users => (l10n.horseUsers, Icons.group_outlined, null),
      HorseShortcut.share => (l10n.horseShare, Icons.ios_share_rounded, null),
    };
    if (iconOnly) {
      final square = Tooltip(
        message: label,
        child: AppIconButton(
          icon: icon,
          glyph: karelis == null ? null : AppKarelisIcon(karelis, size: AppSize.iconXl),
          semanticLabel: label,
          onPressed: onTap,
        ),
      );
      return onDoubleTap == null ? square : GestureDetector(onDoubleTap: onDoubleTap, child: square);
    }
    final button = AppButton(
      label: label,
      icon: icon,
      leading: karelis == null ? null : AppKarelisIcon(karelis, size: AppSize.iconL),
      variant: shortcut == HorseShortcut.train ? AppButtonVariant.primary : AppButtonVariant.outline,
      size: AppButtonSize.compact,
      expand: false,
      onPressed: onTap,
    );
    if (onDoubleTap == null) return button;
    return Tooltip(
      message: l10n.horseTrainHint,
      child: GestureDetector(onDoubleTap: onDoubleTap, child: button),
    );
  }
}

// La estrella en forma de botón de 38 (Luis, 8-Dic): llena y dorada si es favorito. La usan la tarjeta y la ficha.
class HorseFavoriteButton extends ConsumerWidget {
  const HorseFavoriteButton({super.key, required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final label = item.isFavorite ? l10n.horseFavoriteRemove : l10n.horseFavoriteAdd;
    return Tooltip(
      message: label,
      child: AppIconButton(
        icon: item.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
        semanticLabel: label,
        onPressed: () => toggleFavorite(context, ref, item),
      ),
    );
  }
}
