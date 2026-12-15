import 'package:drift/native.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

// La base local abre, declara su versión de esquema y migra. El esquema 2 trae Caballos (360, § 5.1); el 3, Trabajos;
// el 5, la cola de archivos.
void main() {
  test('la base local abre en memoria con el esquema 8', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    expect(database.schemaVersion, 8);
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

  test('de la 3 a la 4: suma workout.utcOffset sin perder filas y vuelve a bajar todo (repara los lapsos)', () async {
    // Un teléfono con el esquema 3: la tabla de trabajos sin la columna, y un trabajo con los lapsos borrados por el error.
    final v3 = AppDatabase.forTesting(NativeDatabase.memory());
    final created = await v3.customSelect("SELECT sql FROM sqlite_master WHERE name = 'workout'").getSingle();
    await v3.close();
    final createV3 = created.read<String>('sql').replaceAll(RegExp(r',\s*"utcOffset" INTEGER NULL'), '');
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute('CREATE TABLE sync_state ("idUser" TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL DEFAULT \'\')')
          ..execute("INSERT INTO sync_state VALUES ('u1', 'cursor-viejo')")
          ..execute(createV3)
          ..execute("INSERT INTO workout (id, date) VALUES ('w1', '2026-12-01T06:00:00')")
          ..execute('PRAGMA user_version = 3'),
      ),
    );
    addTearDown(database.close);
    final columns = await database
        .customSelect('PRAGMA table_info(workout)')
        .map((row) => row.read<String>('name'))
        .get();
    expect(columns, contains('utcOffset'));
    final row = await database.customSelect("SELECT id, utcOffset, laps FROM workout").getSingle();
    expect(row.read<String>('id'), 'w1');
    expect(row.read<int?>('utcOffset'), isNull);
    final cursor = await database.customSelect('SELECT cursor FROM sync_state').getSingle();
    expect(cursor.read<String>('cursor'), '');
  });

  test('de la 4 a la 5: crea file_upload y no vuelve a bajar nada', () async {
    // Un teléfono con el esquema 4 al día: su cursor apunta al final.
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute('CREATE TABLE sync_state ("idUser" TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL DEFAULT \'\')')
          ..execute("INSERT INTO sync_state VALUES ('u1', 'cursor-al-dia')")
          ..execute('PRAGMA user_version = 4'),
      ),
    );
    addTearDown(database.close);
    final columns = await database
        .customSelect('PRAGMA table_info(file_upload)')
        .map((row) => row.read<String>('name'))
        .get();
    expect(
      columns,
      containsAll(['idUser', 'purpose', 'target', 'op', 'path', 'ticket', 'allowCellular', 'attempts', 'ref']),
    );
    final cursor = await database.customSelect('SELECT cursor FROM sync_state').getSingle();
    expect(cursor.read<String>('cursor'), 'cursor-al-dia');
  });

  test('de la 5 a la 6: suma file_upload.ref sin perder lo que espera', () async {
    final v5 = AppDatabase.forTesting(NativeDatabase.memory());
    final created = await v5.customSelect("SELECT sql FROM sqlite_master WHERE name = 'file_upload'").getSingle();
    await v5.close();
    final createV5 = created.read<String>('sql').replaceAll(RegExp(r',\s*"ref" TEXT NULL'), '');
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(createV5)
          ..execute(
            "INSERT INTO file_upload (id, idUser, purpose, target, op, createdAt) "
            "VALUES ('f1', 'u1', 'horse', 'h1', 'upload', 0)",
          )
          ..execute('PRAGMA user_version = 5'),
      ),
    );
    addTearDown(database.close);
    final row = await database.customSelect('SELECT id, ref FROM file_upload').getSingle();
    expect(row.read<String>('id'), 'f1');
    expect(row.read<String?>('ref'), isNull);
  });

  test('de la 6 a la 7: crea legacy_import sin tocar lo demás', () async {
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute('CREATE TABLE sync_state ("idUser" TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL DEFAULT \'\')')
          ..execute("INSERT INTO sync_state VALUES ('u1', 'cursor-al-dia')")
          ..execute('PRAGMA user_version = 6'),
      ),
    );
    addTearDown(database.close);
    expect(await database.select(database.legacyImportTable).get(), isEmpty);
    final cursor = await database.customSelect('SELECT cursor FROM sync_state').getSingle();
    expect(cursor.read<String>('cursor'), 'cursor-al-dia');
  });

  test('de la 7 a la 8: crea workout_received sin tocar lo demás', () async {
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute('CREATE TABLE sync_state ("idUser" TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL DEFAULT \'\')')
          ..execute("INSERT INTO sync_state VALUES ('u1', 'cursor-al-dia')")
          ..execute('PRAGMA user_version = 7'),
      ),
    );
    addTearDown(database.close);
    expect(await database.select(database.workoutReceivedTable).get(), isEmpty);
    final cursor = await database.customSelect('SELECT cursor FROM sync_state').getSingle();
    expect(cursor.read<String>('cursor'), 'cursor-al-dia');
  });
}
