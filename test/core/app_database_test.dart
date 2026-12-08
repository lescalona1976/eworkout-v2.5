import 'package:drift/native.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

// La base local abre y declara su versión de esquema. Cuando lleguen las tablas, aquí van sus migraciones probadas.
void main() {
  test('la base local abre en memoria con el esquema 1', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    expect(database.schemaVersion, 1);
    final row = await database.customSelect('SELECT 1 AS one').getSingle();
    expect(row.read<int>('one'), 1);
  });
}
