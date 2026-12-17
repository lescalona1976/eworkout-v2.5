import 'package:eworkout/app/router.dart';
import 'package:eworkout/design/widgets/app_code_field.dart';
import 'package:eworkout/design/widgets/app_text_field.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:eworkout/l10n/app_localizations_en.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/support/fakes.dart';
import 'demo.dart';

// Las pantallas de la tanda 2 de la ayuda (Luis, 16-Dic): entrar (0), recuperar la clave (1), crear cuenta (2) y Más (15), con la
// cuenta de demostración. `SHOTS=<carpeta> fvm flutter test tool/video/capture_access_test.dart`.
void main() {
  setUpAll(loadVideoFonts);

  Finder field(String label) =>
      find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

  for (final language in ['es', 'en']) {
    final AppLocalizations l10n = language == 'es' ? AppLocalizationsEs() : AppLocalizationsEn();

    testWidgets('entrar ($language)', (tester) async {
      final phone = await demoPhone(tester, language: language, signedIn: false);
      phone.api.on('POST /auth/login', [
        FakeReply(200, {...authResultJson(), 'user': demoUser()}),
      ]);
      final shooter = Shooter(tester, 'login_$language');
      await shooter.tap('idioma', find.text(language == 'es' ? 'EN' : 'ES'));
      await shooter.mark('campos', field(l10n.email));
      await shooter.shot('vacio');
      await tester.enterText(field(l10n.email), 'demo@equitime.com');
      await tester.enterText(field(l10n.password), 'equitime');
      await shooter.shot('lleno');
      await shooter.tap('entrar', find.text(l10n.signIn).last);
      await shooter.tap('olvido', find.text(l10n.forgotPassword));
      await shooter.tap('crear', find.text(l10n.createAccount).last);
      await tester.tap(find.text(l10n.signIn).last);
      await tester.pumpAndSettle();
      await shooter.shot('adentro');
      await shooter.save();
    });

    testWidgets('recuperar la clave ($language)', (tester) async {
      final phone = await demoPhone(tester, language: language, signedIn: false);
      phone.api.on('POST /auth/password/forgot', [
        const FakeReply(200, {'sent': true}),
      ]);
      final shooter = Shooter(tester, 'forgot_$language');
      await tester.enterText(field(l10n.email), 'demo@equitime.com');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await shooter.tap('olvido', find.text(l10n.forgotPassword));
      await shooter.shot('login');
      await tester.tap(find.text(l10n.forgotPassword));
      await tester.pumpAndSettle();
      await shooter.tap('enviar', find.text(l10n.send).last);
      await shooter.mark('correo', field(l10n.email));
      await shooter.shot('olvido');
      await tester.tap(find.text(l10n.send).last);
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await shooter.shot('enviado', settle: false);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await shooter.save();
    });

    testWidgets('crear cuenta ($language)', (tester) async {
      final phone = await demoPhone(tester, language: language, signedIn: false);
      phone.api
        ..on('POST /auth/register', [
          const FakeReply(201, {'verificationRequired': true, 'email': 'demo@equitime.com', 'resendAfterSeconds': 120}),
        ])
        ..on('POST /auth/email/verify', [
          FakeReply(200, {...authResultJson(), 'user': demoUser()}),
        ]);
      final shooter = Shooter(tester, 'register_$language');
      await shooter.tap('crear', find.text(l10n.createAccount).last);
      await shooter.shot('login');
      await tester.tap(find.text(l10n.createAccount).last);
      await tester.pumpAndSettle();
      await shooter.mark('campos', field(l10n.firstName));
      await shooter.shot('vacio');
      await tester.enterText(field(l10n.firstName), 'Equitime');
      await tester.enterText(field(l10n.lastName), 'Demo');
      await tester.enterText(field(l10n.email), 'demo@equitime.com');
      await tester.enterText(field(l10n.phoneOptional), '8888 0000');
      await tester.enterText(field(l10n.passwordWithRule), 'equitime');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await shooter.shot('lleno');
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await shooter.tap('terminos', find.byType(Checkbox));
      await shooter.shot('terminos');
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byIcon(Icons.person_add_alt_1_outlined));
      await tester.pumpAndSettle();
      await shooter.tap('enviar', find.byIcon(Icons.person_add_alt_1_outlined));
      await shooter.shot('aceptado');
      await tester.tap(find.byIcon(Icons.person_add_alt_1_outlined));
      await tester.pumpAndSettle();
      final code = find.descendant(of: find.byType(AppCodeField), matching: find.byType(TextField));
      await shooter.tap('codigo', code);
      await shooter.shot('verificar');
      await tester.enterText(code, '481516');
      await tester.pumpAndSettle();
      await shooter.shot('adentro');
      await shooter.save();
    });

    testWidgets('más ($language)', (tester) async {
      await demoPhone(tester, language: language);
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(AppRoutes.more);
      await tester.pumpAndSettle();
      final shooter = Shooter(tester, 'more_$language');
      await shooter.mark('perfil', find.text('Equitime Demo'));
      await shooter.mark('aparatos', find.text(l10n.moreDevices));
      await shooter.mark('avisos', find.text(l10n.notifTitle));
      await shooter.tap('cronometro', find.text(l10n.moreChronometer));
      await shooter.mark('apariencia', find.text(l10n.moreAppearanceTitle));
      await shooter.shot('arriba');
      await tester.tap(find.text(l10n.moreChronometer));
      await tester.pumpAndSettle();
      await shooter.shot('preferencias');
      GoRouter.of(tester.element(find.byType(Scaffold).first)).pop();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(l10n.signOut), 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await shooter.mark('info', find.text(l10n.moreSupport));
      await shooter.mark('salir', find.text(l10n.signOut));
      await shooter.shot('abajo');
      await shooter.save();
    });
  }
}
