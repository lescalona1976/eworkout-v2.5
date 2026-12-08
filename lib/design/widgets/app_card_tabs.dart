import 'package:flutter/material.dart';

import '../tokens.dart';

// Las pestañas dentro de una tarjeta de eAuction 2.0 (`app_card_tabs.dart`): la activa resaltada en crema y con una barra
// debajo. Usan el `TabController` de arriba (`DefaultTabController`), así que se combinan con `TabBarView`. La ficha del caballo:
// Datos, Trabajos y Tendencias.
class AppCardTabs extends StatelessWidget {
  const AppCardTabs({super.key, required this.labels, this.controller, this.onTap});

  final List<String> labels;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: TabBar(
        controller: controller,
        onTap: onTap,
        labelColor: colors.onPrimaryContainer,
        unselectedLabelColor: colors.muted,
        labelStyle: AppText.chip,
        unselectedLabelStyle: AppText.chip,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: colors.primaryContainer,
          border: Border(
            bottom: BorderSide(color: colors.primary, width: AppSize.accentBorder),
          ),
        ),
        splashBorderRadius: BorderRadius.circular(AppRadius.field),
        tabs: [for (final label in labels) Tab(text: label, height: AppSize.tabHeight)],
      ),
    );
  }
}
