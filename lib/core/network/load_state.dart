import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/widgets/app_async_view.dart';
import '../api/api_failure.dart';

// Traduce el resultado de una carga al estado que pinta `AppAsyncView`, igual en todas las pantallas.
// Lo ya pintado se queda: si hay datos, una falla posterior no vacía la pantalla (doc 03 §4.5).
AppLoadState loadStateOf<T>(AsyncValue<T> value, {required bool Function(T data) isEmpty}) {
  if (value.hasValue) {
    return isEmpty(value.requireValue) ? AppLoadState.empty : AppLoadState.data;
  }
  if (value.hasError) return loadStateOfError(value.error);
  return AppLoadState.loading;
}

AppLoadState loadStateOfError(Object? error) => switch (error) {
  ApiFailure(kind: FailureKind.noConnection) => AppLoadState.offline,
  ApiFailure(kind: FailureKind.timeout || FailureKind.server) => AppLoadState.serverDown,
  _ => AppLoadState.error,
};

// Si la falla fue de red: es lo único que se recarga solo al volver la conexión.
bool isNetworkFailure(Object? error) =>
    error is ApiFailure &&
    (error.kind == FailureKind.noConnection || error.kind == FailureKind.timeout || error.kind == FailureKind.server);
