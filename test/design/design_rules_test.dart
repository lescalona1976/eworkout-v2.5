import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Las reglas de diseño de eAuction 2.0 (su `design_rules_test.dart`), que valen aquí tal cual (CLAUDE.md, Diseño): nada suelto
// en las pantallas. Esta prueba lee el código fuente a propósito: es una regla de arquitectura.

// Los archivos de código propio de una carpeta, sin los generados.
Iterable<File> _sources(String root) =>
    Directory(root)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.endsWith('.g.dart') && !file.path.endsWith('.freezed.dart'));

String _path(File file) => file.path.replaceAll(r'\', '/');

bool _isComment(String line) => line.trimLeft().startsWith('//');

void main() {
  test('fuera de lib/design no hay colores ni tamaños de letra escritos a mano', () {
    final offenders = <String>[];
    final forbidden = [RegExp(r'\bColor\('), RegExp(r'fontSize\s*:'), RegExp(r'\bColors\.(?!transparent\b)\w+')];
    for (final file in _sources('lib')) {
      final path = _path(file);
      if (path.startsWith('lib/design/') || path.startsWith('lib/l10n/')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_isComment(lines[i])) continue;
        if (forbidden.any((rule) => rule.hasMatch(lines[i]))) offenders.add('$path:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Todo tamaño, espacio y radio sale de la escala de lib/design (eAuction, auditoría de la interfaz del 14-Nov). Fuera de
  // lib/design no se escriben números (salvo el 0) ni cuentas con las constantes (`AppSpace.s - 2`).
  final sizeRules = [
    RegExp(r'\bsize:\s*[1-9]'),
    RegExp(r'\b(width|height|dimension):\s*[1-9]'),
    RegExp(r'EdgeInsets\.\w+\([^)]*(?<![\w.])[1-9]\d*(\.\d+)?\b'),
    RegExp(r'circular\(\s*[1-9]'),
    RegExp(r'\b(AppSpace|AppSize|AppRadius)\.\w+\s*[-+*/]\s*\d'),
  ];

  test('fuera de lib/design no hay tamaños, espacios ni radios escritos a mano', () {
    // Excepción con motivo, la de eAuction 2.0: la pista es un dibujo a escala.
    const exceptions = {'lib/features/chronometer/track/track_view.dart'};
    final offenders = <String>[];
    for (final file in _sources('lib')) {
      final path = _path(file);
      if (path.startsWith('lib/design/') || path.startsWith('lib/l10n/') || exceptions.contains(path)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trimLeft();
        if (_isComment(line) || line.startsWith('static const')) continue;
        if (sizeRules.any((rule) => rule.hasMatch(lines[i]))) offenders.add('$path:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Dentro de lib/design, los componentes también toman todo de la escala. Solo los archivos de constantes escriben números; el
  // alto de línea de los textos es tipografía.
  test('los componentes de lib/design toman tamaños, espacios y radios de la escala', () {
    final offenders = <String>[];
    for (final file in _sources('lib/design')) {
      final path = _path(file);
      if (path.endsWith('tokens.dart')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trimLeft();
        if (_isComment(line) || line.startsWith('static const')) continue;
        if (line.contains('copyWith(') || line.contains('TextStyle(')) continue;
        if (sizeRules.any((rule) => rule.hasMatch(lines[i]))) offenders.add('$path:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Todo botón con texto lleva ícono (CLAUDE.md, Diseño). `AppButton` lo exige al construirse; esto lo revisa en el código,
  // aunque ninguna prueba dibuje esa pantalla. A diferencia de eAuction, `AppButton` no tiene variante de solo texto: los enlaces
  // de texto de la maqueta 4 («¿Olvidaste tu clave?», «Crear cuenta») son otro componente, `AppLinkButton`.
  test('todo AppButton lleva ícono', () {
    final offenders = <String>[];
    for (final file in _sources('lib')) {
      final path = _path(file);
      if (path.startsWith('lib/l10n/')) continue;
      final source = file.readAsStringSync();
      for (final match in RegExp(r'\bAppButton\(').allMatches(source)) {
        // La declaración del constructor dentro de la clase no es un uso.
        if (source.substring(0, match.start).trimRight().endsWith('const') && source.contains('class AppButton')) {
          continue;
        }
        var depth = 1;
        var i = match.end;
        final top = StringBuffer();
        var inner = 0;
        while (depth > 0 && i < source.length) {
          final ch = source[i];
          if (ch == '(') depth++;
          if (ch == ')') depth--;
          if ('([{'.contains(ch)) inner++;
          if (')]}'.contains(ch)) inner--;
          if (inner <= 0 && depth > 0) top.write(ch);
          i++;
        }
        final args = top.toString();
        if (!args.contains('label:')) continue;
        if (!RegExp(r'\b(icon|leading|trailingIcon):').hasMatch(args)) {
          offenders.add('$path:${source.substring(0, match.start).split('\n').length}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Toda espera es la ruedita de `AppSpinner`, nunca shimmer ni un indicador suelto (eAuction, Luis 11-Nov).
  test('toda espera usa AppSpinner: ni CircularProgressIndicator suelto ni shimmer', () {
    final offenders = <String>[];
    for (final file in _sources('lib')) {
      final path = _path(file);
      if (path == 'lib/design/widgets/app_spinner.dart' || path.startsWith('lib/l10n/')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_isComment(lines[i])) continue;
        if (RegExp(r'CircularProgressIndicator\(|LinearProgressIndicator\(|[Ss]himmer').hasMatch(lines[i])) {
          offenders.add('$path:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('toda selección va en hoja, nunca en combo', () {
    final offenders = [
      for (final file in _sources('lib'))
        if (RegExp(r'\b(DropdownButton|DropdownButtonFormField|DropdownMenu|PopupMenuButton)\b')
            .hasMatch(file.readAsStringSync()))
          _path(file),
    ];
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('un caballo se dibuja con la cabeza de caballo, nunca con la pata de un perro', () {
    final offenders = [
      for (final file in _sources('lib'))
        if (file.readAsStringSync().contains('Icons.pets')) _path(file),
    ];
    expect(offenders, isEmpty);
  });

  // CLAUDE.md: ningún comentario lleva la palabra de tarea pendiente en mayúsculas (el editor la marca). Se arma en dos partes
  // para que esta misma prueba no la contenga.
  test('ningún comentario lleva la marca de tarea pendiente', () {
    final mark = RegExp(
      r'\b'
      'TO'
      'DO'
      r'\b',
    );
    final offenders = <String>[];
    for (final root in ['lib', 'test']) {
      for (final file in _sources(root)) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (mark.hasMatch(lines[i])) offenders.add('${_path(file)}:${i + 1}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
