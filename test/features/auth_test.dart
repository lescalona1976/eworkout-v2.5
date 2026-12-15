import 'dart:convert';
import 'dart:math';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/widgets/app_backdrop.dart';
import 'package:eworkout/design/widgets/app_code_field.dart';
import 'package:eworkout/design/widgets/app_text_field.dart';
import 'package:eworkout/features/auth/auth_rules.dart';
import 'package:eworkout/features/auth/screens/login_screen.dart';
import 'package:eworkout/features/auth/screens/verify_email_screen.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:eworkout/features/help/help_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

// El acceso conectado al API (maqueta 4): login, verificar el correo, límite de aparatos, crear cuenta y olvidé mi clave.
void main() {
  final l10n = AppLocalizationsEs();

  String location(WidgetTester tester) {
    final context = tester.element(find.byType(Scaffold).first);
    return GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
  }

  Finder field(String label) =>
      find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

  Map<String, dynamic> bodyOf(TestPhone phone, String route) =>
      jsonDecode(jsonEncode(phone.api.calls(route).last.data)) as Map<String, dynamic>;

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<TestPhone> openLogin(WidgetTester tester) async {
    final phone = TestPhone();
    await phone.pump(tester, initialLocation: AppRoutes.login);
    await tester.pumpAndSettle();
    return phone;
  }

  Future<void> fillLogin(WidgetTester tester) async {
    await tester.enterText(field(l10n.email), ' luis@ejemplo.com ');
    await tester.enterText(field(l10n.password), 'secreta1');
  }

  group('las reglas de los formularios', () {
    test('correo, clave, obligatorio y código, como el API', () {
      expect(AuthRules.email(l10n, ''), l10n.requiredField);
      expect(AuthRules.email(l10n, 'luis@'), l10n.invalidEmail);
      expect(AuthRules.email(l10n, ' luis@ejemplo.com '), isNull);
      expect(AuthRules.password(l10n, ''), l10n.requiredField);
      expect(AuthRules.password(l10n, '12345'), l10n.passwordTooShort);
      expect(AuthRules.password(l10n, '123456'), isNull);
      expect(AuthRules.required(l10n, '   '), l10n.requiredField);
      expect(AuthRules.isCode('123456'), isTrue);
      expect(AuthRules.isCode('12345a'), isFalse);
      expect(AuthRules.isCode('1234567'), isFalse);
    });

    test('el fondo del login nunca repite el anterior', () {
      final random = Random(7);
      var previous = AppBackdrop.next(random);
      for (var i = 0; i < 200; i++) {
        final next = AppBackdrop.next(random);
        expect(next, isNot(previous));
        expect(AppBackdrop.assets, contains(next));
        previous = next;
      }
    });

    test('la guardia: sin sesión o bloqueada, lo interno lleva al login; lo público no', () {
      expect(AppRoutes.guard(SessionStatus.signedOut, AppRoutes.home), AppRoutes.login);
      expect(AppRoutes.guard(SessionStatus.locked, AppRoutes.horses), AppRoutes.login);
      expect(AppRoutes.guard(SessionStatus.signedOut, AppRoutes.register), isNull);
      expect(AppRoutes.guard(SessionStatus.signedOut, AppRoutes.verifyEmail), isNull);
      expect(AppRoutes.guard(SessionStatus.unknown, AppRoutes.home), isNull);
      expect(AppRoutes.guard(SessionStatus.signedIn, AppRoutes.home), isNull);
    });
  });

  group('iniciar sesión', () {
    testWidgets('el login de la maqueta: «?», ES·EN, lema y sin invitado', (tester) async {
      await openLogin(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(l10n.tagline), findsOneWidget);
      expect(find.byKey(const ValueKey('language-en')), findsOneWidget);
      await tester.tap(find.byIcon(Icons.help_outline_rounded));
      await tester.pumpAndSettle();
      // El «?» abre el visor de la ayuda (help_test.dart prueba sus videos).
      expect(find.byType(HelpViewer), findsOneWidget);
    });

    testWidgets('vacío no envía y marca los campos', (tester) async {
      final phone = await openLogin(tester);
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.requiredField), findsNWidgets(2));
      expect(phone.api.requests, isEmpty);
    });

    testWidgets('con las credenciales correctas entra, guarda la sesión y manda el aparato y el idioma', (
      tester,
    ) async {
      final phone = await openLogin(tester);
      phone.api.on('POST /auth/login', [FakeReply(200, authResultJson())]);
      await fillLogin(tester);
      await tapText(tester, l10n.signIn);

      expect(location(tester), AppRoutes.home);
      expect(phone.store.values[SecureStore.refreshTokenKey], 'refresh-token-0123456789');
      final body = bodyOf(phone, 'POST /auth/login');
      expect(body['email'], 'luis@ejemplo.com');
      expect(body['deviceId'], 'device-test-1');
      expect(body['platform'], 'iOS');
      expect(body['language'], 'es');
    });

    testWidgets('las credenciales malas muestran el texto de la app, no el del servidor', (tester) async {
      final phone = await openLogin(tester);
      phone.api.on('POST /auth/login', [FakeReply.error(401, 'INVALID_CREDENTIALS')]);
      await fillLogin(tester);
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.errorInvalidCredentials), findsOneWidget);
      expect(location(tester), AppRoutes.login);
    });

    testWidgets('sin señal, la primera entrada lo dice y lo escrito se queda', (tester) async {
      final phone = await openLogin(tester);
      phone.network
        ..server = false
        ..setInterface(false);
      await tester.pumpAndSettle();
      await fillLogin(tester);
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.errorFirstSignInOffline), findsOneWidget);
      // La franja roja de arriba también lo dice.
      expect(find.text(l10n.networkOffline), findsOneWidget);
      // El campo de correo no admite espacios: queda el correo limpio.
      expect(find.text('luis@ejemplo.com'), findsOneWidget);
    });

    testWidgets('con red y el API apagado: el mensaje del servidor, no «sin señal»', (tester) async {
      // La prueba de Luis en el simulador (7-Dic): el teléfono tiene red y el API no contesta.
      final phone = await openLogin(tester);
      phone.network.server = false;
      await fillLogin(tester);
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.stateServerDownTitle), findsOneWidget);
      expect(find.text(l10n.stateActionServerDownBody), findsOneWidget);
      expect(find.text(l10n.errorFirstSignInOffline), findsNothing);
      expect(find.text(l10n.networkServerDown), findsOneWidget);
    });

    testWidgets('al volver el API, la franja dice «Conexión restablecida» y se va sola', (tester) async {
      final phone = await openLogin(tester);
      phone.network.server = false;
      await fillLogin(tester);
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.networkServerDown), findsOneWidget);
      phone.network.server = true;
      phone.api.on('POST /auth/login', [FakeReply.error(401, 'INVALID_CREDENTIALS')]);
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.networkBack), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
      expect(find.text(l10n.networkBack), findsNothing);
    });

    testWidgets('el límite de aparatos: libera el más viejo y entra', (tester) async {
      final phone = await openLogin(tester);
      phone.api
        ..on('POST /auth/login', [
          FakeReply.error(
            409,
            'DEVICE_LIMIT',
            details: {
              'maxDevices': 1,
              'devices': [
                {'deviceId': 'old-phone', 'platform': 'Android', 'deviceBrand': 'Samsung', 'deviceModel': 'A52'},
              ],
            },
          ),
          FakeReply(200, authResultJson()),
        ])
        ..on('POST /auth/devices/release', [
          const FakeReply(200, {'released': true}),
        ]);
      await fillLogin(tester);
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.deviceLimitTitle), findsOneWidget);
      expect(find.text('Samsung A52'), findsOneWidget);
      await tapText(tester, l10n.releaseAndSignIn);
      expect(bodyOf(phone, 'POST /auth/devices/release')['releaseDeviceId'], 'old-phone');
      expect(location(tester), AppRoutes.home);
    });
  });

  group('verificar el correo', () {
    Future<TestPhone> toVerify(WidgetTester tester) async {
      final phone = await openLogin(tester);
      phone.api.on('POST /auth/login', [
        FakeReply.error(403, 'EMAIL_NOT_VERIFIED', details: {'email': 'luis@ejemplo.com', 'resendAfterSeconds': 120}),
      ]);
      await fillLogin(tester);
      await tapText(tester, l10n.signIn);
      return phone;
    }

    testWidgets('sin verificar, el login lleva al código; el correcto abre la sesión', (tester) async {
      final phone = await toVerify(tester);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(find.text(l10n.verifyBody('luis@ejemplo.com')), findsOneWidget);
      expect(find.text(l10n.resendCodeIn('2:00')), findsOneWidget);

      phone.api.on('POST /auth/email/verify', [FakeReply(200, authResultJson())]);
      await tester.enterText(
        find.descendant(of: find.byType(AppCodeField), matching: find.byType(TextField)),
        '481516',
      );
      await tester.pumpAndSettle();

      final body = bodyOf(phone, 'POST /auth/email/verify');
      expect(body['code'], '481516');
      expect(body['email'], 'luis@ejemplo.com');
      expect(body['deviceId'], 'device-test-1');
      expect(location(tester), AppRoutes.home);
    });

    testWidgets('un código malo dice los intentos que quedan; reenviar espera los 2 minutos', (tester) async {
      final phone = await toVerify(tester);
      phone.api
        ..on('POST /auth/email/verify', [
          FakeReply.error(400, 'INVALID_CODE', details: {'attemptsLeft': 4}),
        ])
        ..on('POST /auth/email/code', [
          const FakeReply(200, {'sent': true, 'resendAfterSeconds': 120}),
        ]);
      await tester.enterText(
        find.descendant(of: find.byType(AppCodeField), matching: find.byType(TextField)),
        '000000',
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.verifyAttemptsLeft(4)), findsOneWidget);

      // Antes de los 2 minutos no se puede reenviar.
      await tester.tap(find.text(l10n.resendCodeIn('2:00')));
      await tester.pump();
      expect(phone.api.calls('POST /auth/email/code'), isEmpty);

      await tester.pump(const Duration(seconds: 120));
      await tapText(tester, l10n.resendCode);
      expect(phone.api.calls('POST /auth/email/code'), hasLength(1));
      expect(find.text(l10n.codeResent), findsOneWidget);
      expect(find.text(l10n.resendCodeIn('2:00')), findsOneWidget);
    });

    testWidgets('«Cámbialo» manda el correo nuevo con la clave y espera el código ahí', (tester) async {
      final phone = await toVerify(tester);
      phone.api.on('POST /auth/email/change', [
        const FakeReply(200, {'email': 'luis@nuevo.com', 'resendAfterSeconds': 120}),
      ]);
      await tapText(tester, l10n.changeEmailLink);
      await tester.enterText(field(l10n.newEmail), 'luis@nuevo.com');
      await tester.enterText(field(l10n.password).last, 'secreta1');
      await tapText(tester, l10n.change);

      final body = bodyOf(phone, 'POST /auth/email/change');
      expect(body['email'], 'luis@ejemplo.com');
      expect(body['newEmail'], 'luis@nuevo.com');
      expect(body['password'], 'secreta1');
      expect(find.text(l10n.verifyBody('luis@nuevo.com')), findsOneWidget);
    });
  });

  group('crear cuenta y olvidé mi clave', () {
    Future<void> fillRegister(WidgetTester tester) async {
      await tester.enterText(field(l10n.firstName), 'Luis');
      await tester.enterText(field(l10n.lastName), 'Escalona');
      await tester.enterText(field(l10n.email), 'luis@ejemplo.com');
      await tester.enterText(field(l10n.passwordWithRule), 'secreta1');
    }

    testWidgets('sin aceptar los términos no se crea; con ellos, va a verificar sin abrir sesión', (tester) async {
      final phone = await openLogin(tester);
      await tapText(tester, l10n.createAccount);
      await fillRegister(tester);
      await tester.ensureVisible(find.byIcon(Icons.person_add_alt_1_outlined));
      await tester.tap(find.byIcon(Icons.person_add_alt_1_outlined));
      await tester.pumpAndSettle();
      expect(find.text(l10n.acceptTermsRequired), findsOneWidget);
      expect(phone.api.requests, isEmpty);

      phone.api.on('POST /auth/register', [
        const FakeReply(201, {
          'verificationRequired': true,
          'email': 'luis@ejemplo.com',
          'resendAfterSeconds': 120,
          'devCode': '123456',
        }),
      ]);
      await tester.tap(find.byType(Checkbox));
      await tester.ensureVisible(find.byIcon(Icons.person_add_alt_1_outlined));
      await tester.tap(find.byIcon(Icons.person_add_alt_1_outlined));
      await tester.pumpAndSettle();

      final body = bodyOf(phone, 'POST /auth/register');
      expect(body['firstName'], 'Luis');
      expect(body['language'], 'es');
      expect(body.containsKey('phoneNumber'), isFalse);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      // Fuera de producción, el código de prueba se ve.
      expect(find.text(l10n.devCodeHint('123456')), findsOneWidget);
      final container = ProviderScope.containerOf(tester.element(find.byType(VerifyEmailScreen)));
      expect(container.read(sessionProvider).status, isNot(SessionStatus.signedIn));
    });

    testWidgets('olvidé mi clave: trae el correo del login, confirma con el aviso corto y vuelve al login', (
      tester,
    ) async {
      final phone = await openLogin(tester);
      phone.api.on('POST /auth/password/forgot', [
        const FakeReply(200, {'sent': true}),
      ]);
      await tester.enterText(field(l10n.email), 'luis@ejemplo.com');
      await tapText(tester, l10n.forgotPassword);
      expect(find.text('luis@ejemplo.com'), findsOneWidget);
      await tapText(tester, l10n.send);
      expect(bodyOf(phone, 'POST /auth/password/forgot')['email'], 'luis@ejemplo.com');
      expect(find.text(l10n.forgotSent('luis@ejemplo.com')), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(location(tester), AppRoutes.login);
    });
  });
}
