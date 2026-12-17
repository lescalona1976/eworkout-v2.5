import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/onboarding/onboarding_screen.dart';
import 'package:eworkout/features/onboarding/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/app_harness.dart';
import '../support/fake_video.dart';

// El arranque y la bienvenida (maqueta 5), como eAuction: 2 s con el logo, y la bienvenida mientras esté encendida.
void main() {
  late FakeVideoPlatform video;

  setUp(() {
    video = FakeVideoPlatform();
    VideoPlayerPlatform.instance = video;
  });

  String location(WidgetTester tester) {
    final context = tester.element(find.byType(Scaffold).first);
    return GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
  }

  testWidgets('el arranque dura 2 s y, sin sesión y con la bienvenida encendida, va a la bienvenida', (tester) async {
    await TestPhone().pump(tester);
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(AppDuration.splashMinimum - const Duration(milliseconds: 100));
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(location(tester), AppRoutes.welcome);
    // Sin «?» en la bienvenida (Luis, 7-Dic).
    expect(find.byIcon(Icons.help_outline_rounded), findsNothing);
  });

  testWidgets('con la bienvenida apagada y sin sesión, el arranque va directo al login', (tester) async {
    await TestPhone().pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    expect(location(tester), AppRoutes.login);
  });

  testWidgets('con sesión guardada y la bienvenida apagada, abre directo adentro aunque no haya red', (tester) async {
    final phone = TestPhone(
      secure: {
        SecureStore.refreshTokenKey: 'refresh-token-0123456789',
        SecureStore.userKey: '{"id":"user-1","firstName":"Luis"}',
      },
    );
    // Sin respuesta para /auth/refresh: es como no tener red. La sesión se queda.
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    expect(location(tester), AppRoutes.home);
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    expect(container.read(sessionProvider).status, SessionStatus.signedIn);
    expect(phone.store.values[SecureStore.refreshTokenKey], 'refresh-token-0123456789');
  });

  testWidgets('la bienvenida: 7 videos, Siguiente, Empezar en la última y «Saltar» sale', (tester) async {
    await TestPhone().pump(tester, initialLocation: AppRoutes.welcome);
    await tester.pumpAndSettle();
    expect(find.text('BIENVENIDA'), findsOneWidget);
    expect(find.text('1 / 7'), findsOneWidget);
    expect(video.calls.first, contains('0_onboarding_es.mp4'));
    expect(video.volume, 0);

    for (var page = 2; page <= 7; page++) {
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
      expect(find.text('$page / 7'), findsOneWidget);
    }
    expect(find.text('Empezar'), findsOneWidget);
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    expect(location(tester), AppRoutes.login);
  });

  testWidgets('«Saltar» sale de la bienvenida y «Mostrar al iniciar» se guarda', (tester) async {
    final phone = TestPhone();
    await phone.pump(tester, initialLocation: AppRoutes.welcome);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mostrar al iniciar'));
    await tester.pumpAndSettle();
    expect(phone.preferences.onboardingEnabled, isFalse);
    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle();
    expect(location(tester), AppRoutes.login);
  });

  testWidgets('el selector de idioma cambia los textos y el video', (tester) async {
    final phone = TestPhone();
    await phone.pump(tester, initialLocation: AppRoutes.welcome);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();
    expect(find.text('WELCOME'), findsOneWidget);
    expect(phone.preferences.languageCode, 'en');
    expect(video.calls.any((call) => call.contains('0_onboarding_en.mp4')), isTrue);
  });

  testWidgets('sin red, el video avisa y se puede saltar', (tester) async {
    video.failing.add('https://api.echronometer.gelfensteinfarm.com/assets/onboarding/videos_v25/0_onboarding_es.mp4');
    await TestPhone().pump(tester, initialLocation: AppRoutes.welcome);
    await tester.pumpAndSettle();
    expect(find.text('No se pudo cargar el video.'), findsOneWidget);
    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle();
    expect(location(tester), AppRoutes.login);
  });

  test('las rutas al salir de la bienvenida: adentro con sesión, al login sin ella o bloqueada', () {
    expect(AppRoutes.afterWelcome(SessionStatus.signedIn), AppRoutes.home);
    expect(AppRoutes.afterWelcome(SessionStatus.signedOut), AppRoutes.login);
    expect(AppRoutes.afterWelcome(SessionStatus.locked), AppRoutes.login);
  });
}
