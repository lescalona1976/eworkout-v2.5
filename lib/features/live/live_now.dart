import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connectivity_controller.dart';
import '../../core/session/session_controller.dart';
import 'live_api.dart';

// Las transmisiones de otros que puedo ver ahora (`GET /live`): «En vivo ahora», y saber si un agendado ya va en vivo.

class LiveNow extends Notifier<List<LiveView>> {
  // Lo que se espera antes de abrir un aviso: sin respuesta, se abre lo de siempre.
  static const patience = Duration(seconds: 4);

  Future<void>? _running;

  @override
  List<LiveView> build() {
    ref.listen<String?>(sessionProvider.select((session) => session.user?.id), (_, _) => state = const []);
    return const [];
  }

  // Una consulta a la vez. Sin red se vacía: una transmisión vieja no se ofrece.
  Future<void> refresh() => _running ??= _refresh().whenComplete(() => _running = null);

  Future<void> _refresh() async {
    final session = ref.read(sessionProvider);
    if (!session.isSignedIn || ref.read(connectivityProvider).isDown) {
      state = const [];
      return;
    }
    var found = const <LiveView>[];
    try {
      found = [
        for (final live in await ref.read(liveApiProvider).list())
          if (!live.mine && !live.ended && live.horses.isNotEmpty) live,
      ];
    } on Object catch (error) {
      debugPrint('LiveNow => $error');
    }
    if (ref.mounted && ref.read(sessionProvider).user?.id == session.user?.id) state = found;
  }

  /// La transmisión que está ejecutando alguno de estos agendados, si otra persona ya la empezó.
  Future<LiveView?> forScheduled(Set<String> ids) async {
    if (ids.isEmpty) return null;
    await refresh().timeout(patience, onTimeout: () {});
    if (!ref.mounted) return null;
    return state.where((live) => live.horses.any((horse) => ids.contains(horse.idScheduled))).firstOrNull;
  }
}

final liveNowProvider = NotifierProvider<LiveNow, List<LiveView>>(LiveNow.new);
