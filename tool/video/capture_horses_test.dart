import 'package:eworkout/app/router.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:eworkout/l10n/app_localizations_en.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/support/fakes.dart';
import 'demo.dart';

// Las pantallas de la tanda 5 de la ayuda (Luis, 16-Dic): la lista de caballos (10), las funciones del caballo (11) y el
// calendario (13), con la cuenta de demostración. `SHOTS=<carpeta> fvm flutter test tool/video/capture_horses_test.dart`.
void main() {
  setUpAll(loadVideoFonts);

  void go(WidgetTester tester, String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);

  Future<void> open(WidgetTester tester, String path) async {
    go(tester, AppRoutes.home);
    await tester.pumpAndSettle();
    go(tester, path);
    await tester.pumpAndSettle();
  }

  // Cierra la hoja abierta tocando la parte oscura de arriba.
  Future<void> closeSheet(WidgetTester tester) async {
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
  }

  for (final language in ['es', 'en']) {
    final AppLocalizations l10n = language == 'es' ? AppLocalizationsEs() : AppLocalizationsEn();

    testWidgets('caballos ($language)', (tester) async {
      // Los usuarios del caballo, inventados: la cuenta de demostración y dos más.
      await demoPhone(
        tester,
        language: language,
        prepare: (phone) => phone.api.on('GET /horses/h1/users', [
          const FakeReply(200, {
            'users': [
              {'idUser': 'demo', 'firstName': 'Equitime', 'lastName': 'Demo', 'accessType': 'Owner', 'isYou': true},
              {'idUser': 'u2', 'firstName': 'Ana', 'lastName': 'Rojas', 'accessType': 'Trainer', 'isYou': false},
              {'idUser': 'u3', 'firstName': 'Pedro', 'lastName': 'Mora', 'accessType': 'Guest', 'isYou': false},
            ],
          }),
        ]),
      );
      await open(tester, AppRoutes.horses);
      final shooter = Shooter(tester, 'horses_$language');
      await shooter.tap('agregar', find.text(l10n.horsesAdd).first);
      await shooter.tap('buscar', find.text(l10n.horsesSearchHint));
      await shooter.tap('orden', find.byIcon(Icons.sort_rounded));
      await shooter.tap('favoritos', find.textContaining(l10n.horsesFilterFavorites(1)));
      await shooter.tap('estrella', find.byIcon(Icons.star_rounded).at(1));
      await shooter.tap('mas', find.byIcon(Icons.more_horiz_rounded).first);
      await shooter.tap('entrenar', find.byTooltip(l10n.horseTrain).first);
      await shooter.tap('editar', find.byTooltip(l10n.horseEdit).first);
      await shooter.tap('tendencias', find.byTooltip(l10n.horseTrends).first);
      await shooter.tap('usuarios', find.byTooltip(l10n.horseUsers).first);
      await shooter.tap('compartir', find.byTooltip(l10n.horseShare).first);
      await shooter.tap('caballo', find.text('Luna Tormenta').first);
      await shooter.shot('lista');

      await tester.tap(find.byIcon(Icons.sort_rounded));
      await tester.pumpAndSettle();
      await shooter.shot('orden');
      await closeSheet(tester);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
      await tester.pumpAndSettle();
      await shooter.shot('mas');
      await closeSheet(tester);

      await tester.tap(find.byTooltip(l10n.horseShare).first);
      await tester.pumpAndSettle();
      await shooter.shot('compartir');
      await closeSheet(tester);

      await open(tester, AppRoutes.horseNew);
      await shooter.shot('nuevo');

      // La ficha: las pestañas se tocan; la ruta con `tab` solo vale al abrir desde un enlace.
      await open(tester, AppRoutes.horseDetail('h1'));
      final data = tester.getCenter(find.text(l10n.horseTabData));
      final tabs = [data, data + const Offset(118, 0), data + const Offset(236, 0)];
      shooter.taps['tab_datos'] = [tabs[0].dx * 3, tabs[0].dy * 3];
      shooter.taps['tab_trabajos'] = [tabs[1].dx * 3, tabs[1].dy * 3];
      shooter.taps['tab_tendencias'] = [tabs[2].dx * 3, tabs[2].dy * 3];
      await shooter.shot('ficha');
      await tester.tapAt(tabs[1]);
      await tester.pumpAndSettle();
      await shooter.shot('ficha_trabajos');
      await tester.tapAt(tabs[2]);
      await tester.pumpAndSettle();
      await shooter.shot('ficha_tendencias');

      await open(tester, AppRoutes.horseEdit('h1'));
      await shooter.shot('editar');
      await open(tester, AppRoutes.horseUsers('h1'));
      await shooter.tap('ana', find.text('Ana Rojas'));
      await shooter.shot('usuarios');
      await tester.tap(find.text('Ana Rojas'));
      await tester.pumpAndSettle();
      await shooter.shot('acceso');
      await closeSheet(tester);

      // El calendario: el mes, un día con trabajos hechos y agendar.
      await open(tester, AppRoutes.calendar);
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await shooter.tap('agendar', find.text(l10n.scheduleAction).first);
      await shooter.tap('hechos', find.text(l10n.calendarFilterDone(9)));
      await shooter.tap('agendados', find.text(l10n.calendarFilterScheduled(4)));
      await shooter.tap('ayer', find.text('${yesterday.day}').first);
      await shooter.tap('hoy', find.text(l10n.calendarToday));
      await shooter.tap('mes', find.text(l10n.calendarMonth));
      await shooter.shot('calendario');
      await tester.tap(find.text('${yesterday.day}').first);
      await tester.pumpAndSettle();
      await shooter.shot('calendario_ayer');
      await tester.tap(find.text(l10n.scheduleAction).first);
      await tester.pumpAndSettle();
      await shooter.shot('agendar');
      await shooter.save();
    });
  }
}
