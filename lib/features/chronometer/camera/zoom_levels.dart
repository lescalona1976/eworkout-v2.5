// Las pastillas de zoom de la cámara del cronómetro (fase 5), las de eAuction 2.0: las de la 2.3.1, con lo que la 2.3.1 no
// hacía: todas se ajustan al zoom real del teléfono.
//
// - «Preciso»: 1x, 1.5x, 2x, 2.5x y 3x, las que el teléfono alcance.
// - «Potente», solo si el teléfono pasa de 3x: en los que llegan lejos (más de 20x, lo típico del iPhone), los saltos de
//   la 2.3.1 (3.5, 5, 8, 12, 20, 35 y 55) y el máximo; en los demás, 8 pasos parejos de 3.5x al máximo.

typedef ZoomLevels = ({List<double> precise, List<double> powerful});

const _precise = [1.0, 1.5, 2.0, 2.5, 3.0];
const _farSteps = [3.5, 5.0, 8.0, 12.0, 20.0, 35.0, 55.0];

ZoomLevels zoomLevels({required double min, required double max}) {
  final precise = [
    for (final level in _precise)
      if (level >= min && level <= max) level,
  ];
  if (precise.isEmpty) precise.add(min);
  if (max <= 3.0) return (precise: precise, powerful: const []);
  final List<double> powerful;
  if (max <= 3.5) {
    powerful = [max];
  } else if (max > 20) {
    powerful = [
      for (final level in _farSteps)
        if (level < max) level,
      max,
    ];
  } else {
    powerful = {for (var i = 0; i < 8; i++) _oneDecimal(3.5 + (max - 3.5) * i / 7)}.toList();
  }
  return (precise: precise, powerful: powerful);
}

/// La etiqueta de una pastilla: «1x», «1.5x», «12x», «15.9x».
String zoomLabel(double level) => level == level.roundToDouble() ? '${level.toInt()}x' : '${level.toStringAsFixed(1)}x';

double _oneDecimal(double value) => (value * 10).roundToDouble() / 10;
