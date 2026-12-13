import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config.dart';
import '../api/api_client.dart';
import '../api/api_failure.dart';
import '../storage/preferences.dart';
import '../storage/secure_store.dart';
import 'account_wiper.dart';
import 'app_notices.dart';
import 'biometrics.dart';
import 'device_identity.dart';
import 'session_models.dart';

enum SessionStatus {
  // Aún no se leyó el almacenamiento (el arranque).
  unknown,
  // Sin sesión. En eWorkout no hay invitado (la 2.3.1): sin cuenta, solo el acceso.
  signedOut,
  // Hay sesión guardada y la biometría está activa: falta Face ID o la huella.
  locked,
  signedIn,
}

@immutable
class SessionState {
  const SessionState(this.status, [this.user]);

  final SessionStatus status;
  final AuthUser? user;

  bool get isSignedIn => status == SessionStatus.signedIn;
}

// La única sesión de la app, la de eAuction 2.0 (`session_controller.dart`). El token de acceso vive en memoria y dura una hora;
// el de renovación, en el almacenamiento seguro, dura 90 días. La clave nunca se guarda. Cerrar la sesión no toca lo guardado
// en el teléfono (drift): local primero.
class SessionController extends Notifier<SessionState> {
  String? _accessToken;
  DateTime? _accessExpiresAt;
  Future<bool>? _refreshing;
  Future<void>? _removing;
  // Se está borrando desde este teléfono: lo dice su pantalla, no el aviso.
  bool _deleting = false;
  // La última cuenta que el API confirmó borrada.
  String? _deletedUser;

  // Margen para no usar un token a segundos de vencer.
  static const _expiryMargin = Duration(seconds: 30);

  @override
  SessionState build() => const SessionState(SessionStatus.unknown);

  SecureStore get _store => ref.read(secureStoreProvider);
  ApiClient get _api => ref.read(apiClientProvider);

  // El token de acceso vigente, o null si venció o no hay sesión.
  String? get accessToken {
    final expires = _accessExpiresAt;
    if (_accessToken == null || expires == null || DateTime.now().isAfter(expires)) return null;
    return _accessToken;
  }

  // Para el cliente de red: el token vigente, renovándolo antes si hace falta.
  Future<String?> validAccessToken() async {
    if (!state.isSignedIn) return null;
    if (accessToken != null) return accessToken;
    return await refreshAccess() ? accessToken : null;
  }

  // Al arrancar, solo con lo guardado en el teléfono: no espera a la red. Sin señal, con sesión guardada, la app abre directo.
  Future<void> restore() async {
    await _restore();
    // Una cuenta borrada cuya limpieza se cortó: sigue sola.
    unawaited(ref.read(accountWiperProvider).run());
  }

  Future<void> _restore() async {
    final token = await _store.read(SecureStore.refreshTokenKey);
    if (token == null) {
      state = const SessionState(SessionStatus.signedOut);
      return;
    }

    final user = _decodeUser(await _store.read(SecureStore.userKey));
    if (ref.read(biometricEnabledProvider) && await ref.read(biometricsProvider).kind() != BiometricKind.none) {
      state = SessionState(SessionStatus.locked, user);
      return;
    }

    state = SessionState(SessionStatus.signedIn, user);
    // Confirma la sesión con el API en segundo plano: si la cerraron desde otro aparato, se avisa.
    unawaited(refreshAccess());
  }

  // Tras el login o la verificación del correo.
  Future<void> establish(AuthResult result) async {
    await _save(result);
    state = SessionState(SessionStatus.signedIn, result.user);
  }

  // Desbloquea la sesión guardada con Face ID o la huella.
  Future<bool> unlock(String reason) async {
    if (state.status != SessionStatus.locked) return false;
    if (!await ref.read(biometricsProvider).authenticate(reason)) return false;
    state = SessionState(SessionStatus.signedIn, state.user);
    unawaited(refreshAccess());
    return true;
  }

  // Una sola renovación a la vez, aunque la pidan varias peticiones juntas.
  Future<bool> refreshAccess() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    final token = await _store.read(SecureStore.refreshTokenKey);
    if (token == null || !ref.mounted) return false;
    final device = await ref.read(deviceIdentityProvider).load();
    if (!ref.mounted) return false;

