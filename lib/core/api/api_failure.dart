import 'dart:io';

import 'package:dio/dio.dart';

enum FailureKind {
  // Sin red o sin DNS: las credenciales quedan, y lo hecho sigue en el teléfono (local primero).
  noConnection,
  timeout,
  // 5xx sin código conocido.
  server,
  // El API respondió con `{error:{code,message}}`.
  api,
  unknown,
}

// El único error que sale del cliente de red, el mismo de eAuction 2.0. La app decide por `code`, nunca por el texto del
// servidor, que siempre viene en inglés (regla de oro del API).
class ApiFailure implements Exception {
  const ApiFailure(this.kind, {this.code, this.status, this.details});

  final FailureKind kind;
  final String? code;
  final int? status;
  final Object? details;

  static const invalidCredentials = 'INVALID_CREDENTIALS';
  static const invalidRefreshToken = 'INVALID_REFRESH_TOKEN';
  static const sessionKicked = 'SESSION_KICKED';
  static const unauthorized = 'UNAUTHORIZED';
  static const tokenExpired = 'TOKEN_EXPIRED';
  static const accountDisabled = 'ACCOUNT_DISABLED';
  // La cuenta se borró: solo lo dice a quien tenía una sesión abierta en ella. Este teléfono quita su copia.
  static const accountDeleted = 'ACCOUNT_DELETED';
  static const deviceLimit = 'DEVICE_LIMIT';
  static const updateRequired = 'UPDATE_REQUIRED';
  // El acceso del API 2.0 (01-ACCESO.md, messages.ts).
  static const emailNotVerified = 'EMAIL_NOT_VERIFIED';
  static const emailAlreadyVerified = 'EMAIL_ALREADY_VERIFIED';
  static const invalidCode = 'INVALID_CODE';
  static const codeExpired = 'CODE_EXPIRED';
  static const resendTooSoon = 'RESEND_TOO_SOON';

  bool hasCode(String value) => code == value;

  factory ApiFailure.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiFailure(FailureKind.timeout);
      case DioExceptionType.connectionError:
        return const ApiFailure(FailureKind.noConnection);
      case DioExceptionType.badResponse:
        return ApiFailure.fromResponse(error.response?.statusCode, error.response?.data);
      case DioExceptionType.unknown:
        if (error.error is SocketException || error.error is HttpException) {
          return const ApiFailure(FailureKind.noConnection);
        }
        return const ApiFailure(FailureKind.unknown);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
        return const ApiFailure(FailureKind.unknown);
    }
  }

  factory ApiFailure.fromResponse(int? status, Object? data) {
    if (data is Map && data['error'] is Map) {
      final error = data['error'] as Map;
      final code = error['code'];
      if (code is String && code.isNotEmpty) {
        return ApiFailure(FailureKind.api, code: code, status: status, details: error['details']);
      }
    }
    if (status != null && status >= 500) return ApiFailure(FailureKind.server, status: status);
    return ApiFailure(FailureKind.unknown, status: status);
  }

  @override
  String toString() => 'ApiFailure($kind, code: $code, status: $status)';
}
