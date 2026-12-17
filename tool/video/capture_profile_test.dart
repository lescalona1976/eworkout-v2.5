import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/session/biometrics.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:eworkout/l10n/app_localizations_en.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test/support/app_harness.dart';
import '../../test/support/fakes.dart';

// Las pantallas de la 2.5 para los videos de la ayuda (Luis, 16-Dic): el teléfono de prueba con datos de demostración, nunca de
// gente real. No es una prueba: va fuera de `test/` y se corre a mano con
// `SHOTS=<carpeta> fvm flutter test tool/video/capture_profile_test.dart`. Cada cuadro sale en PNG de 1170 × 2532. La carpeta va
// por variable de entorno y no por `--dart-define`, que obliga a recompilar los recursos nativos.
final _shots = Platform.environment['SHOTS'] ?? 'build/video_shots';

Future<void> _loadFonts() async {
  final poppins = FontLoader('Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    poppins.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
  }
  await poppins.load();
  // Los íconos de Material y Roboto, de la copia de Flutter fijada con FVM.
  const sdk = '.fvm/flutter_sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> file(String name) async => ByteData.sublistView(await File('$sdk/$name').readAsBytes());
  await (FontLoader('MaterialIcons')..addFont(file('MaterialIcons-Regular.otf'))).load();
  final roboto = FontLoader('Roboto');
  for (final name in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']) {
    roboto.addFont(file(name));
  }
  await roboto.load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('arranque', (tester) async {
    final phone = TestPhone();
    await phone.pump(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() async {
      final image = await captureImage(find.byType(MaterialApp).evaluate().first);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final out = File('$_shots/splash.png');
      await out.create(recursive: true);
      await out.writeAsBytes(bytes!.buffer.asUint8List());
    });
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
  });

  for (final language in ['es', 'en']) {
    testWidgets('perfil ($language)', (tester) async {
      final AppLocalizations l10n = language == 'es' ? AppLocalizationsEs() : AppLocalizationsEn();
      final demo = {
        ...(authResultJson()['user']! as Map<String, Object?>),
        'firstName': 'Equitime',
        'lastName': 'Demo',
        'email': 'demo@equitime.com',
        'phoneNumber': '8888 0000',
      };
      final phone = TestPhone(
        secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(demo)},
        biometric: BiometricKind.face,
      );
      phone.api.on('POST /auth/refresh', [
        FakeReply(200, {...authResultJson(), 'user': demo}),
      ]);
      phone.api.on('PATCH /me', [
        FakeReply(200, {...demo, 'phoneNumber': '8888 1234'}),
      ]);
      await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, 'ew2_language': language});
      await tester.pump(AppDuration.splashMinimum);
      await tester.pumpAndSettle();

      var index = 0;
      // Dónde toca la mano en cada cuadro, en píxeles de la captura (× 3), para armar el video.
      final taps = <String, List<double>>{};
      Future<void> tap(String name, Finder finder) async {
        await tester.pumpAndSettle();
        final center = tester.getCenter(finder.first);
        taps[name] = [center.dx * 3, center.dy * 3];
      }

      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        // Las imágenes de los recursos se decodifican fuera del reloj falso.
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            final widget = element.widget as Image;
            await precacheImage(widget.image, element);
          }
        });
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final image = await captureImage(find.byType(MaterialApp).evaluate().first);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final out = File('$_shots/profile_$language/${(index++).toString().padLeft(2, '0')}_$name.png');
          await out.create(recursive: true);
          await out.writeAsBytes(bytes!.buffer.asUint8List());
        });
      }

      // Más, por el ☰ como en la app.
      await tester.tap(find.byType(AppMenuButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.navMore).last);
      await tap('mas', find.text('Equitime Demo'));
      await shot('mas');
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(AppRoutes.moreProfile);
      await tap('perfil', find.byIcon(Icons.photo_camera_rounded));
      await shot('perfil');
      // La hoja de la foto, y se cierra sin elegir.
      await tester.tap(find.byIcon(Icons.photo_camera_rounded).first);
      await shot('foto');
      await tester.tapAt(const Offset(195, 60));
      await tester.pumpAndSettle();
      // El teléfono corregido.
      final field = find.byWidgetPredicate((w) => w is TextField && w.controller?.text == '8888 0000');
      await tap('telefono', field);
      await tester.enterText(field, '8888 1234');
      await shot('telefono');
      await tap('biometria', find.byType(Switch));
      await tester.tap(find.byType(Switch).first);
      await shot('biometria');
      await tester.ensureVisible(find.text(l10n.profileSave));
      await tap('guardar', find.text(l10n.profileSave));
      await shot('guardar');
      await tester.tap(find.text(l10n.profileSave));
      await tester.pump(const Duration(milliseconds: 400));
      await shot('guardado');
      await tester.runAsync(() => File('$_shots/profile_$language/taps.json').writeAsString(jsonEncode(taps)));
    });
  }
}
