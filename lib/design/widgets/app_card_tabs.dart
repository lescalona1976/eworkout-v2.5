import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_text_fit.dart';

// Las pestañas de la app, como un control segmentado (maqueta de la ficha, entrega 3, aprobada por Luis el 9-Dic): una franja
// gris con las pestañas dentro; la activa en blanco, con borde dorado, y su texto en dorado. Cada una puede llevar su ícono
// (un ícono de Karelis o uno de Material). Reemplaza el estilo de eAuction (crema con una barra debajo), que Luis cambió el 9-Dic
// para la ficha del caballo y el carrusel de Trabajos: una pieza, un estilo.
//
// Usan el `TabController` de arriba (`DefaultTabController`), así que se combinan con `TabBarView` o con un `ListenableBuilder`.
class AppCardTabs extends StatelessWidget {
  const AppCardTabs({super.key, required this.labels, this.icons, this.controller, this.onTap})
    : assert(icons == null || icons.length == labels.length);

  final List<String> labels;

  /// Un ícono por pestaña, en el mismo orden que [labels] (`AppKarelisIcon` o `Icon`). Sin íconos, solo el texto.
  final List<Widget>? icons;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Una sola letra para todas: con la grande del teléfono crecen juntas, hasta donde cabe la más larga junto a su ícono.
    return LayoutBuilder(
      builder: (context, constraints) {
        final tab = (constraints.maxWidth - AppSpace.xs) / labels.length;
        final icon = icons == null ? 0.0 : AppSize.tabIcon + AppSpace.xs + AppSpace.xs;
        final scaler = fitTextScaler(
          context,
          texts: labels,
          style: AppText.chip,
          room: tab - AppSpace.xs - AppSpace.xs - icon - AppSpace.hair,
          min: AppSize.rowTextMinScale,
        );
        return Container(
          padding: const EdgeInsets.all(AppSpace.xxs),
          decoration: BoxDecoration(color: colors.surfaceMid, borderRadius: BorderRadius.circular(AppRadius.field)),
          child: TabBar(
            controller: controller,
            onTap: onTap,
            labelColor: colors.primary,
            unselectedLabelColor: colors.muted,
            labelStyle: AppText.chip,
            unselectedLabelStyle: AppText.chip,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppRadius.tabInner),
              border: Border.all(color: colors.primary, width: AppSize.borderWidth),
            ),
            labelPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
            splashBorderRadius: BorderRadius.circular(AppRadius.tabInner),
            tabs: [
              for (var i = 0; i < labels.length; i++)
                Tab(
                  height: AppSize.tabInnerHeight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpace.xs,
                    children: [
                      if (icons != null) icons![i],
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(labels[i], maxLines: 1, textScaler: scaler),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
