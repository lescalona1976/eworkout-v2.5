import 'package:flutter/material.dart';

import '../../design/tokens.dart';

// Provisional: la pantalla de cada pestaña mientras se construye su tramo. Solo muestra su título, como el `ComingSoonScreen`
// de eAuction; cada tramo la reemplaza por la suya.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.screen,
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.headline.copyWith(color: colors.ink),
          ),
        ),
      ),
    );
  }
}
