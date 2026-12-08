import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricKind {
  none,
  // Face ID.
  face,
  // Touch ID en iPhone; la huella en Android.
  fingerprint,
}

// Face ID o la huella, como eAuction. Solo confirma que es el dueño del teléfono: no guarda ni envía la clave.
class Biometrics {
  Biometrics([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<BiometricKind> kind() async {
    try {
      if (!await _auth.isDeviceSupported()) return BiometricKind.none;
      final enrolled = await _auth.getAvailableBiometrics();
      if (enrolled.contains(BiometricType.face)) return BiometricKind.face;
      if (enrolled.isNotEmpty) return BiometricKind.fingerprint;
    } catch (error) {
      debugPrint('Biometrics.kind => $error');
    }
    return BiometricKind.none;
  }

  // Cancelar, fallar o no tener biometría dan false: nunca una excepción.
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true);
    } catch (error) {
      debugPrint('Biometrics.authenticate => $error');
      return false;
    }
  }
}

final biometricsProvider = Provider<Biometrics>((ref) => Biometrics());

// Qué biometría tiene el teléfono. Se pregunta una vez por arranque.
final biometricKindProvider = FutureProvider<BiometricKind>((ref) => ref.watch(biometricsProvider).kind());
