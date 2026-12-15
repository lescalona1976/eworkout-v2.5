import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config.dart';
import '../../core/storage/preferences.dart';
import 'app_link.dart';

// De dónde llegan los enlaces: `app_links`, cuyo stream entrega también el del arranque. Las pruebas lo cambian.
final appLinkSourceProvider = Provider<Stream<Uri>>((ref) => AppLinks().uriLinkStream);

// El enlace que llegó y todavía no se abrió (eAuction 2.0, `pending_link.dart`, decisión 44). Sin sesión espera, también si la
// app se cierra, hasta que se entra, y vence con el enlace (72 horas). El mismo enlace repetido en segundos se descarta: iOS lo
// entrega dos veces.
class PendingLink extends Notifier<Uri?> {
  static const _repeatWindow = Duration(seconds: 2);

  Uri? _last;
  DateTime? _lastAt;

  @override
  Uri? build() {
    final subscription = ref
        .watch(appLinkSourceProvider)
        .listen(receive, onError: (Object error) => debugPrint('PendingLink => $error'));
    ref.onDispose(subscription.cancel);
    return _stored();
  }

  void receive(Uri uri) {
    if (AppLink.parse(uri) == null) return;
    final now = DateTime.now();
    if (_last == uri && _lastAt != null && now.difference(_lastAt!) < _repeatWindow) return;
    _last = uri;
    _lastAt = now;
    // Primero se guarda y después se avisa: el aviso puede abrir el enlace y borrarlo en el acto (eAuction).
    unawaited(ref.read(preferencesProvider).setPendingLink(jsonEncode({'uri': '$uri', 'at': now.toIso8601String()})));
    state = uri;
  }

  // Ya se abrió: no vuelve a salir.
  void clear() {
    if (state == null) return;
    state = null;
    unawaited(ref.read(preferencesProvider).setPendingLink(null));
  }

  Uri? _stored() {
    final preferences = ref.read(preferencesProvider);
    final saved = preferences.pendingLink;
    if (saved == null) return null;
    try {
      final json = jsonDecode(saved) as Map<String, dynamic>;
      final at = DateTime.parse('${json['at']}');
      final uri = Uri.parse('${json['uri']}');
      if (DateTime.now().difference(at) < AppConfig.pendingLinkTtl && AppLink.parse(uri) != null) return uri;
    } catch (error) {
      debugPrint('PendingLink.stored => $error');
    }
    unawaited(preferences.setPendingLink(null));
    return null;
  }
}

final pendingLinkProvider = NotifierProvider<PendingLink, Uri?>(PendingLink.new);
