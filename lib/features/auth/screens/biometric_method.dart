import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/session/biometrics.dart';
import '../../../design/widgets/app_icons.dart';
import '../../../l10n/app_localizations.dart';

// El nombre que ve el usuario: Face ID, Touch ID o la huella (eAuction `biometric_method.dart`).
String biometricMethodName(AppLocalizations l10n, BiometricKind kind) => switch (kind) {
  BiometricKind.face => l10n.biometricFace,
  BiometricKind.fingerprint => Platform.isIOS ? l10n.biometricTouch : l10n.biometricFingerprint,
  BiometricKind.none => '',
};

// El glifo: la carita de Face ID, o la huella.
Widget biometricGlyph(BiometricKind kind) =>
    kind == BiometricKind.face ? const FaceIdIcon() : const Icon(Icons.fingerprint);
