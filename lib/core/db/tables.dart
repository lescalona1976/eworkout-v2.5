import 'package:drift/drift.dart';

// Las tablas de la base local (360 de Caballos, § 5.1). Las columnas se llaman igual que en la base y el API (`build.yaml`:
// `case_from_dart_to_sql: preserve`). Las fechas del servidor se guardan como texto, tal como llegan (ISO), para no
// reinterpretar zonas; la hora del teléfono (`localUpdatedAt`) va como fecha de drift.

// Las columnas de sincronización, iguales en toda tabla de negocio (§ 5.1). Trabajos y el calendario las repiten.
mixin SyncColumns on Table {
  // La que dio el servidor, o 0 si nunca subió.
  IntColumn get version => integer().withDefault(const Constant(0))();
  TextColumn get serverUpdatedAt => text().nullable()();
  // Solo para ordenar «Por subir».
  DateTimeColumn get localUpdatedAt => dateTime().nullable()();
  // La lista JSON de los campos cambiados desde la última subida: la fusión por campos de un 409.
  TextColumn get dirtyFields => text().withDefault(const Constant('[]'))();
  // `synced`, `pending` o `quarantine`.
  TextColumn get syncState => text().withDefault(const Constant('synced'))();
  TextColumn get quarantineCode => text().nullable()();
}

@DataClassName('HorseRow')
class HorseTable extends Table with SyncColumns {
  @override
  String get tableName => 'horse';

  TextColumn get id => text()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get registrationNumber => text().nullable()();
  TextColumn get gender => text().nullable()();
  TextColumn get color => text().nullable()();
  TextColumn get breed => text().nullable()();
  TextColumn get sire => text().nullable()();
  TextColumn get dame => text().nullable()();
  // «2023-03-14».
  TextColumn get dob => text().nullable()();
  RealColumn get weight => real().nullable()();
  RealColumn get height => real().nullable()();
  // La lista JSON de la 2.3.1, como viene de la base.
  TextColumn get media => text().nullable()();
  IntColumn get status => integer().withDefault(const Constant(1))();
  TextColumn get registerDate => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  TextColumn get updatedBy => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('UserHorseRow')
class UserHorseTable extends Table with SyncColumns {
  @override
  String get tableName => 'userhorse';

  TextColumn get id => text()();
  TextColumn get idUser => text()();
  TextColumn get idHorse => text().references(HorseTable, #id, onDelete: KeyAction.cascade)();
  // Owner, Trainer, Guest, Blocked o Suspended (los dos últimos, bloqueado).
  TextColumn get accessType => text()();
  BoolColumn get isNew => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  // El corte de los trabajos del Guest (03-CABALLOS, § 3).
  TextColumn get firstAccessAt => text().nullable()();
  // «Bloqueado desde».
  TextColumn get accessChangedAt => text().nullable()();
  TextColumn get registerDate => text().nullable()();
  TextColumn get createdBy => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {idUser, idHorse},
  ];
}

// La cola de salida (§ 5.1): una fila por entidad, nunca una copia del dato. Al enviar se lee la fila actual.
@DataClassName('OutboxRow')
class OutboxTable extends Table {
  @override
  String get tableName => 'outbox';

  IntColumn get id => integer().autoIncrement()();
  // `horse` o `access` (el acceso propio, por el id del caballo). Trabajos agrega los suyos.
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  // `upsert` o `delete`.
  TextColumn get op => text()();
  // La cuenta dueña del cambio: lo de una cuenta nunca sube con la sesión de otra.
  TextColumn get idUser => text()();
  // `pending` o `quarantine`.
  TextColumn get state => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastCode => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  // El 360 pide UNIQUE (`entity`, `entityId`); se agrega la cuenta para que el pendiente de una cuenta que salió nunca se mezcle
  // con el de la que entró sobre el mismo caballo.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {entity, entityId, idUser},
  ];
}

// Hasta dónde bajó cada cuenta (`/sync/changes`).
@DataClassName('SyncStateRow')
class SyncStateTable extends Table {
  @override
  String get tableName => 'sync_state';

  TextColumn get idUser => text()();
  TextColumn get cursor => text().withDefault(const Constant(''))();
  BoolColumn get initialSyncCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get lastPullAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {idUser};
}
