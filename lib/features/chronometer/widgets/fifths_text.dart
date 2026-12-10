import 'package:flutter/widgets.dart';

import '../../../design/track_tokens.dart';
import '../chrono_format.dart';

/// El tiempo en quintos, «1:16 2⁄5», con la fracción aparte en la función `frac` de la fuente. Lo usan el reloj del
/// cronómetro y la placa del centro de la pista en el carrusel.
class FifthsText extends StatelessWidget {
  const FifthsText(this.ms, {super.key, required this.style});

  final int ms;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final fifths = fifthsText(ms);
    final split = fifths.indexOf(' ');
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: split < 0 ? fifths : fifths.substring(0, split + 1)),
          if (split >= 0) TextSpan(text: fifths.substring(split + 1), style: ChronoText.fifthsFraction),
        ],
      ),
      style: style,
    );
  }
}
