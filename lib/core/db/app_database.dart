import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables.dart';

part 'app_database.g.dart';

// La base local de la app (doc 01, 7-Dic: local primero, con drift). Todo lo que hace el usuario se guarda aquí primero y la
// sincronía lo sube sola. Cada tramo trae sus tablas, y cada cambio de esquema sube `schemaVersion` con su migración probada.
//
// Esquema 2 (tramo 3, Caballos; 360 § 5.1): `horse`, `userhorse`, `outbox` y `sync_state`. Solo se agregan tablas.
@DriftDatabase(tables: [HorseTable, UserHorseTable, OutboxTable, SyncStateTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  // Las pruebas la abren en memoria.
  AppDatabase.forTesting(super.executor);

  // Un archivo propio de la 2.5, distinto del `eworkout_local.db` de la 2.3.1 (SQLite v13): ese se lee para migrarlo sin perder
  // data, nunca se pisa.
  static const fileName = 'eworkout_v25';

  static QueryExecutor _openDefault() => driftDatabase(name: fileName);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // De la 1 (sin tablas) a la 2: las cuatro de Caballos.
      if (from < 2) {
        await m.createTable(horseTable);
        await m.createTable(userHorseTable);
        await m.createTable(outboxTable);
        await m.createTable(syncStateTable);
      }
    },
    // Las llaves foráneas activas (§ 5.1): borrar un caballo borra sus accesos.
    beforeOpen: (details) async => customStatement('PRAGMA foreign_keys = ON'),
  );
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
