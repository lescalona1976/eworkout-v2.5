import 'package:drift/native.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

// La base local abre, declara su versión de esquema y migra. El esquema 2 trae Caballos (360, § 5.1); el 3, Trabajos.
void main() {
  test('la base local abre en memoria con el esquema 3', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    expect(database.schemaVersion, 3);
    final row = await database.customSelect('SELECT 1 AS one').getSingle();
    expect(row.read<int>('one'), 1);
  });

  test('de la 1 a la 2: crea horse, userhorse, outbox y sync_state, con las llaves foráneas activas', () async {
    // Un teléfono con la base del tramo 1 (sin tablas).
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(setup: (raw) => raw.execute('PRAGMA user_version = 1')),
    );
    addTearDown(database.close);
    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name")
        .map((row) => row.read<String>('name'))
        .get();
    expect(
      tables,
      containsAll(['horse', 'userhorse', 'outbox', 'sync_state', 'workout', 'userhorseworkout', 'workoutcomment']),
    );
    final columns = await database
        .customSelect('PRAGMA table_info(userhorse)')
        .map((row) => row.read<String>('name'))
        .get();
    // Los nombres de la base y del API, tal cual.
    expect(columns, containsAll(['idUser', 'idHorse', 'accessType', 'firstAccessAt', 'syncState', 'dirtyFields']));
    final keys = await database.customSelect('PRAGMA foreign_keys').getSingle();
    expect(keys.read<int>('foreign_keys'), 1);
  });

  test('de la 2 a la 3: crea las tablas de Trabajos y vuelve a bajar todo desde el principio', () async {
    // Un teléfono con Caballos ya sincronizado: su cursor apunta al final.
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute('CREATE TABLE sync_state ("idUser" TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL DEFAULT \'\')')
          ..execute("INSERT INTO sync_state VALUES ('u1', 'cursor-viejo')")
          ..execute('PRAGMA user_version = 2'),
      ),
    );
    addTearDown(database.close);
    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name")
        .map((row) => row.read<String>('name'))
        .get();
    expect(tables, containsAll(['workout', 'userhorseworkout', 'workoutcomment']));
    final cursor = await database.customSelect('SELECT cursor FROM sync_state').getSingle();
    // Los trabajos que ya estaban en la nube bajan en la próxima vuelta.
    expect(cursor.read<String>('cursor'), '');
  });
}
