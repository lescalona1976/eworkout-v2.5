import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/track/track_view.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// La pantalla del cronómetro (fase 1, pasos 2 y 3; maqueta del cronómetro, entrega 2): la salida, el reloj, la tabla B, las
// manitos y los gestos, con un reloj falso. Corriendo se repinta en cada cuadro: aquí se avanza con `pump`, nunca con
// `pumpAndSettle`.
void main() {
  late FakeClock clock;

  Future<void> open(WidgetTester tester, {bool autosave = false}) async {
    clock = FakeClock();
    await TestPhone().pump(
      tester,
      initialLocation: AppRoutes.home,
      preferenceValues: {
        if (autosave) 'ew2_chronometer': jsonEncode({'isSaveOnStop': true}),
      },
      extraOverrides: [chronoClockProvider.overrideWithValue((_) => clock)],
    );
    await tester.pumpAndSettle();
  }

  // Un toque en el cuerpo, fuera de la pista: sobre el reloj.
  Future<void> tapBody(WidgetTester tester) async {
    await tester.tap(find.byType(LapsTable).evaluate().isEmpty ? find.text('Comenzar') : find.byType(LapsTable));
    await tester.pump();
  }

  Future<void> lapAfter(WidgetTester tester, int ms) async {
    clock.advance(ms);
    await tapBody(tester);
  }

  Future<void> swipe(WidgetTester tester, double dy) async {
    await tester.fling(find.byType(GestureStrip), Offset(0, dy), 1500);
    await tester.pump();
  }

  AppNavItem tool(WidgetTester tester, String label) =>
      tester.widget<AppNavBar>(find.byType(AppNavBar)).items.firstWhere((item) => item.label == label);

  testWidgets('listo: 5F, hasta 8 lapsos, la manito de Comenzar; tocar la pista mueve la salida', (tester) async {
    await open(tester);
    expect(find.text('0:00.00'), findsOneWidget);
    expect(find.text('hasta 8 lapsos'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);
    expect(find.byType(GestureIcon), findsOneWidget);
    expect(tester.widget<TrackView>(find.byType(TrackView)).running, isFalse);

    await tester.tap(find.byType(TrackView));
    await tester.pump();
    expect(find.text('hasta 7 lapsos'), findsOneWidget);
    expect(find.text('0:00.00'), findsOneWidget, reason: 'tocar la pista no arranca');
    expect(tester.takeException(), isNull);
  });

  testWidgets('corriendo: los lapsos, la tabla B y los botones apagados', (tester) async {
    await open(tester);
    await tapBody(tester);
    expect(find.text('Lapso 1 de 8'), findsOneWidget);
    expect(tester.widget<TrackView>(find.byType(TrackView)).running, isTrue);
    expect(tool(tester, 'Trabajos').enabled, isFalse);
    expect(tool(tester, 'Ajustes').enabled, isFalse);
    expect(tool(tester, 'Comentario').enabled, isFalse);
    expect(tool(tester, 'Nota').enabled, isTrue);
    expect(find.text('Lapso'), findsWidgets);
    expect(find.text('Detener'), findsOneWidget);

    await lapAfter(tester, 12400);
    await lapAfter(tester, 12100);
    expect(find.text('Lapso 3 de 8'), findsOneWidget);
    expect(find.text('LAPSO'), findsOneWidget);
    expect(find.text('12.40'), findsWidgets);
    expect(find.text('24.50'), findsOneWidget);
    // Tocar la pista corriendo es un lapso más, no cambia la salida.
    clock.advance(12000);
    await tester.tap(find.byType(TrackView));
    await tester.pump();
    expect(find.text('Lapso 4 de 8'), findsOneWidget);
    expect(find.text('hasta 8 lapsos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deslizar arriba detiene; detenido, tocar no reanuda y la manito dice Guardar', (tester) async {
    await open(tester);
    await tapBody(tester);
    await lapAfter(tester, 12400);
    clock.advance(12100);
    await swipe(tester, -400);
    expect(find.text('Detenido en 0:24.50'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
    expect(find.text('desliza abajo'), findsOneWidget);
    expect(tool(tester, 'Trabajos').enabled, isTrue);

    clock.advance(5000);
    await tapBody(tester);
    expect(find.text('Detenido en 0:24.50'), findsOneWidget);

    await swipe(tester, 400);
    expect(find.text('Terminó en 0:24.50'), findsOneWidget);
    expect(find.byType(GestureIcon), findsNothing);
    // Dos lapsos desde 5F: antes de guardar, la distancia (paso 3).
    await tester.pumpAndSettle();
    expect(find.text('¿Qué distancia hizo?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('con autoguardado, la manito de arriba dice Guardar y deslizar termina', (tester) async {
    await open(tester, autosave: true);
    await tapBody(tester);
    expect(find.text('Guardar'), findsOneWidget);
    await lapAfter(tester, 12400);
    clock.advance(12000);
    await swipe(tester, -400);
    expect(find.text('Terminó en 0:24.40'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('¿Qué distancia hizo?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la raya lleva su marca en la tabla', (tester) async {
    await open(tester);
    // Desde 1F, la raya es el primer lapso.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byType(TrackView));
      await tester.pump();
    }
    expect(find.text('hasta 4 lapsos'), findsOneWidget);
    await tapBody(tester);
    await lapAfter(tester, 12000);
    expect(find.descendant(of: find.byType(LapTag), matching: find.text('Raya')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('los 8 lapsos caben sin desbordar en un iPhone SE (375 × 667)', (tester) async {
    await open(tester);
    tester.view.physicalSize = const Size(750, 1334);
    tester.view.devicePixelRatio = 2;
    await tester.pump();
    await tapBody(tester);
    for (var i = 0; i < 7; i++) {
      await lapAfter(tester, 12000);
    }
    expect(find.text('Lapso 8 de 8'), findsOneWidget);
    clock.advance(12000);
    await tapBody(tester);
    // El octavo completa el tope: termina y guarda solo, sin preguntar la distancia, y queda limpio.
    await tester.pump();
    expect(find.text('¿Qué distancia hizo?'), findsNothing);
    expect(find.text('Trabajo guardado'), findsOneWidget);
    expect(find.text('0:00.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
