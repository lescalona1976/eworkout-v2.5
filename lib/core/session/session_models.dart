import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_models.freezed.dart';
part 'session_models.g.dart';

// El usuario tal como lo devuelve el API 2.0 (`PublicUser` en auth.repository.ts). Los nombres son los de la base. Parseo
// tolerante, como eAuction: lo que falte queda vacío.
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String email,
    @Default('') String phoneNumber,
    // La foto: la lista JSON de la 2.3.1 (`[{type, filename, …}]`), a veces como texto (02-MAS, sección 6). Se guarda tal cual;
    // aquí solo se mira si hay foto, para ofrecer quitarla.
    Object? profileMedia,
  }) = _AuthUser;

  const AuthUser._();

  factory AuthUser.fromJson(Map<String, dynamic> json) => _$AuthUserFromJson(json);

  bool get hasPhoto => switch (profileMedia) {
    null => false,
    final String text => text.trim().isNotEmpty && text.trim() != '[]' && text.trim() != 'null',
    final List<Object?> list => list.isNotEmpty,
    _ => true,
  };
}

// La respuesta del login, de verificar el correo y de la renovación.
@freezed
abstract class AuthResult with _$AuthResult {
  const factory AuthResult({
    required String token,
    required String refreshToken,
    // Segundos de vida del token de acceso (una hora).
    @Default(3600) int expiresIn,
    required AuthUser user,
  }) = _AuthResult;

  factory AuthResult.fromJson(Map<String, dynamic> json) => _$AuthResultFromJson(json);
}
