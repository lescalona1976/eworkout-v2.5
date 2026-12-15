import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables.dart';

part 'app_database.g.dart';

// La base local de la app (doc 01, 7-Dic: local primero, con drift). Todo lo que hace el usuario se guarda aquí primero y la
// sincronía lo sube sola. Cada tramo trae sus tablas, y cada cambio de esquema sube `schemaVersion` con su migración probada.
//
// Esquema 2 (tramo 3, Caballos; 360 § 5.1): `horse`, `userhorse`, `outbox` y `sync_state`. Solo se agregan tablas.
// Esquema 3 (tramo 4, Trabajos; 04-TRABAJOS § 4.1): `workout`, `userhorseworkout` y `workoutcomment`.
// Esquema 5 (tramo de archivos, 9-Dic): `file_upload`, la cola de las fotos y los archivos.
// Esquema 6 (la galería del trabajo, 9-Dic): `file_upload.ref`, qué archivo quitar.
// Esquema 7 (lo que dejó la 2.3.1, 13-Dic): `legacy_import`.
// Esquema 8 (recibir un trabajo, 14-Dic): `workout_received`.
@DriftDatabase(
  tables: [
    HorseTable,
    UserHorseTable,
    OutboxTable,
    SyncStateTable,
    WorkoutTable,
    WorkoutMarkTable,
    WorkoutCommentTable,
    FileUploadTable,
    LegacyImportTable,
    WorkoutReceivedTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  // Las pruebas la abren en memoria.
  AppDatabase.forTesting(super.executor);

  // Un archivo propio de la 2.5, distinto del `eworkout_local.db` de la 2.3.1 (SQLite v13): ese se lee para migrarlo sin perder
  // data, nunca se pisa.
  static const fileName = 'eworkout_v25';

  static QueryExecutor _openDefault() => driftDatabase(name: fileName);

  @override
  int get schemaVersion => 8;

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
      // De la 2 a la 3: las tres de Trabajos. Los trabajos ya bajados no existen todavía: la próxima sincronía los trae, porque
      // el cursor se reinicia (la bajada de Caballos ya pasó sin ellos).
      if (from < 3) {
        await m.createTable(workoutTable);
        await m.createTable(workoutMarkTable);
        await m.createTable(workoutCommentTable);
        await customStatement('UPDATE sync_state SET cursor = \'\'');
      }
      // De la 3 a la 4 (8-Dic): `workout.utcOffset` (la zona horaria) y otra bajada completa. La bajada repara los lapsos que
      // borraba la respuesta de mis marcas antes del arreglo del 8-Dic (solo en los simuladores de prueba: la 3 no salió).
      // Desde antes de la 3, la tabla ya nace con la columna.
      if (from == 3) await m.addColumn(workoutTable, workoutTable.utcOffset);
      if (from < 4) await customStatement('UPDATE sync_state SET cursor = \'\'');
      // De la 4 a la 5 (9-Dic): la cola de archivos. Solo se agrega una tabla; los datos no cambian.
      if (from < 5) await m.createTable(fileUploadTable);
      // De la 5 a la 6 (9-Dic): la columna `ref`. Desde antes de la 5, la tabla ya nace con ella.
      if (from == 5) await m.addColumn(fileUploadTable, fileUploadTable.ref);
      // De la 6 a la 7 (13-Dic): qué cuentas ya recuperaron lo de la 2.3.1. Solo se agrega una tabla.
      if (from < 7) await m.createTable(legacyImportTable);
      // De la 7 a la 8 (14-Dic): los trabajos recibidos por enlace. Solo se agrega una tabla; la próxima vuelta los trae.
      if (from < 8) await m.createTable(workoutReceivedTable);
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
