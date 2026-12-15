import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/chronometer/chrono_services.dart';
import '../../features/legacy/legacy_database.dart';
import '../../features/legacy/legacy_values.dart';
import '../../features/more/chronometer_preferences.dart';
import '../../features/more/more_actions.dart';
import '../db/app_database.dart';
import '../files/file_uploads.dart';
import '../storage/preferences.dart';
import '../sync/sync_controller.dart';
import '../sync/sync_engine.dart';
import 'session_controller.dart';

// Quita del teléfono la copia de una cuenta borrada (360_PROMESAS_LEGALES_20261213, § 4; Luis, 13-Dic). Solo corre cuando el API
// confirmó que la cuenta ya no existe: cerrar sesión, una ranura liberada o un fallo de red nunca llegan aquí.
// - Se va todo lo de esa cuenta, también lo que faltaba por subir: ya no tiene a dónde ir.
// - Lo pendiente de otra cuenta en este teléfono se queda, como al cambiar de cuenta (`prepareAccount`).
// - Las fotos que se guardaron en la galería del teléfono no se tocan: son del usuario.
// La cuenta queda anotada hasta terminar: si la app se cierra a la mitad, sigue en el próximo arranque. Repetirla es seguro.
class AccountWiper {
  AccountWiper({
    required this.preferences,
    required this.engine,
    required this.files,
    required this.legacy,
    required this.currentUser,
    required this.idle,
    required this.resetChronometer,
    required this.clearCache,
  });

  final AppPreferences preferences;
  final SyncEngine engine;
  final FileUploads files;
  final LegacySource legacy;
  // La cuenta que está dentro ahora, si ya entró otra.
  final String? Function() currentUser;
  // Espera a que termine la sincronía en marcha: si no, volvería a escribir lo que se acaba de borrar.
  final Future<void> Function() idle;
  final Future<void> Function() resetChronometer;
  final Future<void> Function() clearCache;

  Future<void>? _running;

  AppDatabase get _db => engine.db;

  // Anota la cuenta. Va antes de cerrar la sesión: desde aquí, la limpieza no se pierde.
  Future<void> schedule(String idUser) =>
      preferences.setAccountsToWipe({...preferences.accountsToWipe, idUser}.toList());

  Future<void> run() {
    if (preferences.accountsToWipe.isEmpty) return Future.value();
    return _running ??= _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    // Las que fallen se quedan anotadas para el próximo arranque.
    final failed = <String>{};
    while (true) {
      final idUser = preferences.accountsToWipe.where((id) => !failed.contains(id)).firstOrNull;
      if (idUser == null) return;
      try {
        await idle();
        await _wipe(idUser);
        await preferences.setAccountsToWipe([
          for (final id in preferences.accountsToWipe)
            if (id != idUser) id,
        ]);
      } catch (error) {
        debugPrint('AccountWiper => ${error.runtimeType}');
        failed.add(idUser);
      }
    }
  }

  Future<void> _wipe(String idUser) async {
    final keep = currentUser() ?? '';
    // Una cuenta que volvió a entrar existe: no se borra nada suyo.
    if (keep == idUser) return;
    // Los archivos van antes que su fila: si algo se corta, la fila que queda dice cuáles faltan.
    await files.forgetAccount(idUser);
    await _db.transaction(() async {
      await (_db.delete(_db.outboxTable)..where((row) => row.idUser.equals(idUser))).go();
      await (_db.delete(_db.workoutCommentTable)..where((row) => row.idUser.equals(idUser))).go();
      await (_db.delete(_db.workoutMarkTable)..where((row) => row.idUser.equals(idUser))).go();
      await (_db.delete(_db.userHorseTable)..where((row) => row.idUser.equals(idUser))).go();
      await (_db.delete(_db.legacyImportTable)..where((row) => row.idUser.equals(idUser))).go();
      await (_db.delete(_db.workoutReceivedTable)..where((row) => row.idUser.equals(idUser))).go();
      // Sin nada suyo en la cola, sus caballos y sus trabajos salen como al entrar otra cuenta, que respeta lo pendiente ajeno.
      await engine.prepareAccount(keep);
    });
    await _forgetDraft(idUser);
    await preferences.setLiveJson(idUser, null);
    final owner = preferences.chronometerOwner;
    if (owner == idUser || (owner == null && keep.isEmpty)) await resetChronometer();
    await _forgetLegacy(idUser);
    try {
      await clearCache();
    } catch (error) {
      debugPrint('AccountWiper.cache => ${error.runtimeType}');
    }
  }

  // El cronómetro a medias, con sus notas, fotos y videos.
  Future<void> _forgetDraft(String idUser) async {
    final draft = ChronoDraft.tryParse(preferences.chronoDraftJson(idUser));
    if (draft != null) await files.dropChronoFiles([...draft.notes, for (final item in draft.media) item.path]);
    await preferences.setChronoDraftJson(idUser, null);
    await files.forgetRecording();
  }

  // La base de la 2.3.1 y sus archivos sueltos, solo si en ese teléfono no entró nadie más: es una sola para todas las cuentas.
  Future<void> _forgetLegacy(String idUser) async {
    if (!await legacy.exists()) return;
    final old = await legacy.read();
    if (old == null || old.users.length != 1 || old.users.single != idUser) return;
    final medias = [
      for (final row in [...old.horses, ...old.workouts]) row['media'],
      for (final item in old.queue) item.data['media'],
    ];
    for (final media in medias) {
      for (final file in legacyLocalFiles(media)) {
        final found = await legacy.media(file.path);
        if (found != null) await found.delete();
      }
    }
    await legacy.delete();
  }
}

final accountWiperProvider = Provider<AccountWiper>(
  (ref) => AccountWiper(
    preferences: ref.watch(preferencesProvider),
    engine: ref.watch(syncEngineProvider),
    files: ref.watch(fileUploadsProvider),
    legacy: ref.watch(legacySourceProvider),
    currentUser: () => ref.read(sessionProvider).user?.id,
    idle: () async {
      if (ref.read(syncControllerProvider.exists)) await ref.read(syncControllerProvider.notifier).idle;
    },
    resetChronometer: () => ref.read(chronometerPreferencesProvider.notifier).reset(),
    clearCache: clearCache,
  ),
);
