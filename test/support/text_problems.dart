import 'package:eworkout/design/widgets/app_text_fit.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

// Lo que se ve mal en los textos de [within] (Luis, 13-Dic): cortados con «…», con una palabra partida y, con [shrunk], achicados por
// debajo de la letra normal para entrar en su botón.
Set<String> textProblems(
  WidgetTester tester,
  Finder within, {
  bool Function(String text)? allowed,
  bool shrunk = false,
}) {
  final problems = <String>{};
  void visit(RenderObject object, {required bool fitted}) {
    if (object is RenderOffstage && object.offstage) return;
    if (object is RenderParagraph && object.hasSize) {
      final text = object.text.toPlainText();
      if (text.trim().isNotEmpty && !(allowed?.call(text) ?? false)) {
        if (object.didExceedMaxLines) problems.add('cortado: $text');
        final longest = wordsOf(text).fold('', (longest, word) => word.length > longest.length ? word : longest);
        final painter = TextPainter(
          text: TextSpan(text: longest, style: object.text.style),
          textScaler: object.textScaler,
          textDirection: TextDirection.ltr,
        )..layout();
        if (painter.width > object.size.width + 0.6 && object.size.width > 0) problems.add('partido: $longest');
        painter.dispose();
        if (shrunk && fitted) {
          final size = object.text.style?.fontSize ?? 14;
          final seen = object.getTransformTo(null).entry(0, 0) * object.textScaler.scale(size) / size;
          if (seen < 0.99) problems.add('achicado a ${seen.toStringAsFixed(2)}: $text');
        }
      }
    }
    object.visitChildren((child) => visit(child, fitted: fitted || object is RenderFittedBox));
  }

  visit(tester.renderObject(within), fitted: false);
  return problems;
}
