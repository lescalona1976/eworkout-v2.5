import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tokens.dart';

// Un ícono de Material Design Icons (`assets/icons/mdi/<nombre>.svg`, licencia Apache 2.0 en esa carpeta), pintado del
// color que se pida, como un `Icon`; sin color, el del `IconTheme` que lo rodea. El mismo de eAuction 2.0. Solo los que la
// app usa se copian al proyecto.
class AppMdiIcon extends StatelessWidget {
  const AppMdiIcon(this.name, {super.key, this.size, this.color, this.semanticLabel});

  final String name;
  // Sin tamaño, el del `IconTheme` (las filas de las hojas).
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? AppSize.iconXl;
    return SvgPicture.asset(
      'assets/icons/mdi/$name.svg',
      width: side,
      height: side,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      colorFilter: ColorFilter.mode(color ?? theme.color ?? context.colors.ink, BlendMode.srcIn),
    );
  }
}
