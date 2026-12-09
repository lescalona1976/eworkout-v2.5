import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/storage/preferences.dart';
import 'help_models.dart';

// La lista de la ayuda, local primero (06-AYUDA): lo guardado se muestra al instante y se refresca con `/help` en segundo
// plano. La primera vez, sin nada guardado, se espera la respuesta; si no llega, el error con «Reintentar». Una falla con
// algo guardado no se nota: queda lo guardado.
class HelpController extends AsyncNotifier<HelpList> {
  @override
  Future<HelpList> build() async {
    final saved = _saved();
    if (saved != null) {
      unawaited(_refresh());
      return saved;
    }
    return _fetch();
  }

  HelpList? _saved() {
    final json = ref.read(preferencesProvider).helpJson;
    if (json == null) return null;
    try {
      return HelpList.fromJson(jsonDecode(json));
    } catch (_) {
      return null;
    }
  }

  Future<HelpList> _fetch() async {
    final response = await ref.read(apiClientProvider).get('/help', authenticated: false);
    final list = HelpList.fromJson(response);
    if (list == null) throw const FormatException('GET /help');
    await ref.read(preferencesProvider).setHelpJson(jsonEncode(list.toJson()));
    return list;
  }

  Future<void> _refresh() async {
    try {
      final list = await _fetch();
      state = AsyncData(list);
    } catch (error) {
      debugPrint('HelpController.refresh => $error');
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}

final helpProvider = AsyncNotifierProvider<HelpController, HelpList>(HelpController.new);