    try {
      final json = await _api.post(
        '/auth/refresh',
        body: {'refreshToken': token, 'platform': device.platform, 'appVersion': AppConfig.appVersion},
        authenticated: false,
      );
      // La renovación pudo terminar después de cerrarse la sesión: entonces no toca nada.
      if (!ref.mounted) return false;
      final result = AuthResult.fromJson(json);
      await _save(result);
      if (state.isSignedIn) state = SessionState(SessionStatus.signedIn, result.user);
      return true;
    } on ApiFailure catch (failure) {
      // En la consola, el motivo: una renovación que falla sin cerrar la sesión deja las llamadas sin permiso (401
      // `UNAUTHORIZED`), y sin esta línea no se ve por qué (prueba de Luis, 8-Dic).
      debugPrint('SessionController.refresh => $failure');
      if (!ref.mounted) return false;
      if (failure.hasCode(ApiFailure.sessionKicked)) {
        await onKicked();
      } else if (failure.hasCode(ApiFailure.accountDeleted)) {
        await accountDeleted();
      } else if (failure.hasCode(ApiFailure.invalidRefreshToken) ||
          failure.hasCode(ApiFailure.accountDisabled) ||
          failure.hasCode(ApiFailure.unauthorized)) {
        // La sesión ya no vale: se sale sin ruido y sin reactivar la bienvenida. Lo local no se toca.
        await _clear();
        state = const SessionState(SessionStatus.signedOut);
      }
      // Sin red o con el servidor caído, la sesión se queda: un fallo pasajero no saca a nadie.
      return false;
    } catch (error) {
      debugPrint('SessionController.refresh => $error');
      return false;
    }
  }

  // Otro aparato liberó esta ranura. Se avisa una vez y se va al login. No reactiva la bienvenida ni apaga la biometría: el
  // usuario no cerró la sesión a propósito.
  Future<void> onKicked() async {
    final hadSession = state.status != SessionStatus.signedOut;
    await _clear();
    state = const SessionState(SessionStatus.signedOut);
    if (hadSession) ref.read(appNoticeProvider.notifier).show(AppNotice.sessionKicked);
  }

  // Cierre de sesión a propósito: libera la ranura en el API y deja el teléfono como recién instalado para la cuenta (eAuction,
  // Luis 10-Nov): la bienvenida se reactiva y la biometría se apaga. Lo guardado en el teléfono no se borra.
  Future<void> signOut() async {
    final token = await _store.read(SecureStore.refreshTokenKey);
    if (token != null) {
      try {
        await _api.post('/auth/logout', body: {'refreshToken': token}, authenticated: false);
      } on ApiFailure catch (failure) {
        // Sin red, la ranura se libera sola o desde la hoja del límite.
        debugPrint('SessionController.signOut => $failure');
      }
    }
    await _clear();
    await ref.read(onboardingEnabledProvider.notifier).set(true);
    await ref.read(biometricEnabledProvider.notifier).set(false);
    state = const SessionState(SessionStatus.signedOut);
  }

  // El perfil cambió en Más (`PATCH /me`, la foto): la sesión y lo guardado quedan al día.
  Future<void> updateUser(AuthUser user) async {
    if (!state.isSignedIn) return;
    await _store.write(SecureStore.userKey, jsonEncode(user.toJson()));
    state = SessionState(SessionStatus.signedIn, user);
  }

  // Borrar la cuenta desde este teléfono ([request] es el `DELETE /me`). Si la respuesta se perdió, se pregunta si alcanzó a
  // borrarse: sin una prueba del API, el fallo sale tal cual y no se toca nada.
  Future<void> deleteAccount(Future<void> Function() request) async {
    final idUser = state.user?.id;
    _deleting = true;
    try {
      await request();
    } on ApiFailure catch (failure) {
      if (failure.kind == FailureKind.noConnection || failure.kind == FailureKind.timeout) await refreshAccess();
      await _removing;
      if (idUser == null || _deletedUser != idUser) rethrow;
      return;
    } finally {
      _deleting = false;
    }
    await accountDeleted(notify: false);
  }

  // La cuenta ya no existe: la borraron aquí o desde otro teléfono (401 `ACCOUNT_DELETED`). El API ya cerró todo, así que no hay
  // logout que llamar (eAuction `accountDeleted`). Queda como recién instalada: vuelve la bienvenida, se apaga la biometría y se
  // quita su copia del teléfono (`AccountWiper`). Varias peticiones pueden decirlo a la vez: cuenta una.
  Future<void> accountDeleted({bool? notify}) {
    if (_removing != null) return _removing!;
    if (state.status == SessionStatus.signedOut) return Future.value();
    final show = notify ?? !_deleting;
    return _removing = _removeAccount(show).whenComplete(() => _removing = null);
  }

  Future<void> _removeAccount(bool notify) async {
    final idUser = state.user?.id;
    final wiper = ref.read(accountWiperProvider);
    if (idUser != null) await wiper.schedule(idUser);
    _deletedUser = idUser;
    await _clear();
    await ref.read(onboardingEnabledProvider.notifier).set(true);
    await ref.read(biometricEnabledProvider.notifier).set(false);
    state = const SessionState(SessionStatus.signedOut);
    if (notify) ref.read(appNoticeProvider.notifier).show(AppNotice.accountDeleted);
    // Sigue sola, con la pantalla ya fuera de la cuenta: puede esperar a que termine una sincronía.
    unawaited(wiper.run());
  }

  Future<void> _save(AuthResult result) async {
    _accessToken = result.token;
    _accessExpiresAt = DateTime.now().add(Duration(seconds: result.expiresIn)).subtract(_expiryMargin);
    await _store.write(SecureStore.refreshTokenKey, result.refreshToken);
    await _store.write(SecureStore.userKey, jsonEncode(result.user.toJson()));
  }

  Future<void> _clear() async {
    _accessToken = null;
    _accessExpiresAt = null;
    await _store.delete(SecureStore.refreshTokenKey);
    await _store.delete(SecureStore.userKey);
  }

  static AuthUser? _decodeUser(String? raw) {
    if (raw == null) return null;
    try {
      return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);
