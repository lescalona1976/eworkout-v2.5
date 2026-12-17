import 'package:eworkout/app/router.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:eworkout/l10n/app_localizations_en.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/support/fakes.dart';
import '../../test/support/horses_fixtures.dart';
import 'demo.dart';

// Las pantallas de los videos nuevos de la ayuda (Luis, 16-Dic): Tendencias (16) y compartir y recibir caballos (17), con la
// cuenta de demostración. Quien comparte en el enlace recibido es «Ana Rojas», inventada; el caballo, «Canela», también.
// `SHOTS=<carpeta> fvm flutter test tool/video/capture_extra_test.dart`.
void main() {
  setUpAll(loadVideoFonts);

  void go(WidgetTester tester, String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);

  Future<void> open(WidgetTester tester, String path) async {
    go(tester, AppRoutes.home);
    await tester.pumpAndSettle();
    go(tester, path);
    await tester.pumpAndSettle();
  }

  Future<void> closeSheet(WidgetTester tester) async {
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
  }

  for (final language in ['es', 'en']) {
    final AppLocalizations l10n = language == 'es' ? AppLocalizationsEs() : AppLocalizationsEn();

    testWidgets('tendencias ($language)', (tester) async {
      await demoPhone(tester, language: language);
      await open(tester, AppRoutes.trends);
      final shooter = Shooter(tester, 'trends_$language');
      await shooter.shot('arriba');
      final list = find.byType(Scrollable).last;
      await tester.drag(list, const Offset(0, -420));
      await tester.pumpAndSettle();
      await shooter.shot('medio');
      await tester.drag(list, const Offset(0, -420));
      await tester.pumpAndSettle();
      await shooter.shot('abajo');
      final why = find.text(l10n.trendsWhy);
      if (why.evaluate().isNotEmpty) {
        await tester.ensureVisible(why.first);
        await tester.pumpAndSettle();
        await tester.tap(why.first);
        await tester.pumpAndSettle();
        await shooter.shot('por_que');
        await closeSheet(tester);
      }
      await shooter.save();
    });

    testWidgets('compartir caballos ($language)', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
      final expires = DateTime.now().toUtc().add(const Duration(days: 7)).toIso8601String();
      await demoPhone(
        tester,
        language: language,
        prepare: (phone) {
          // Lo que la app pide después de aceptar (subir y sincronizar) se contesta bien: sin franja de «sin servidor».
          phone.api.fallback = (request) {
            return const FakeReply(200, {});
          };
          phone.api.on('POST /horses/h1/share-links', [
            FakeReply(201, {
              'url': 'https://api.echronometer.gelfensteinfarm.com/v2/h/Rk82Lm',
              'accessType': 'Trainer',
              'expiresAt': expires,
            }),
          ]);
          phone.api.on('GET /share-links/Qp4Zt9', [
            FakeReply(200, {
              'horse': horseJson(
                id: 'h7',
                name: 'Canela',
                gender: 'mare',
                color: 'Brown / Dark Brown',
                sire: 'Viento Sur',
                dame: 'Aurora',
              ),
              'accessType': 'Trainer',
              'sharedBy': {'firstName': 'Ana', 'lastName': 'Rojas'},
              'expiresAt': expires,
              'expired': false,
              'myAccess': null,
              'outcome': 'new',
            }),
          ]);
          phone.api.on('POST /share-links/Qp4Zt9/accept', [
            FakeReply(200, {
              'outcome': 'new',
              'horse': horseJson(
                id: 'h7',
                name: 'Canela',
                gender: 'mare',
                color: 'Brown / Dark Brown',
                sire: 'Viento Sur',
                dame: 'Aurora',
              ),
              'access': accessJson(id: 'a7', accessType: 'Trainer', isNew: true),
            }),
          ]);
        },
      );
      await open(tester, AppRoutes.horses);
      final shooter = Shooter(tester, 'share_$language');
      await shooter.tap('compartir', find.byTooltip(l10n.horseShare).first);
      await shooter.shot('lista');
      await tester.tap(find.byTooltip(l10n.horseShare).first);
      await tester.pumpAndSettle();
      await shooter.tap('trainer', find.text(l10n.accessTrainer).last);
      await shooter.tap('generar', find.text(l10n.horseShareCreate));
      await shooter.shot('hoja');
      await tester.tap(find.text(l10n.accessTrainer).last);
      await tester.pumpAndSettle();
      await shooter.shot('hoja_trainer');
      await tester.tap(find.text(l10n.horseShareCreate));
      await tester.pumpAndSettle();
      final copy = find.text(l10n.horseShareCopy);
      if (copy.evaluate().isNotEmpty) await shooter.tap('copiar', copy.first);
      final send = find.text(l10n.horseShareSend);
      if (send.evaluate().isNotEmpty) await shooter.tap('enviar', send.first);
      await shooter.shot('enlace');
      await closeSheet(tester);

      // Recibir: quien abre el enlace ve la vista previa; nada se agrega hasta «Aceptar».
      go(tester, '/h/Qp4Zt9');
      await tester.pumpAndSettle();
      await shooter.tap('aceptar', find.text(l10n.shareReceiveAccept));
      await shooter.shot('recibir');
      await tester.tap(find.text(l10n.shareReceiveAccept));
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await shooter.shot('aceptado', settle: false);
      await tester.pumpAndSettle(const Duration(seconds: 6));
      await shooter.shot('ficha_nueva');
      await open(tester, AppRoutes.horses);
      await shooter.shot('lista_nueva');
      await shooter.save();
    });
  }
}
