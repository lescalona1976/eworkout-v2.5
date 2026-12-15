import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/api/api_client.dart';
import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_text_field.dart';
import 'package:eworkout/features/more/screens/chronometer_preferences_screen.dart';
import 'package:eworkout/features/more/screens/devices_screen.dart';
import 'package:eworkout/features/more/screens/profile_screen.dart';
import 'package:eworkout/features/more/screens/support_screen.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/app_harness.dart';
import '../support/fake_video.dart';
import '../support/fakes.dart';

// Más (tramo 2; maqueta `maqueta_mas_entrega1_20261208.html`), con el guion de `more_screen_test.dart` de eAuction: la lista por
// secciones, el perfil, la clave, borrar la cuenta, los aparatos, el soporte, la apariencia y las preferencias del cronómetro.
void main() {
  final l10n = AppLocalizationsEs();

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  Map<String, Object?> user({String firstName = 'Luis', Object? profileMedia}) => {
    ...(authResultJson()['user']! as Map<String, Object?>),
    'firstName': firstName,
    'profileMedia': profileMedia,
  };

  String location(WidgetTester tester) {
    final context = tester.element(find.byType(Scaffold).first);
    return GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
  }

  Map<String, dynamic> bodyOf(TestPhone phone, String route) =>
      jsonDecode(jsonEncode(phone.api.calls(route).last.data)) as Map<String, dynamic>;

  Finder field(String label) =>
      find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

  // La lista de Más se arma al bajar: lo de abajo aparece desplazándose.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, AppSize.touch, scrollable: find.byType(Scrollable).first);
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Con la sesión guardada en el teléfono, el arranque abre la app y se toca «Más».
  Future<(TestPhone, ProviderContainer)> openMore(WidgetTester tester, {Map<String, Object?>? saved}) async {
    final phone = TestPhone(
      secure: {
        SecureStore.refreshTokenKey: 'refresh-token-0123456789',
        SecureStore.userKey: jsonEncode(saved ?? user()),
      },
    );
    phone.api.on('POST /auth/refresh', [
      FakeReply(200, {...authResultJson(), 'user': saved ?? user()}),
    ]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    // El cronómetro no lleva la barra de pestañas (navegación v3): se llega por el ☰.
    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navMore).last);
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    return (phone, container);
  }

  testWidgets('la tarjeta y las secciones de la maqueta, con las flechas en una sola columna', (tester) async {
    await openMore(tester);
    expect(find.text('Luis Escalona'), findsOneWidget);
    expect(find.text('luis@ejemplo.com'), findsOneWidget);
    for (final text in ['TU CUENTA', 'CRONÓMETRO', 'LA APP', 'INFORMACIÓN']) {
      await reveal(tester, find.text(text));
      expect(find.text(text), findsOneWidget);
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    for (final text in [l10n.moreChronometer, l10n.moreSupport, l10n.moreClearCache]) {
      await reveal(tester, find.text(text));
      expect(find.text(text), findsOneWidget);
    }
    await reveal(tester, find.text(l10n.moreDeleteAccount));
    expect(find.text(l10n.signOut), findsOneWidget);
    // Lo retirado por Luis no aparece.
    expect(find.textContaining('Galería'), findsNothing);
    final edges = {
      for (final chevron in find.byIcon(Icons.chevron_right_rounded).evaluate())
        tester.getTopRight(find.byWidget(chevron.widget)).dx.round(),
    };
    expect(edges, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('el perfil envía solo lo que cambió y deja la sesión al día; el correo no se edita', (tester) async {
    final (phone, container) = await openMore(tester);
    phone.api.on('PATCH /me', [FakeReply(200, user(firstName: 'Luis Alberto'))]);
    await tapVisible(tester, find.text('Luis Escalona'));
    expect(find.byType(ProfileScreen), findsOneWidget);
    final email = tester.widget<TextField>(
      find.descendant(of: find.widgetWithText(AppTextField, l10n.email), matching: find.byType(TextField)),
    );
    expect(email.controller?.text, 'luis@ejemplo.com');
    expect(email.enabled, isFalse);
    expect(find.text(l10n.profileEmailReadOnly), findsOneWidget);

    await tester.enterText(field(l10n.profileFirstName), 'Luis Alberto');
    await tapVisible(tester, find.text(l10n.profileSave));
    expect(find.text(l10n.profileSaved), findsOneWidget);
    expect(bodyOf(phone, 'PATCH /me'), {'firstName': 'Luis Alberto'});
    expect(container.read(sessionProvider).user?.firstName, 'Luis Alberto');
  });

  testWidgets('la foto: sin foto no ofrece quitarla; con foto, la quita con profileMedia null', (tester) async {
    final media = [
      {'type': 'image', 'filename': 'profile_a.jpg'},
    ];
    final (phone, container) = await openMore(tester, saved: user(profileMedia: media));
    phone.api.on('PATCH /me', [FakeReply(200, user())]);
    await tapVisible(tester, find.text('Luis Escalona'));
    await tester.tap(find.bySemanticsLabel(l10n.profilePhoto));
    await tester.pumpAndSettle();
    expect(find.text(l10n.profilePhotoCamera), findsOneWidget);
    await tester.tap(find.text(l10n.profilePhotoRemove));
    await tester.pumpAndSettle();
    expect(bodyOf(phone, 'PATCH /me'), {'profileMedia': null});
    expect(container.read(sessionProvider).user?.hasPhoto, isFalse);

    await tester.tap(find.bySemanticsLabel(l10n.profilePhoto));
    await tester.pumpAndSettle();
    expect(find.text(l10n.profilePhotoRemove), findsNothing);
  });

  testWidgets('cambiar la clave: si no coinciden lo dice; si la actual no es correcta, también', (tester) async {
    final (phone, _) = await openMore(tester);
    phone.api.on('POST /me/password', [FakeReply.error(401, 'INVALID_CREDENTIALS')]);
    await tapVisible(tester, find.text(l10n.moreChangePassword));
    await tester.enterText(field(l10n.passwordCurrent), 'vieja-123');
    await tester.enterText(field(l10n.passwordNew), 'nueva-123');
    await tester.enterText(field(l10n.passwordRepeat), 'otra-123');
    await tester.tap(find.text(l10n.passwordChangeAction));
    await tester.pumpAndSettle();
    expect(find.text(l10n.passwordMismatch), findsOneWidget);
    expect(phone.api.calls('POST /me/password'), isEmpty);

    await tester.enterText(field(l10n.passwordRepeat), 'nueva-123');
    await tester.tap(find.text(l10n.passwordChangeAction));
    await tester.pumpAndSettle();
    expect(find.text(l10n.passwordWrong), findsOneWidget);
    expect(bodyOf(phone, 'POST /me/password'), {'currentPassword': 'vieja-123', 'newPassword': 'nueva-123'});
  });

  testWidgets('borrar la cuenta: el API comprueba la clave, la sesión se olvida y vuelve la bienvenida', (
    tester,
  ) async {
    final (phone, container) = await openMore(tester);
    phone.api.on('DELETE /me', [
      const FakeReply(200, {'deleted': true}),
    ]);
    await tapVisible(tester, find.text(l10n.moreDeleteAccount));
    expect(find.text(l10n.deleteAccountTitle), findsOneWidget);
    await tester.enterText(field(l10n.deleteAccountPassword), 'Clave-123');
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    expect(bodyOf(phone, 'DELETE /me'), {'currentPassword': 'Clave-123'});
    expect(container.read(sessionProvider).isSignedIn, isFalse);
    expect(phone.store.values[SecureStore.refreshTokenKey], isNull);
    expect(phone.api.calls('POST /auth/logout'), isEmpty);
    expect(phone.preferences.onboardingEnabled, isTrue);
    expect(location(tester), AppRoutes.welcome);
  });

  testWidgets('la cuenta se borró desde otro teléfono: lo dice y lleva a la bienvenida', (tester) async {
    final (phone, container) = await openMore(tester);
    phone.api.on('GET /me/devices', [FakeReply.error(401, 'ACCOUNT_DELETED')]);
    final call = expectLater(container.read(apiClientProvider).get('/me/devices'), throwsA(anything));
    await tester.pumpAndSettle();
    await call;
    await tester.pumpAndSettle();
    expect(find.text(l10n.accountDeletedTitle), findsOneWidget);
    expect(find.text(l10n.accountDeletedBody), findsOneWidget);
    expect(container.read(sessionProvider).isSignedIn, isFalse);
    await tester.tap(find.text(l10n.accountDeletedAction));
    await tester.pumpAndSettle();
    expect(find.text(l10n.accountDeletedTitle), findsNothing);
    expect(location(tester), AppRoutes.welcome);
  });

  testWidgets('la ranura se liberó desde otro teléfono estando dentro: el aviso se ve sobre el login', (tester) async {
    final (phone, container) = await openMore(tester);
    phone.api.on('GET /me/devices', [FakeReply.error(401, 'SESSION_KICKED')]);
    final call = expectLater(container.read(apiClientProvider).get('/me/devices'), throwsA(anything));
    await tester.pumpAndSettle();
    await call;
    await tester.pumpAndSettle();
    expect(find.text(l10n.kickedTitle), findsOneWidget);
    expect(location(tester), AppRoutes.login);
  });

  testWidgets('borrar la cuenta sin red: no se borra nada en el teléfono y lo dice', (tester) async {
    final (phone, container) = await openMore(tester);
    phone.network
      ..server = false
      ..setInterface(false);
    await tapVisible(tester, find.text(l10n.moreDeleteAccount));
    await tester.enterText(field(l10n.deleteAccountPassword), 'Clave-123');
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    // La versión compacta del mensaje de Mis dispositivos, junto al botón.
    expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
    expect(find.text(l10n.stateActionOfflineBody), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(container.read(sessionProvider).isSignedIn, isTrue);
  });

  testWidgets('mis aparatos: este sin «Liberar»; el otro se libera con la clave; y los accesos', (tester) async {
    final (phone, _) = await openMore(tester);
    phone.api
      ..on('GET /me/devices', [
        const FakeReply(200, {
          'devices': [
            {
              'deviceId': 'a',
              'deviceBrand': 'Apple',
              'deviceModel': 'iPhone 15',
              'city': 'San José',
              'country': 'CR',
              'lastSeenAt': '2026-12-08 09:40:00',
              'current': true,
            },
            {
              'deviceId': 'b',
              'deviceBrand': 'Samsung',
              'deviceModel': 'S24',
              'city': 'Heredia',
              'country': 'CR',
              'lastSeenAt': '2026-12-03 18:12:00',
              'current': false,
            },
          ],
        }),
      ])
      ..on('GET /me/logins', [
        const FakeReply(200, {
          'logins': [
            {'registerDate': '2026-12-08 09:40:00', 'city': 'San José', 'regionName': 'San José', 'country': 'CR'},
          ],
        }),
      ])
      ..on('POST /auth/devices/release', [
        const FakeReply(200, {'released': true}),
      ]);
    await tapVisible(tester, find.text(l10n.moreDevices));
    expect(find.byType(DevicesScreen), findsOneWidget);
    expect(find.text('Apple iPhone 15 · ${l10n.devicesThis}'), findsOneWidget);
    expect(find.text(l10n.moreDevicesCount(2)), findsOneWidget);
    expect(find.text(l10n.devicesRelease), findsOneWidget);
    expect(find.text('San José, CR'), findsOneWidget);

    await tester.tap(find.text(l10n.devicesRelease));
    await tester.pumpAndSettle();
    expect(find.text(l10n.devicesReleaseTitle('Samsung S24')), findsOneWidget);
    await tester.enterText(field(l10n.passwordCurrent), 'Clave-123');
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(l10n.devicesRelease)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.devicesReleased), findsOneWidget);
    expect(bodyOf(phone, 'POST /auth/devices/release'), {
      'email': 'luis@ejemplo.com',
      'password': 'Clave-123',
      'releaseDeviceId': 'b',
    });
  });

  testWidgets('mis aparatos sin red: el estado de eAuction, con reintentar', (tester) async {
    final (phone, _) = await openMore(tester);
    phone.network
      ..server = false
      ..setInterface(false);
    await tapVisible(tester, find.text(l10n.moreDevices));
    expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
  });

  testWidgets('soporte: menos de 10 caracteres no sale; el envío dice el número de solicitud', (tester) async {
    final (phone, _) = await openMore(tester);
    phone.api.on('POST /me/support', [
      const FakeReply(200, {'sent': true, 'requestNumber': 1765206000}),
    ]);
    await tapVisible(tester, find.text(l10n.moreSupport));
    expect(find.byType(SupportScreen), findsOneWidget);
    expect(find.text(l10n.supportReplyTo('luis@ejemplo.com')), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'corto');
    await tapVisible(tester, find.text(l10n.supportSend));
    expect(find.text(l10n.supportTooShort), findsOneWidget);
    expect(phone.api.calls('POST /me/support'), isEmpty);

    await tester.enterText(find.byType(TextFormField), '  El cronómetro no guarda el lapso.  ');
    await tapVisible(tester, find.text(l10n.supportSend));
    expect(bodyOf(phone, 'POST /me/support'), {'message': 'El cronómetro no guarda el lapso.'});
    expect(find.text(l10n.supportSent('1765206000')), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(SupportScreen), findsNothing);
  });

  testWidgets('la apariencia se elige en su hoja y se guarda en el teléfono', (tester) async {
    final (phone, _) = await openMore(tester);
    await tapVisible(tester, find.text(l10n.moreAppearanceTitle));
    await tester.tap(find.text(l10n.moreAppearanceDark));
    await tester.pumpAndSettle();
    expect(phone.preferences.themeMode, 'dark');
    expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness, Brightness.dark);
  });

  testWidgets('preferencias del cronómetro: un cambio se guarda al instante y sube a la cuenta', (tester) async {
    final (phone, _) = await openMore(tester);
    phone.api.handle('PUT /me/preferences', (request) {
      final body = Map<String, dynamic>.from(request.data as Map);
      return FakeReply(200, {...body, 'applied': true});
    });
    await tapVisible(tester, find.text(l10n.moreChronometer));
    expect(find.byType(ChronometerPreferencesScreen), findsOneWidget);
    await tapVisible(tester, find.text(l10n.prefSaveOnStop));
    expect(bodyOf(phone, 'PUT /me/preferences')['chronometer']['isSaveOnStop'], isTrue);
    expect(phone.preferences.chronometerPending, isFalse);
    expect(jsonDecode(phone.preferences.chronometerJson!)['isSaveOnStop'], isTrue);
    // La confirmación es el aviso corto de abajo, no un mensaje fijo arriba.
    expect(find.text(l10n.prefSaved), findsOneWidget);
    expect(find.text(l10n.prefPending), findsNothing);

    await tapVisible(tester, find.text(l10n.surfaceTurf));
    expect(bodyOf(phone, 'PUT /me/preferences')['chronometer']['workoutSurface'], 'Turf');
  });

  testWidgets('videos grandes con datos: «Preguntar» de entrada; se cambia en su hoja y queda solo en el teléfono', (
    tester,
  ) async {
    final (phone, _) = await openMore(tester);
    await tapVisible(tester, find.text(l10n.moreChronometer));
    await reveal(tester, find.text(l10n.prefBigVideo));
    expect(find.text(l10n.prefBigVideoAsk), findsOneWidget);
    await tapVisible(tester, find.text(l10n.prefBigVideo));
    expect(find.text(l10n.prefBigVideoHint), findsOneWidget);
    await tester.tap(find.text(l10n.prefBigVideoWifi));
    await tester.pumpAndSettle();
    expect(find.text(l10n.prefSavedPhone), findsOneWidget);
    expect(phone.preferences.bigVideoUpload, 'wifiOnly');
    expect(find.text(l10n.prefBigVideoWifi), findsOneWidget);
    // Es del teléfono: no sube a la cuenta.
    expect(phone.api.calls('PUT /me/preferences'), isEmpty);
  });

  testWidgets('sin red, el cambio queda en el teléfono; cerrar sesión avisa y Cancelar no sale', (tester) async {
    final (phone, container) = await openMore(tester);
    phone.network
      ..server = false
      ..setInterface(false);
    await tapVisible(tester, find.text(l10n.moreChronometer));
    await tapVisible(tester, find.text(l10n.prefPaddock));
    expect(phone.preferences.chronometerPending, isTrue);
    expect(jsonDecode(phone.preferences.chronometerJson!)['isPaddock'], isTrue);
    expect(find.text(l10n.prefPending), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.back));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(l10n.signOut));
    expect(find.text(l10n.signOutPendingTitle), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(container.read(sessionProvider).isSignedIn, isTrue);
  });

  testWidgets('cerrar sesión con todo subido: sin preguntar, como eAuction, y vuelve la bienvenida', (tester) async {
    final (phone, container) = await openMore(tester);
    phone.api.on('POST /auth/logout', [
      const FakeReply(200, {'ok': true}),
    ]);
    await tapVisible(tester, find.text(l10n.signOut));
    expect(find.text(l10n.signOutPendingTitle), findsNothing);
    expect(container.read(sessionProvider).isSignedIn, isFalse);
    expect(phone.api.calls('POST /auth/logout'), hasLength(1));
    expect(location(tester), AppRoutes.welcome);
  });
}
