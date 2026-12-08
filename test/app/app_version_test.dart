import 'dart:io';

import 'package:eworkout/app/config.dart';
import 'package:flutter_test/flutter_test.dart';

// La versión del pubspec (la que usan `fvm flutter run` y las compilaciones) y la que la app manda al API tienen que ser la misma
// (eAuction, Luis 20-Nov). Si se sube el build en un lugar y no en el otro, esta prueba falla.
void main() {
  test('el pubspec y AppConfig.appVersion llevan la misma versión y el mismo build', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((line) => line.startsWith('version:'));
    final pubspec = line.substring('version:'.length).trim();
    expect(pubspec, contains('+'), reason: 'el pubspec lleva el build: sin él, flutter run lo iguala a la versión');
    expect(pubspec, AppConfig.appVersion);
  });
}
