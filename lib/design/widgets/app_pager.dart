import 'package:flutter/material.dart';

import '../tokens.dart';

// El carrusel único de eAuction (`AppPager`): páginas deslizables. Hoy lleva los videos de la bienvenida; antes de publicar
// llevará los de la 2.5 (maqueta 5, Luis 7-Dic).
class AppPager extends StatelessWidget {
  const AppPager({
    super.key,
    required this.controller,
    required this.itemCount,
    required this.itemBuilder,
    required this.onPageChanged,
  });

  final PageController controller;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => PageView.builder(
    controller: controller,
    itemCount: itemCount,
    onPageChanged: onPageChanged,
    itemBuilder: itemBuilder,
  );
}

// Los puntos del carrusel: el activo, alargado y dorado (maqueta 5).
class AppPageDots extends StatelessWidget {
  const AppPageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: AppDuration.quick,
              margin: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
              width: i == index ? AppSize.dotActive : AppSize.dot,
              height: AppSize.dot,
              decoration: BoxDecoration(
                color: i == index ? AppPalette.gold : AppPalette.onDarkFaint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
        ],
      ),
    );
  }
}

// La etiqueta «1 / 7» sobre el video.
class AppCounterChip extends StatelessWidget {
  const AppCounterChip({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xxs),
      decoration: BoxDecoration(
        color: AppPalette.counterBackground,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(text, style: AppText.counter.copyWith(color: AppPalette.white)),
    );
  }
}
