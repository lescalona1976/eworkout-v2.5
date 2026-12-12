import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_bottom_bar.dart';

// Los íconos de Karelis de la barra de abajo (no se negocian, doc 01, 7-Dic). Son PNG de 1080 × 1080 de la 2.3.1.
abstract final class AppNavIcons {
  static const chronometer = 'assets/nav/cronometro_karelis.png';
  static const horse = 'assets/nav/caballo_karelis.png';
  static const trends = 'assets/nav/tendencia_karelis.png';
  static const calendar = 'assets/nav/calendario_karelis.png';
  static const more = 'assets/nav/more_karelis.png';
}

class AppNavItem {
  const AppNavItem({
    this.image,
    this.icon,
    required this.label,
    this.enabled = true,
    this.emphasized = false,
    this.badge = 0,
    this.alert = false,
    this.notice,
  }) : assert(image != null || icon != null, 'AppNavItem lleva imagen de Karelis o ícono');

  // La ruta del PNG de Karelis (`AppNavIcons`), o un ícono de Material (las herramientas del cronómetro: Cámara, Nota…).
  final String? image;
  final IconData? icon;
  final String label;
  // Apagado: en gris y sin responder (con el trabajo corriendo, navegación v3).
  final bool enabled;
  // Con la pastilla crema siempre, aunque no sea la pestaña activa: «⇇ Trabajos» en el cronómetro (maqueta v3, cuadro 3).
  final bool emphasized;
  // Cuántas cosas lleva (las notas y el comentario del trabajo en el cronómetro, maqueta 2, cuadro 3). Con 0 no se muestra.
  final int badge;
  // En rojo: algo que se está grabando y se detiene con este botón («Detener nota», maqueta 2, cuadro 8).
  final bool alert;
  // Los avisos sin leer de la bandeja, ya con su tope («99+»), en rojo (tramo 3c, maqueta del 11-Dic). Manda sobre [badge].
  final String? notice;
}

// La barra de abajo de 5 botones, como la 2.3.1 (doc 01, 7-Dic), con el dibujo de la maqueta de la entrega 2: la pastilla crema
// detrás del ícono activo y la etiqueta en el color principal. Es propia, no `NavigationBar`, como la de eAuction: los íconos son
// imágenes y en oscuro van sobre una placa clara. Va en `AppBottomBar`, la caja común de las barras de abajo. Sirve para las
// pestañas y para las herramientas del cronómetro, que no tienen una activa ([selectedIndex] null).
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.items, required this.onTap, this.selectedIndex});

  final List<AppNavItem> items;
  final int? selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => AppBottomBar(
    child: SizedBox(
      height: AppSize.navBar,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _NavButton(
                item: items[i],
                active: i == selectedIndex,
                position: i + 1,
                count: items.length,
                onTap: items[i].enabled ? () => onTap(i) : null,
              ),
            ),
        ],
      ),
    ),
  );
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.position,
    required this.count,
    required this.onTap,
  });

  final AppNavItem item;
  final bool active;
  final int position;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onTap != null;
    final lit = active || (item.emphasized && enabled);
    final alert = item.alert && enabled;
    final color = !enabled ? colors.outline : (alert ? colors.error : (lit ? colors.primary : colors.muted));
    final iconColor = alert ? colors.onError : (lit ? colors.primary : colors.ink);
    return Semantics(
      container: true,
      button: true,
      selected: active,
      enabled: enabled,
      label: item.notice == null ? item.label : '${item.label}, ${item.notice}',
      value: '$position / $count',
      excludeSemantics: true,
      child: InkWell(
        // Acotado al botón, como en eAuction: sin esto el destello ocupa la celda de borde a borde.
        borderRadius: BorderRadius.circular(AppRadius.field),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppDuration.nav,
              width: AppSize.navPill.width,
              height: AppSize.navPill.height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: alert
                    ? colors.error
                    : (lit ? colors.primaryContainer : colors.primaryContainer.withValues(alpha: 0)),
                borderRadius: BorderRadius.circular(AppRadius.field),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: enabled ? 1 : 0.6,
                    child: item.image != null
                        ? AppKarelisIcon(item.image!)
                        : Icon(item.icon, size: AppSize.iconXl, color: iconColor),
                  ),
                  if (item.notice != null || item.badge > 0)
                    Positioned(
                      top: -AppSpace.xs,
                      right: -AppSpace.xxs,
                      child: _Badge(text: item.notice ?? '${item.badge}', alarm: item.notice != null),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xxs),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: AppDuration.nav,
                  style: AppText.navLabel.copyWith(color: color),
                  child: Text(item.label, maxLines: 1, softWrap: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// El número sobre el ícono: en el color principal, con el borde de la tarjeta (maqueta 2, `.cnt2`). Los avisos van en rojo
// (`alarm`, maqueta de la bandeja, `.bd`).
class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.alarm = false});

  final String text;
  final bool alarm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: AppSize.navBadge, minHeight: AppSize.navBadge),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: alarm ? colors.error : colors.primary,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.card, width: AppSize.navBadgeRing),
      ),
      child: Text(text, style: AppText.navBadge.copyWith(color: alarm ? colors.onError : colors.onPrimary)),
    );
  }
}

// Un ícono de Karelis. En oscuro va sobre una placa clara, porque su azul no se ve sobre el café casi negro (maqueta, entrega 2;
// la alternativa, una versión clara de Karelis, sigue abierta).
class AppKarelisIcon extends StatelessWidget {
  const AppKarelisIcon(this.image, {super.key, this.size = AppSize.navIcon});

  final String image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final picture = Image.asset(
      image,
      width: size,
      height: size,
      cacheWidth: AppSize.navIconCache,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (!context.isDark) return picture;
    return Container(
      padding: const EdgeInsets.all(AppSize.navPlatePadding),
      decoration: BoxDecoration(color: AppPalette.karelisPlate, borderRadius: BorderRadius.circular(AppRadius.plate)),
      child: picture,
    );
  }
}
