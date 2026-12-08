import '../../l10n/app_localizations.dart';

// Las reglas de los formularios del acceso: las mismas que valida el API (auth.schema.ts), para que el usuario vea el error antes
// de enviar (eAuction `auth_rules.dart`).
abstract final class AuthRules {
  static const minPasswordLength = 6;
  static const maxLength = 255;
  static const codeLength = 6;
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _code = RegExp(r'^\d{6}$');

  static bool isEmail(String value) => _email.hasMatch(value.trim());

  static bool isCode(String value) => _code.hasMatch(value);

  static String? required(AppLocalizations l10n, String? value) =>
      (value == null || value.trim().isEmpty) ? l10n.requiredField : null;

  static String? email(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) return l10n.requiredField;
    if (value.trim().length > maxLength || !isEmail(value)) return l10n.invalidEmail;
    return null;
  }

  static String? password(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) return l10n.requiredField;
    if (value.length < minPasswordLength) return l10n.passwordTooShort;
    return null;
  }
}
