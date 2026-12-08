import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

// La base local de la app (doc 01, 7-Dic: local primero, con drift). Todo lo que hace el usuario se guarda aquí primero y la
// sincronía lo sube sola. Todavía sin tablas de dominio: cada tramo trae las suyas, y cada cambio de esquema sube
// `schemaVersion` con su migración probada.
@DriftDatabase(tables: [])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  // Las pruebas la abren en memoria.
  AppDatabase.forTesting(super.executor);

  // Un archivo propio de la 2.5, distinto del `eworkout_local.db` de la 2.3.1 (SQLite v13): ese se lee para migrarlo sin perder
  // data, nunca se pisa.
  static const fileName = 'eworkout_v25';

  static QueryExecutor _openDefault() => driftDatabase(name: fileName);

  @override
  int get schemaVersion => 1;
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
