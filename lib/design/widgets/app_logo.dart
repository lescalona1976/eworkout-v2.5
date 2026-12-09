import 'package:flutter/material.dart';

import '../tokens.dart';

// El logo grande de Equitime Chronometer: el completo (cronómetro y nombre) de la 2.3.1, entero, nunca recortado (Luis, 7-Dic).
// En el login va sobre una placa blanca con sombra (maqueta 4); en el arranque, solo, sobre el blanco (maqueta 5).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size, this.plate = false});

  final double size;
  // Con la placa blanca de 128, su margen y su sombra (el login).
  final bool plate;

  static const asset = 'assets/brand/logo_full_blue.png';

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(asset, width: size, height: size, fit: BoxFit.contain, excludeFromSemantics: true);
    return Semantics(
      label: 'Equitime Chronometer',
      image: true,
      child: plate
          ? Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(AppSize.logoHeroPadding),
              decoration: BoxDecoration(
                color: AppPalette.white,
                borderRadius: BorderRadius.circular(AppRadius.sheet),
                boxShadow: const [BoxShadow(color: AppPalette.shadow, blurRadius: 14, offset: Offset(0, 4))],
              ),
              child: Image.asset(asset, fit: BoxFit.contain, excludeFromSemantics: true),
            )
          : image,
    );
  }
}

// El logo de cabecera (eAuction, `AppHeaderLogo`): el cronómetro azul de la 2.3.1 en una placa blanca con un marco azul fino, de
// 38 como todo control de la barra. Va a la derecha de toda pantalla interna y en la bienvenida.
class AppHeaderLogo extends StatelessWidget {
  const AppHeaderLogo({super.key});

  static const asset = 'assets/brand/logo_blue.png';

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSize.headerLogo,
        height: AppSize.headerLogo,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppPalette.white,
          borderRadius: BorderRadius.circular(AppRadius.headerLogo),
          border: Border.all(color: AppPalette.logoBlue, width: AppSize.borderWidth),
        ),
        child: Image.asset(asset, width: AppSize.headerLogoGlyph, height: AppSize.headerLogoGlyph),
      ),
    );
  }
}
