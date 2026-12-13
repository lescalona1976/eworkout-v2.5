import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens.dart';

// La letra grande del teléfono, en los lugares angostos (Luis, 13-Dic): crece hasta donde cabe la palabra más larga, y nunca la
// corta ni la parte. Con la letra normal no cambia nada. Es la regla de `NavLabelScale` de eAuction (3-Dic), para toda la app.

/// ¿El teléfono tiene la letra grande? Para dar otro renglón a un texto que con la normal va en uno.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(AppText.body.fontSize!) > AppText.body.fontSize! * AppSize.largeTextFrom;

/// Una sola letra para textos hermanos (las pestañas, las cifras de una fila): la del teléfono, o la mayor con la que el más ancho
/// de [texts] cabe en [room]. Nunca baja de [min]; a quien no quepa ni así, lo resuelve quien la llama.
TextScaler fitTextScaler(
  BuildContext context, {
  required Iterable<String> texts,
  required TextStyle style,
  required double room,
  double min = 1,
}) {
  final merged = DefaultTextStyle.of(context).style.merge(style);
  final base = merged.fontSize!;
  final wanted = MediaQuery.textScalerOf(context).scale(base) / base;
  if (wanted < min || !room.isFinite) return TextScaler.linear(wanted);
  var widest = 0.0;
  for (final text in texts) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: merged),
      textDirection: Directionality.of(context),
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  if (widest <= 0) return TextScaler.linear(wanted);
  return TextScaler.linear((room / widest).clamp(min, wanted));
}

Iterable<String> wordsOf(String text) => text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);

/// Un texto de varios renglones que no parte sus palabras. Mide su lugar, así que no va dentro de un `IntrinsicHeight`.
class AppWordText extends StatelessWidget {
  const AppWordText(this.text, {super.key, required this.style, this.maxLines, this.textAlign});

  final String text;
  final TextStyle style;
  final int? maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Text(
      text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textAlign: textAlign,
      textScaler: fitTextScaler(
        context,
        texts: wordsOf(text),
        style: style,
        // Un punto de holgura, para que el redondeo no parta la palabra.
        room: constraints.maxWidth - AppSpace.hair,
      ),
      style: style,
    ),
  );
}

/// Dos piezas lado a lado, a medias (nombre y apellido, el día y la hora). Con la letra grande del teléfono, una sobre otra.
class AppSideBySide extends StatelessWidget {
  const AppSideBySide({super.key, required this.first, required this.second, this.gap = AppSpace.s});

  final Widget first;
  final Widget second;
  // Entre las dos: a lo ancho o, una sobre otra, a lo alto.
  final double gap;

  @override
  Widget build(BuildContext context) => hasLargeText(context)
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            first,
            SizedBox(height: gap),
            second,
          ],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            SizedBox(width: gap),
            Expanded(child: second),
          ],
        );
}
