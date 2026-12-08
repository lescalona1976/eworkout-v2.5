import 'dart:math';

import 'package:flutter/material.dart';

import '../tokens.dart';

// El fondo del login (eAuction, `AppBackdrop`): una de las 10 ilustraciones aprobadas y el velo de marca encima, para que el texto
// blanco se lea sobre cualquiera. Solo el login lo lleva (Luis, 7-Dic).
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.asset, required this.child});

  final String asset;
  final Widget child;

  static const assets = [
    'assets/backgrounds/bg_11.jpg',
    'assets/backgrounds/bg_16.jpg',
    'assets/backgrounds/bg_24.jpg',
    'assets/backgrounds/bg_29.jpg',
    'assets/backgrounds/bg_30.jpg',
    'assets/backgrounds/bg_31.jpg',
    'assets/backgrounds/bg_43.jpg',
    'assets/backgrounds/bg_48.jpg',
    'assets/backgrounds/bg_50.jpg',
    'assets/backgrounds/bg_54.jpg',
  ];

  static String? _last;

  // Una distinta cada vez que se abre el login, sin repetir la anterior (Luis, 7-Dic). En eAuction cambia por arranque.
  static String next([Random? random]) {
    final generator = random ?? Random();
    String pick;
    do {
      pick = assets[generator.nextInt(assets.length)];
    } while (pick == _last);
    _last = pick;
    return pick;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppPalette.veilTop, AppPalette.veilMiddle, AppPalette.veilBottom],
              stops: [0, 0.4, 1],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
