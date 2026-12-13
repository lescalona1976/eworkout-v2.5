import 'package:eworkout/design/theme.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

// La barra de abajo con la letra grande del teléfono, como la de eAuction (`app_nav_bar_test.dart`, 3-Dic): las etiquetas crecen
// juntas hasta donde cabe la más larga, sin desbordar; con letra normal, igual que antes; con la letra topada, la lupa.
void main() {
  const bars = [
    ['Cronómetro', 'Caballos', 'Tendencias', 'Calendario', 'Más'],
    ['Chronometer', 'Horses', 'Trends', 'Calendar', 'More'],
    ['Trabajos', 'Cámara', 'Nota', 'Comentario', 'Ajustes'],
    ['Trabajos', 'Cámara', 'Detener nota', 'Comentario', 'Ajustes'],
  ];
  late List<int> taps;

  Future<void> pump(WidgetTester tester, List<String> labels, {double scale = 1, double width = 360}) async {
    tester.view.physicalSize = Size(width, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    taps = [];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          bottomNavigationBar: AppNavBar(
            selectedIndex: 0,
            onTap: taps.add,
            items: [
              for (final (index, label) in labels.indexed)
                AppNavItem(icon: Icons.star_border_rounded, label: label, notice: index == 4 ? '99+' : null),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  RenderParagraph paragraph(WidgetTester tester, String label) =>
      tester.renderObject<RenderParagraph>(find.text(label));
  double barHeight(WidgetTester tester) => tester.getSize(find.byType(AppNavBar)).height;

  testWidgets('con letra normal, la barra mide 66 y la letra no cambia', (tester) async {
    for (final labels in bars) {
      await pump(tester, labels);
      expect(barHeight(tester), AppSize.navBar);
      for (final label in labels) {
        expect(paragraph(tester, label).textScaler, const TextScaler.linear(1), reason: label);
      }
    }
  });

  testWidgets('con letra grande, un solo tamaño, nada se desborda ni se corta', (tester) async {
    for (final scale in [1.15, 1.3, 2.0, 3.1]) {
      for (final width in [360.0, 390.0, 430.0]) {
        for (final labels in bars) {
          await pump(tester, labels, scale: scale, width: width);
          final reason = 'x$scale, $width, ${labels.join(' ')}';
          expect(tester.takeException(), isNull, reason: reason);
          final scalers = {for (final label in labels) paragraph(tester, label).textScaler};
          expect(scalers, hasLength(1), reason: reason);
          expect(scalers.single.scale(10) / 10, inInclusiveRange(1, scale + 1e-9), reason: reason);
          final bar = tester.getRect(find.byType(AppNavBar));
          for (final label in labels) {
            final text = tester.getRect(find.text(label));
            expect(text.bottom, lessThanOrEqualTo(bar.bottom), reason: '$label: $reason');
            expect(text.width, lessThanOrEqualTo(width / labels.length), reason: '$label: $reason');
          }
        }
      }
    }
  });

  testWidgets('en un teléfono ancho la letra sí crece, y la barra con ella', (tester) async {
    await pump(tester, bars.first, scale: 2, width: 430);
    expect(paragraph(tester, 'Más').textScaler.scale(10), greaterThan(10.5));
    expect(barHeight(tester), greaterThan(AppSize.navBar));
  });

  testWidgets('la lupa: al mantener presionado, el nombre en grande; se va al soltar y no cambia de pantalla', (
    tester,
  ) async {
    final magnifier = find.byKey(const ValueKey('nav-magnifier'));
    await pump(tester, bars.first, scale: 2);
    for (final label in ['Cronómetro', 'Más']) {
      final gesture = await tester.startGesture(tester.getCenter(find.text(label)));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      expect(find.descendant(of: magnifier, matching: find.text(label)), findsOneWidget);
      final rect = tester.getRect(magnifier);
      expect(rect.left, greaterThanOrEqualTo(AppSpace.m));
      expect(rect.right, lessThanOrEqualTo(360 - AppSpace.m));
      expect(rect.bottom, lessThan(tester.getRect(find.byType(AppNavBar)).top));
      await gesture.up();
      await tester.pump();
      expect(magnifier, findsNothing);
    }
    expect(taps, isEmpty);
    await tester.tap(find.text('Caballos'));
    expect(taps, [1]);

    // Con letra normal no hace falta.
    await pump(tester, bars.first);
    final gesture = await tester.startGesture(tester.getCenter(find.text('Más')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    expect(magnifier, findsNothing);
    await gesture.up();
  });
}
