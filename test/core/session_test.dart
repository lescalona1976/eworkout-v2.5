import 'package:eworkout/core/api/api_client.dart';
import 'package:eworkout/core/session/app_notices.dart';
import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/session/session_models.dart';
import 'package:eworkout/core/storage/preferences.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

// La sesión, como eAuction: token en memoria, renovación única ante TOKEN_EXPIRED y salida sin tocar lo local.
void main() {
  Future<(TestPhone, ProviderContainer)> signedIn({Map<String, Object> preferences = const {}}) async {
    final phone = TestPhone();
    final container = ProviderContainer(overrides: await phone.overrides(preferenceValues: preferences));
    addTearDown(container.dispose);
    await container.read(sessionProvider.notifier).establish(AuthResult.fromJson(authResultJson()));
    return (phone, container);
  }

  Map<String, Object> renewed() => {
    ...authResultJson(refreshToken: 'refresh-token-renewed-0001'),
    'token': 'access-renewed',
  };

  test('ante TOKEN_EXPIRED renueva una vez y repite la petición con el token nuevo', () async {
    final (phone, container) = await signedIn();
    phone.api
      ..on('GET /horses', [
        FakeReply.error(401, 'TOKEN_EXPIRED'),
        const FakeReply(200, {'ok': true}),
      ])
      ..on('POST /auth/refresh', [FakeReply(200, renewed())]);

    final reply = await container.read(apiClientProvider).get('/horses');

    expect(reply['ok'], isTrue);
    expect(phone.api.calls('POST /auth/refresh'), hasLength(1));
    final calls = phone.api.calls('GET /horses');
    expect(calls, hasLength(2));
    expect(calls.first.headers['Authorization'], 'Bearer access-token');
    expect(calls.last.headers['Authorization'], 'Bearer access-renewed');
    expect(phone.store.values[SecureStore.refreshTokenKey], 'refresh-token-renewed-0001');
  });

  test('varias peticiones vencidas a la vez comparten una sola renovación', () async {
    final (phone, container) = await signedIn();
    phone.api.on('POST /auth/refresh', [FakeReply(200, renewed(), delay: const Duration(milliseconds: 20))]);
    final session = container.read(sessionProvider.notifier);
    final results = await Future.wait([session.refreshAccess(), session.refreshAccess(), session.refreshAccess()]);
    expect(results, everyElement(isTrue));
    expect(phone.api.calls('POST /auth/refresh'), hasLength(1));
  });

  test('si la renovación ya no vale, sale sin reactivar la bienvenida', () async {
    final (phone, container) = await signedIn(preferences: {'ew2_onboarding': false});
    phone.api.on('POST /auth/refresh', [FakeReply.error(401, 'INVALID_REFRESH_TOKEN')]);
    expect(await container.read(sessionProvider.notifier).refreshAccess(), isFalse);
    expect(container.read(sessionProvider).status, SessionStatus.signedOut);
    expect(phone.store.values[SecureStore.refreshTokenKey], isNull);
    expect(container.read(onboardingEnabledProvider), isFalse);
  });

  test('sin red, la renovación falla pero la sesión se queda', () async {
    final (phone, container) = await signedIn();
    // Sin respuesta registrada: error de conexión.
    expect(await container.read(sessionProvider.notifier).refreshAccess(), isFalse);
    expect(container.read(sessionProvider).status, SessionStatus.signedIn);
    expect(phone.store.values[SecureStore.refreshTokenKey], 'refresh-token-0123456789');
  });

  test('SESSION_KICKED: sale, avisa una vez y no reactiva la bienvenida', () async {
    final (phone, container) = await signedIn(preferences: {'ew2_onboarding': false});
    phone.api.on('POST /auth/refresh', [FakeReply.error(401, 'SESSION_KICKED')]);
    await container.read(sessionProvider.notifier).refreshAccess();
    expect(container.read(sessionProvider).status, SessionStatus.signedOut);
    expect(container.read(appNoticeProvider), AppNotice.sessionKicked);
    expect(container.read(onboardingEnabledProvider), isFalse);
  });

  test('cerrar sesión a propósito libera la ranura y reactiva la bienvenida, aun sin red', () async {
    final (phone, container) = await signedIn(preferences: {'ew2_onboarding': false});
    await container.read(sessionProvider.notifier).signOut();
    expect(phone.api.calls('POST /auth/logout'), hasLength(1));
    expect(container.read(sessionProvider).status, SessionStatus.signedOut);
    expect(container.read(onboardingEnabledProvider), isTrue);
    expect(phone.store.values[SecureStore.refreshTokenKey], isNull);
  });

  test('UPDATE_REQUIRED levanta el aviso de actualizar', () async {
    final (phone, container) = await signedIn();
    phone.api.on('GET /horses', [FakeReply.error(426, 'UPDATE_REQUIRED')]);
    await expectLater(container.read(apiClientProvider).get('/horses'), throwsA(anything));
    expect(container.read(appNoticeProvider), AppNotice.updateRequired);
  });
}
