// Los formatos del reloj del cronómetro, los de eAuction 2.0 (`chrono_format.dart`), con los tiempos en milisegundos como
// los guarda la 2.5. Los tiempos de la tabla usan `formatLapTime` (workout_models.dart), el mismo del carrusel.

/// El reloj grande, en centésimas: «0:00.00», «1:16.42». Siempre con minutos.
String clockText(int ms) {
  final hundredths = ms ~/ 10;
  final minutes = hundredths ~/ 6000;
  final seconds = (hundredths ~/ 100) % 60;
  return '$minutes:${_two(seconds)}.${_two(hundredths % 100)}';
}

/// El reloj chico, en quintos, como se cronometra en la pista: «1:16 2⁄5». Se cuentan solo los quintos completos
/// (doc 01, 9-Dic: la regla de eAuction; la 2.3.1 redondeaba hacia arriba). Va con la barra de fracción (U+2044): el
/// estilo pide la función `frac` de la fuente.
String fifthsText(int ms) {
  final hundredths = ms ~/ 10;
  final minutes = hundredths ~/ 6000;
  final seconds = (hundredths ~/ 100) % 60;
  final fifths = (hundredths % 100) ~/ 20;
  return '$minutes:${_two(seconds)}${fifths == 0 ? '' : ' $fifths⁄5'}';
}

String _two(int value) => value.toString().padLeft(2, '0');
