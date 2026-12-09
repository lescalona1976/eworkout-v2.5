import '../../more/chronometer_preferences.dart';

// El pelaje del caballo en la pista, como la pista de eAuction 2.0 (`horse_coat.dart`), con los seis de la 2.3.1
// (`getHorseColor`, `app_utilities.dart`) y sus GIF (`assets/chronometer/horse_running_*`). El caballo quieto es el primer
// cuadro del mismo GIF, como en eAuction (Luis, 13-Nov), para que el cambio a correr se vea natural.
enum HorseCoat {
  black,
  brown,
  chestnut,
  grey,
  white,
  unassigned;

  /// El GIF del caballo corriendo, mirando a la derecha. Se espeja en código.
  String get asset => 'assets/chronometer/horse_running_${name}_right.gif';

  /// El caballo quieto.
  String get stillAsset => 'assets/chronometer/horse_${name}_still.png';

  /// El pelaje de un caballo (los nombres de la base, `coatOf` de Caballos).
  static HorseCoat fromCoat(UnassignedCoat coat) => switch (coat) {
    UnassignedCoat.black => black,
    UnassignedCoat.brown => brown,
    UnassignedCoat.chestnut => chestnut,
    UnassignedCoat.grey => grey,
    UnassignedCoat.white => white,
    UnassignedCoat.unassigned => unassigned,
  };
}
