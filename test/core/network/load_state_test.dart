import 'package:eworkout/core/api/api_failure.dart';
import 'package:eworkout/core/network/connectivity_controller.dart';
import 'package:eworkout/core/network/load_state.dart';
import 'package:eworkout/design/widgets/app_async_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool none(List<int> list) => list.isEmpty;

  test('cargando, con datos y vacío', () {
    expect(loadStateOf<List<int>>(const AsyncLoading(), isEmpty: none), AppLoadState.loading);
    expect(loadStateOf(const AsyncData([1]), isEmpty: none), AppLoadState.data);
    expect(loadStateOf(const AsyncData(<int>[]), isEmpty: none), AppLoadState.empty);
  });

  test('sin red y sin datos es un estado propio, distinto de vacío (doc 03 §4.6)', () {
    AppLoadState of(ApiFailure failure) => loadStateOf<List<int>>(AsyncError(failure, StackTrace.empty), isEmpty: none);
    expect(of(const ApiFailure(FailureKind.noConnection)), AppLoadState.offline);
    expect(of(const ApiFailure(FailureKind.timeout)), AppLoadState.serverDown);
    expect(of(const ApiFailure(FailureKind.server, status: 503)), AppLoadState.serverDown);
    expect(of(const ApiFailure(FailureKind.api, code: 'X', status: 400)), AppLoadState.error);
  });

  test('lo ya pintado se queda: con datos, una falla no vacía la pantalla (doc 03 §4.5)', () async {
    var fail = false;
    final loader = FutureProvider<List<int>>((ref) async {
      if (fail) throw const ApiFailure(FailureKind.noConnection);
      return [1, 2];
    });
    final container = ProviderContainer(retry: noAutomaticRetry);
    addTearDown(container.dispose);
    final sub = container.listen(loader, (_, _) {});
    addTearDown(sub.close);

    await container.read(loader.future);
    fail = true;
    container.invalidate(loader);
    await expectLater(container.read(loader.future), throwsA(isA<ApiFailure>()));

    final value = container.read(loader);
    expect(value.hasError && value.hasValue, isTrue);
    expect(loadStateOf(value, isEmpty: none), AppLoadState.data);
  });

  test('solo las fallas de red se recargan solas', () {
    expect(isNetworkFailure(const ApiFailure(FailureKind.noConnection)), isTrue);
    expect(isNetworkFailure(const ApiFailure(FailureKind.server, status: 502)), isTrue);
    expect(isNetworkFailure(const ApiFailure(FailureKind.api, code: 'X')), isFalse);
    expect(isNetworkFailure(StateError('x')), isFalse);
  });
}
