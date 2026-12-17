import 'package:eworkout/app/router.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/features/chronometer/chronometer_controller_test.dart' show FakeClock;
import 'demo.dart';

// Las pantallas de la bienvenida (tanda 1): el cronómetro corriendo, el carrusel, Tendencias, Caballos y el Calendario.
// `SHOTS=<carpeta> fvm flutter test tool/video/capture_welcome_test.dart`.
void main() {
  setUpAll(loadVideoFonts);

  void go(WidgetTester tester, String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);

  for (final language in ['es', 'en']) {
    testWidgets('bienvenida ($language)', (tester) async {
      final clock = FakeClock();
      // Desde el arranque: es quien lee la sesión y dispara la primera sincronía (entrar directo a casa la deja sin leer).
      await demoPhone(
        tester,
        language: language,
        extraOverrides: [chronoClockProvider.overrideWithValue((_) => clock)],
      );
      go(tester, AppRoutes.home);
      final shooter = Shooter(tester, 'welcome_$language');
      await shooter.shot('cronometro_listo');
      go(tester, AppRoutes.workoutsOf(id: 'w1'));
      await shooter.shot('carrusel');
      go(tester, AppRoutes.trends);
      await shooter.shot('tendencias');
      go(tester, AppRoutes.horses);
      await shooter.shot('caballos');
      go(tester, AppRoutes.horseDetail('h1'));
      await shooter.shot('ficha');
      go(tester, AppRoutes.calendar);
      await shooter.shot('calendario');
      // Al final el cronómetro corriendo: mientras corre, la pantalla nunca se queda quieta.
      go(tester, AppRoutes.home);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      // Arranca y marca tres lapsos: el reloj corre y la tabla se llena.
      Future<void> body() async {
        await tester.tap(find.byType(LapsTable));
        await tester.pump();
      }

      await tester.tap(find.text(language == 'es' ? 'Comenzar' : 'Start'));
      await tester.pump();
      for (final ms in [12400, 12100, 11900]) {
        clock.advance(ms);
        await body();
      }
      clock.advance(6300);
      await tester.pump(const Duration(milliseconds: 100));
      await shooter.shot('cronometro_corriendo', settle: false);

      await shooter.save();
    });
  }
}
