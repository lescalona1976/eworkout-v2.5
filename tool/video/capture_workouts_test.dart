import 'package:eworkout/app/router.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:eworkout/l10n/app_localizations_en.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/support/fakes.dart';
import 'demo.dart';

// Las pantallas de la tanda 4 de la ayuda (Luis, 16-Dic): buscar y filtrar trabajos (6), los menús del carrusel (7), sus pestañas
// (8) y compartir (9), con la cuenta de demostración. `SHOTS=<carpeta> fvm flutter test tool/video/capture_workouts_test.dart`.
void main() {
  setUpAll(loadVideoFonts);

  void go(WidgetTester tester, String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);

  for (final language in ['es', 'en']) {
    final AppLocalizations l10n = language == 'es' ? AppLocalizationsEs() : AppLocalizationsEn();

    testWidgets('trabajos ($language)', (tester) async {
      final phone = await demoPhone(
        tester,
        language: language,
        prepare: (phone) => phone.api.fallback = (request) {
          if (request.method == 'POST' && request.path.endsWith('/share-links')) {
            return const FakeReply(201, {'url': 'https://api.echronometer.gelfensteinfarm.com/v2/w/Xk7pQ2'});
          }
          return null;
        },
      );
      go(tester, AppRoutes.workoutsOf(id: 'w1'));
      await tester.pumpAndSettle();
      final shooter = Shooter(tester, 'workouts_$language');
      await shooter.tap('filtros', find.text(l10n.workoutsFilters));
      await shooter.tap('anterior', find.text(l10n.pagerPrevious));
      await shooter.mark('contador', find.text(l10n.pagerCount(9, 9)));
      await shooter.tap('cronometro', find.text(l10n.navChronometer).last);
      await shooter.tap('caballo', find.text('Luna Tormenta').first);
      await shooter.tap('compartir', find.byIcon(Icons.share_outlined).first);
      await shooter.tap('galeria', find.text(l10n.workoutTabGallery(0)));
      await shooter.tap('datos', find.text(l10n.workoutTabData));
      await shooter.mark('tabla', find.text('1:00.20').last);
      await shooter.shot('trabajo');

      // El anterior.
      // El anterior (en la prueba el carrusel no se mueve con el dedo: se abre directo, el de hace 2 días).
      go(tester, AppRoutes.home);
      await tester.pumpAndSettle();
      go(tester, AppRoutes.workoutsOf(id: 'w4'));
      await tester.pumpAndSettle();
      await shooter.shot('anterior');
      go(tester, AppRoutes.home);
      await tester.pumpAndSettle();
      go(tester, AppRoutes.workoutsOf(id: 'w1'));
      await tester.pumpAndSettle();

      // Los filtros.
      await tester.tap(find.text(l10n.workoutsFilters));
      await tester.pumpAndSettle();
      await shooter.shot('filtros');
      await tester.tapAt(const Offset(195, 60));
      await tester.pumpAndSettle();

      // La galería y agregar.
      await tester.tap(find.text(l10n.workoutTabGallery(0)));
      await tester.pumpAndSettle();
      await shooter.tap('agregar', find.text(l10n.galleryAdd).last);
      await shooter.shot('galeria');
      await tester.tap(find.text(l10n.galleryAdd).last);
      await tester.pumpAndSettle();
      await shooter.shot('agregar');
      await tester.tapAt(const Offset(195, 60));
      await tester.pumpAndSettle();

      // Los datos, arriba y abajo.
      await tester.tap(find.text(l10n.workoutTabData));
      await tester.pumpAndSettle();
      await shooter.shot('datos');
      await tester.scrollUntilVisible(find.text(l10n.workoutDelete), 300, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      await shooter.mark('borrar', find.text(l10n.workoutDelete));
      await shooter.shot('datos_abajo');
      // De vuelta arriba y a la pestaña Trabajo: la cabecera con compartir se fue con el desplazamiento; se sale y se vuelve a entrar.
      go(tester, AppRoutes.home);
      await tester.pumpAndSettle();
      go(tester, AppRoutes.workoutsOf(id: 'w1'));
      await tester.pumpAndSettle();

      // Compartir: las opciones y copiar el enlace (el portapapeles no existe en la prueba: se simula).
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
      await tester.tap(find.byIcon(Icons.share_outlined).first);
      await tester.pumpAndSettle();
      await shooter.tap('mas', find.text(l10n.shareMore));
      await shooter.tap('copiar', find.text(l10n.shareCopy));
      await shooter.tap('enviar', find.text(l10n.shareSend));
      await shooter.shot('compartir');
      await tester.tap(find.text(l10n.shareCopy));
      await tester.pump();
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
        if (find.text(l10n.shareCopied).evaluate().isNotEmpty) break;
      }
      await shooter.shot('copiado', settle: false);
      await shooter.save();
      expect(phone.api.matching(r'share-links'), isNotEmpty);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });
  }
}
