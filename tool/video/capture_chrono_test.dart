import 'package:eworkout/app/router.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/features/audio/voice_recorder.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/track/track_view.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/features/live/live_widgets.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:eworkout/l10n/app_localizations_en.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/features/chronometer/chronometer_controller_test.dart' show FakeClock;
import '../../test/support/fakes.dart';
import '../../test/support/live_fixtures.dart';
import '../../test/support/workouts_fixtures.dart';
import 'demo.dart';

// Las pantallas de la tanda 3 de la ayuda (Luis, 16-Dic): los menús del cronómetro (3), sus funciones (4) y el en vivo (5), con la
// cuenta de demostración. Quien transmite en el en vivo es «Ana Rojas», inventada. `SHOTS=<carpeta> fvm flutter test
// tool/video/capture_chrono_test.dart`.
void main() {
  setUpAll(loadVideoFonts);

  void go(WidgetTester tester, String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);

  // Con el reloj corriendo, la pantalla nunca se queda quieta: cuadros fijos.
  Future<void> frames(WidgetTester tester, [int count = 6]) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder tool(String label) => find.descendant(of: find.byType(AppNavBar), matching: find.text(label));

  for (final language in ['es', 'en']) {
    final AppLocalizations l10n = language == 'es' ? AppLocalizationsEs() : AppLocalizationsEn();

    testWidgets('menús ($language)', (tester) async {
      // La nota de voz con el grabador de prueba: graba sin micrófono de verdad.
      await demoPhone(
        tester,
        language: language,
        extraOverrides: [voiceRecorderProvider.overrideWithValue(() => FakeVoiceRecorder(permission: true))],
      );
      go(tester, AppRoutes.home);
      await tester.pumpAndSettle();
      final shooter = Shooter(tester, 'chrono_menu_$language');
      await shooter.tap('menu', find.byType(AppMenuButton));
      await shooter.tap('trabajos', tool(l10n.workoutsOpen));
      await shooter.tap('camara', tool(l10n.chronometerToolCamera));
      await shooter.tap('nota', tool(l10n.chronometerToolNote));
      await shooter.tap('comentario', tool(l10n.chronometerToolComment));
      await shooter.tap('ajustes', tool(l10n.chronometerToolSettings));
      await shooter.shot('listo');

      // Abre, toma la foto y cierra: el menú y las hojas con «volver»; las pantallas, volviendo a casa.
      Future<void> visit(String name, Finder finder, {bool page = false, bool still = true}) async {
        await tester.tap(finder);
        if (still) {
          await tester.pumpAndSettle();
        } else {
          await frames(tester, 8);
        }
        await shooter.shot(name, settle: still);
        if (page) {
          go(tester, AppRoutes.home);
        } else {
          // La hoja se cierra tocando arriba, fuera de ella.
          await tester.tapAt(const Offset(195, 120));
        }
        if (still) {
          await tester.pumpAndSettle();
        } else {
          await frames(tester, 8);
        }
      }

      await tester.tap(find.byType(AppMenuButton));
      await tester.pumpAndSettle();
      await shooter.shot('menu_abierto');
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();
      await visit('trabajos_abiertos', tool(l10n.workoutsOpen), page: true);
      await visit('ajustes_abiertos', tool(l10n.chronometerToolSettings), page: true);
      await visit('comentario_abierto', tool(l10n.chronometerToolComment));
      // La nota de voz, al final: graba al abrir (nunca se queda quieta) y al cerrarla deja su aviso.
      await visit('nota_abierta', tool(l10n.chronometerToolNote), still: false);
      await shooter.save();
    });

    testWidgets('funciones ($language)', (tester) async {
      var clock = FakeClock();
      await demoPhone(
        tester,
        language: language,
        extraOverrides: [chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset))],
        // La subida del trabajo guardado: el API de prueba la acepta, sin la franja de «sin servidor».
        prepare: (phone) => phone.api.fallback = (request) {
          if (request.method == 'PUT' && request.path.startsWith('/workouts/')) {
            final body = (request.data as Map).cast<String, Object?>();
            return FakeReply(
              200,
              workoutView(id: request.path.split('/')[2], idHorse: body['idHorse'] as String?, laps: const []),
            );
          }
          return null;
        },
      );
      go(tester, AppRoutes.home);
      await tester.pumpAndSettle();
      final shooter = Shooter(tester, 'chrono_functions_$language');
      await shooter.tap('caballo', find.text(l10n.workoutNoHorse));
      await shooter.shot('listo');
      await tester.tap(find.text(l10n.workoutNoHorse));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Luna Tormenta').last);
      await tester.pump();
      await tester.tap(find.text('Rayo del Bajío').last);
      await tester.pumpAndSettle();
      await shooter.tap('listo_caballos', find.text(l10n.chronoHorsesDone(2)));
      await shooter.shot('caballos');
      await tester.tap(find.text(l10n.chronoHorsesDone(2)));
      await tester.pumpAndSettle();
      final surface = find.text(language == 'es' ? 'Arena' : 'Dirt').first;
      await shooter.tap('superficie', surface);
      // El punto de salida: un toque en la pista, del lado izquierdo.
      final track = tester.getRect(find.byType(TrackView).first);
      final start = Offset(track.left + track.width * 0.2, track.center.dy);
      shooter.taps['pista'] = [start.dx * 3, start.dy * 3];
      await shooter.shot('con_caballos');
      await tester.tapAt(start);
      await tester.pumpAndSettle();
      await shooter.mark('tabla', find.byType(LapsTable));
      await shooter.shot('salida');
      // Arranca, tres lapsos y detiene.
      await tester.tap(find.byType(LapsTable), warnIfMissed: false);
      await tester.pump();
      for (final ms in [12400, 12100, 11900]) {
        clock.advance(ms);
        await tester.tap(find.byType(LapsTable), warnIfMissed: false);
        await tester.pump();
      }
      clock.advance(6200);
      await frames(tester);
      await shooter.mark('gesto', find.byType(GestureStrip));
      await shooter.shot('corriendo', settle: false);
      await tester.fling(find.byType(GestureStrip), const Offset(0, -400), 1500);
      await frames(tester);
      await shooter.shot('detenido', settle: false);
      await tester.fling(find.byType(GestureStrip), const Offset(0, 400), 1500);
      await frames(tester, 10);
      await shooter.shot('guardado', settle: false);
      await shooter.save();
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('en vivo ($language)', (tester) async {
      final watching = liveJson(by: 'Ana Rojas', horses: const ['Rayo del Bajío'], totals: const [12400, 24500]);
      final phone = await demoPhone(
        tester,
        language: language,
        extraOverrides: [chronoClockProvider.overrideWithValue(FakeClock.new)],
        prepare: (phone) {
          phone.api.on('GET /live', [
            FakeReply(200, {
              'data': [watching],
            }),
          ]);
          phone.api.handle('GET /live/l1', (_) => FakeReply(200, liveWatchJson(watching)));
          phone.api.fallback = (request) {
            if (request.method == 'PUT' && request.path.startsWith('/live/')) {
              return const FakeReply(200, {'accepted': true, 'notified': 3, 'audience': 3, 'viewers': 2});
            }
            if (request.method == 'POST' && request.path.startsWith('/live/')) {
              return const FakeReply(200, {'ended': true});
            }
            return null;
          };
        },
      );
      go(tester, AppRoutes.home);
      await tester.pumpAndSettle();
      final shooter = Shooter(tester, 'chrono_live_$language');
      // Quien cronometra: con caballo, el botón EN VIVO.
      await tester.tap(find.text(l10n.workoutNoHorse));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Luna Tormenta').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.chronoHorsesDone(1)));
      await tester.pumpAndSettle();
      await shooter.tap('boton', find.byType(LiveButton));
      await shooter.tap('en_vivo_ahora', find.byType(LiveNowChip));
      await shooter.shot('con_caballo');
      await tester.tap(find.byType(LiveButton));
      await frames(tester, 4);
      await shooter.shot('transmitiendo', settle: false);
      // Se apaga sin cronometrar, para mirar la de otro.
      await tester.tap(find.byType(LiveButton));
      await frames(tester, 4);
      final stop = find.text(l10n.liveStopConfirm);
      if (stop.evaluate().isNotEmpty) {
        await tester.tap(stop);
        await frames(tester, 4);
      }
      await tester.pumpAndSettle(const Duration(seconds: 6));
      // Quien mira: «En vivo ahora», la lista y el visor.
      await tester.tap(find.byType(LiveNowChip));
      await tester.pumpAndSettle();
      await shooter.tap('rayo', find.text('Rayo del Bajío').last);
      await shooter.shot('lista');
      await tester.tap(find.text('Rayo del Bajío').last);
      await frames(tester, 10);
      await shooter.shot('visor', settle: false);
      await shooter.save();
      phone.api.handle(
        'GET /live/l1',
        (_) => FakeReply(200, liveWatchJson(liveJson(ended: true, endReason: 'stopped'))),
      );
      await tester.pump(const Duration(seconds: 3));
      await frames(tester, 4);
    });
  }
}
