import 'package:flutter/material.dart';

import '../tokens.dart';

// Los íconos de Karelis de la barra de abajo (no se negocian, doc 01, 7-Dic). Son PNG de 1080 × 1080 de la 2.3.1.
abstract final class AppNavIcons {
  static const chronometer = 'assets/nav/cronometro_karelis.png';
  static const horse = 'assets/nav/caballo_karelis.png';
  static const trends = 'assets/nav/tendencia_karelis.png';
  static const calendar = 'assets/nav/calendario_karelis.png';
  static const more = 'assets/nav/more_karelis.png';
}

class AppNavItem {
  const AppNavItem({required this.image, required this.label});

  // La ruta del PNG de Karelis (`AppNavIcons`).
  final String image;
  final String label;
}

// La barra de abajo de 5 pestañas, como la 2.3.1 (doc 01, 7-Dic), con el dibujo de la maqueta de la entrega 2: fondo de tarjeta,
// esquinas de arriba de 20, la pastilla crema detrás del ícono activo y la etiqueta en el color principal. Es propia, no
// `NavigationBar`, como la de eAuction: los íconos son imágenes y en oscuro van sobre una placa clara.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.items, required this.selectedIndex, required this.onTap});

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.navBar)),
        border: Border(
          top: BorderSide(color: colors.line, width: AppSize.hairline),
        ),
        boxShadow: const [BoxShadow(color: AppPalette.barShadow, blurRadius: 14, offset: Offset(0, -4))],
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: AppInsets.bottomBar(context)),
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
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = active ? colors.primary : colors.muted;
    return Semantics(
      container: true,
      button: true,
      selected: active,
      label: item.label,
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
                color: active ? colors.primaryContainer : colors.primaryContainer.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(AppRadius.field),
              ),
              child: AppKarelisIcon(item.image),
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
