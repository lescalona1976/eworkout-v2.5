import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    child: LayoutBuilder(
      builder: (context, constraints) {
        final labels = NavLabelScale.of(context, items.map((item) => item.label), constraints.maxWidth);
        return SizedBox(
          height: labels.barHeight,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    active: i == selectedIndex,
                    position: i + 1,
                    count: items.length,
                    scaler: labels.scaler,
                    magnify: labels.capped,
                    onTap: items[i].enabled ? () => onTap(i) : null,
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

// La letra de las etiquetas con la letra grande del teléfono, como eAuction (`NavLabelScale`, Luis, 3-Dic): todas crecen juntas, con
// un solo tamaño, hasta donde cabe la más larga, y la barra crece en alto con ellas. Antes cada una crecía sola y desbordaba la
// barra. Con letra normal, todo queda igual: 66 de alto, y la que no cabe («Detener nota») se achica sola.
class NavLabelScale {
  const NavLabelScale._({required this.scaler, required this.barHeight, required this.capped});

  factory NavLabelScale.of(BuildContext context, Iterable<String> labels, double width) {
    final style = DefaultTextStyle.of(context).style.merge(AppText.navLabel);
    final direction = Directionality.of(context);
    final base = style.fontSize!;
    final wanted = MediaQuery.textScalerOf(context).scale(base) / base;
    Size measure(String text, TextScaler scaler) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final widest = labels.fold<double>(0, (widest, label) {
      final width = measure(label, TextScaler.noScaling).width;
      return width > widest ? width : widest;
    });
    // Un punto de holgura, para que el redondeo no achique la más larga.
    final cell = labels.isEmpty ? width : width / labels.length;
    final room = cell - AppSpace.xxs - AppSpace.xxs - AppSpace.hair;
    final fit = widest <= 0 || room >= widest * wanted ? wanted : room / widest;
    final factor = wanted <= 1 ? wanted : fit.clamp(1.0, wanted);
    final grow = measure('Ag', TextScaler.linear(factor)).height - measure('Ag', TextScaler.noScaling).height;
    return NavLabelScale._(
      scaler: TextScaler.linear(factor),
      barHeight: AppSize.navBar + (grow > 0 ? grow : 0),
      // La letra del teléfono es más grande que la que cabe: la lupa muestra el nombre entero en grande.
      capped: wanted > factor + 0.01,
    );
  }

  final TextScaler scaler;
  final double barHeight;
  final bool capped;
}

class _NavButton extends StatefulWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.position,
    required this.count,
    required this.scaler,
    required this.magnify,
    required this.onTap,
  });

  final AppNavItem item;
  final bool active;
  final int position;
  final int count;
  final TextScaler scaler;
  // Con la letra topada, mantener presionado muestra la lupa (como las barras de iOS).
  final bool magnify;
  final VoidCallback? onTap;

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  OverlayEntry? _magnifier;

  void _showMagnifier() {
    final overlay = Overlay.maybeOf(context);
    final box = context.findRenderObject() as RenderBox?;
    if (overlay == null || box == null || !box.hasSize) return;
    _hideMagnifier();
    final origin = box.localToGlobal(Offset.zero, ancestor: overlay.context.findRenderObject());
    final center = origin.dx + box.size.width / 2;
    final entry = OverlayEntry(
      builder: (context) => _NavMagnifier(item: widget.item, center: center, bottom: origin.dy),
    );
    overlay.insert(entry);
    _magnifier = entry;
    HapticFeedback.selectionClick();
  }

  void _hideMagnifier() {
    _magnifier?.remove();
    _magnifier?.dispose();
    _magnifier = null;
  }

  @override
  void didUpdateWidget(_NavButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.magnify) _hideMagnifier();
  }

  @override
  void dispose() {
    _hideMagnifier();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final item = widget.item;
    final enabled = widget.onTap != null;
    final lit = widget.active || (item.emphasized && enabled);
    final alert = item.alert && enabled;
    final color = !enabled ? colors.outline : (alert ? colors.error : (lit ? colors.primary : colors.muted));
    final iconColor = alert ? colors.onError : (lit ? colors.primary : colors.ink);
    Widget button = InkWell(
      // Acotado al botón, como en eAuction: sin esto el destello ocupa la celda de borde a borde.
      borderRadius: BorderRadius.circular(AppRadius.field),
      onTap: widget.onTap,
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
                    child: MediaQuery.withNoTextScaling(
                      child: _Badge(text: item.notice ?? '${item.badge}', alarm: item.notice != null),
                    ),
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
                child: Text(item.label, maxLines: 1, softWrap: false, textScaler: widget.scaler),
              ),
            ),
          ),
        ],
      ),
    );
    if (widget.magnify) {
      button = GestureDetector(
        onLongPressStart: (_) => _showMagnifier(),
        onLongPressEnd: (_) => _hideMagnifier(),
        onLongPressCancel: _hideMagnifier,
        child: button,
      );
    }
    return Semantics(
      container: true,
      button: true,
      selected: widget.active,
      enabled: enabled,
      label: item.notice == null ? item.label : '${item.label}, ${item.notice}',
      value: '${widget.position} / ${widget.count}',
      excludeSemantics: true,
      child: button,
    );
  }
}

// La lupa: el ícono y el nombre en grande, encima del botón, mientras se mantiene presionado. Su letra es fija y ya grande, como
// la de iOS: con la letra del teléfono en AX5 no cabría en la pantalla.
class _NavMagnifier extends StatelessWidget {
  const _NavMagnifier({required this.item, required this.center, required this.bottom});

  final AppNavItem item;
  // El centro del botón y el borde de arriba de la barra, en la pantalla.
  final double center;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _MagnifierLayout(center: center, bottom: bottom),
            child: Material(
              key: const ValueKey('nav-magnifier'),
              color: colors.card,
              elevation: 8,
              shadowColor: AppPalette.shadow,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.l, vertical: AppSpace.m),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.image case final image?)
                      AppKarelisIcon(image, size: AppSize.navMagnifierIcon)
                    else
                      Icon(item.icon, size: AppSize.navMagnifierIcon, color: colors.primary),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      item.label,
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: AppText.navMagnifier.copyWith(color: colors.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Pone la lupa centrada sobre su botón, encima de la barra, sin salirse de los márgenes de la pantalla.
class _MagnifierLayout extends SingleChildLayoutDelegate {
  const _MagnifierLayout({required this.center, required this.bottom});

  final double center;
  final double bottom;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth - AppSpace.m - AppSpace.m, maxHeight: bottom);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = size.width - AppSpace.m - childSize.width;
    final left = (center - childSize.width / 2).clamp(AppSpace.m, maxLeft < AppSpace.m ? AppSpace.m : maxLeft);
    return Offset(left, bottom - AppSpace.sm - childSize.height);
  }

  @override
  bool shouldRelayout(_MagnifierLayout oldDelegate) => center != oldDelegate.center || bottom != oldDelegate.bottom;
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
