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

// ----------------------------------------------------------------------------------------------------------------- Trabajos
// Tramo 4 (04-TRABAJOS, § 4.1). El trabajo como lo manda `/sync/changes`, con sus lapsos en una columna JSON: se escriben una
// sola vez (el API no admite cambiarlos) y siempre se leen juntos, así que no hace falta otra tabla en el teléfono.

@DataClassName('WorkoutRow')
class WorkoutTable extends Table with SyncColumns {
  @override
  String get tableName => 'workout';

  TextColumn get id => text()();
  // Null: sin caballo (el 59 % de los trabajos de la 2.3.1).
  TextColumn get idHorse => text().nullable()();
  // La hora del teléfono sin zona, como la guarda la 2.3.1: «2026-12-08T06:42:10».
  TextColumn get date => text()();
  TextColumn get trainer => text().withDefault(const Constant(''))();
  TextColumn get jockey => text().withDefault(const Constant(''))();
  TextColumn get racecourse => text().withDefault(const Constant(''))();
  TextColumn get surface => text().withDefault(const Constant(''))();
  TextColumn get distance => text().withDefault(const Constant(''))();
  TextColumn get workoutType => text().withDefault(const Constant(''))();
  TextColumn get workoutTime => text().withDefault(const Constant(''))();
  TextColumn get trackCondition => text().withDefault(const Constant(''))();
  // JSON, como viene.
  TextColumn get weatherData => text().nullable()();
  TextColumn get media => text().nullable()();
  TextColumn get customColor => text().withDefault(const Constant(''))();
  BoolColumn get isCalendar => boolean().withDefault(const Constant(false))();
  // El comentario del creador (el de otros va en `workoutcomment`).
  TextColumn get comments => text().withDefault(const Constant(''))();
  BoolColumn get isVisibleComments => boolean().withDefault(const Constant(false))();
  TextColumn get sessionId => text().nullable()();
  IntColumn get actualDistanceFurlongs => integer().nullable()();
  // El desfase con UTC del lugar donde se cronometró, en minutos (zona horaria, Luis 8-Dic; migración 004 del API). Null en los
  // trabajos viejos: se muestran con la hora del lugar, como siempre.
  IntColumn get utcOffset => integer().nullable()();
  // JSON: `[{lap, timeMs, totalMs, speedMph}]`, de la vuelta 1 en adelante. La pantalla los muestra al revés (Luis, 8-Dic).
  TextColumn get laps => text().withDefault(const Constant('[]'))();
  TextColumn get registerDate => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  TextColumn get createdByName => text().withDefault(const Constant(''))();
  TextColumn get updatedBy => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// Mis marcas en un trabajo (`userhorseworkout`): favorito y «Nuevo». Una fila por cuenta y trabajo.
@DataClassName('WorkoutMarkRow')
class WorkoutMarkTable extends Table {
  @override
  String get tableName => 'userhorseworkout';

  TextColumn get idUser => text()();
  TextColumn get idWorkout => text().references(WorkoutTable, #id, onDelete: KeyAction.cascade)();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isNew => boolean().withDefault(const Constant(false))();
  DateTimeColumn get localUpdatedAt => dateTime().nullable()();
  TextColumn get dirtyFields => text().withDefault(const Constant('[]'))();
  TextColumn get syncState => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {idUser, idWorkout};
}

// Un comentario por persona y trabajo (N2), visible o privado. El del creador va en el trabajo.
@DataClassName('WorkoutCommentRow')
class WorkoutCommentTable extends Table {
  @override
  String get tableName => 'workoutcomment';

  TextColumn get id => text()();
  // Sin llave foránea: un comentario puede bajar antes que su trabajo (otra página de `/sync/changes`). Se borra a mano con él.
  TextColumn get idWorkout => text()();
  TextColumn get idUser => text()();
  TextColumn get comments => text().withDefault(const Constant(''))();
  BoolColumn get isVisibleComments => boolean().withDefault(const Constant(false))();
  TextColumn get firstName => text().withDefault(const Constant(''))();
  TextColumn get lastName => text().withDefault(const Constant(''))();
  TextColumn get updatedAt => text().nullable()();
  DateTimeColumn get localUpdatedAt => dateTime().nullable()();
  TextColumn get syncState => text().withDefault(const Constant('synced'))();
  TextColumn get quarantineCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {idWorkout, idUser},
  ];
}

// ------------------------------------------------------------------------------------------------------------------ Archivos
// Tramo de archivos (360_ARCHIVOS_20261209, P9; decisión del 9-Dic, punto 2): lo que el usuario fotografió o grabó espera aquí
// hasta subir, con su archivo copiado en `Documents/pendientes/`. Se ve al instante desde el teléfono y sube sola. Una fila por
// archivo; la foto del perfil y la del caballo tienen a lo sumo una por cuenta y destino (la última manda).

@DataClassName('FileUploadRow')
class FileUploadTable extends Table {
  @override
  String get tableName => 'file_upload';

  TextColumn get id => text()();
  // La cuenta dueña: lo de una cuenta nunca sube con la sesión de otra, como la cola de salida.
  TextColumn get idUser => text()();
  // `avatar`, `horse` o `workout` (los destinos del API).
  TextColumn get purpose => text()();
  // A qué va: la cuenta (avatar), el caballo o el trabajo.
  TextColumn get target => text()();
  // `upload` o `remove` (quitar la foto, que también espera la red).
  TextColumn get op => text()();
  // Relativa a Documents: iOS cambia la carpeta de la app al actualizarla. Null al quitar.
  TextColumn get path => text().nullable()();
  TextColumn get contentType => text().nullable()();
  IntColumn get size => integer().withDefault(const Constant(0))();
  // Los del trabajo: quién lo ve y, en los audios, el momento (04 §4.6).
  TextColumn get audience => text().nullable()();
  TextColumn get moment => text().nullable()();
  // Quitar un archivo del trabajo: su clave o su URL (`DELETE /workouts/:id/files?ref=`). Esquema 6.
  TextColumn get ref => text().nullable()();
  // El pedido de un intento anterior (el boleto y la dirección firmada, en JSON): reintentar reusa la misma clave (eAuction).
  TextColumn get ticket => text().nullable()();
  // Subir aunque pase de 25 MB y no haya Wi-Fi: el usuario dijo «Subir ahora».
  BoolColumn get allowCellular => boolean().withDefault(const Constant(false))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastCode => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ------------------------------------------------------------------------------------------------------------ Lo de la 2.3.1
// Esquema 7 (360_DATOS_231_20261212, 13-Dic): qué cuentas ya recuperaron lo que la 2.3.1 dejó sin subir en este teléfono. Una fila
// por cuenta; se escribe en la misma transacción que lo recuperado, así nunca se importa dos veces.

@DataClassName('LegacyImportRow')
class LegacyImportTable extends Table {
  @override
  String get tableName => 'legacy_import';

  TextColumn get idUser => text()();
  DateTimeColumn get importedAt => dateTime()();
  // Cuántos trabajos se recuperaron.
  IntColumn get workouts => integer().withDefault(const Constant(0))();
  // Cuándo terminó de subir todo: 90 días después se borra el archivo viejo.
  DateTimeColumn get uploadedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {idUser};
}

// -------------------------------------------------------------------------------------------------------- Trabajos recibidos
// Esquema 8 (04-TRABAJOS 4.7b; decisiones del 14-Dic): lo que me compartieron por enlace sin que vea el caballo. Va aparte de
// `workout`, por cuenta: es una copia de solo lectura con lo que eligió quien compartió, y nunca pisa la copia completa que baja
// por la sincronía. La lista del servidor (`GET /workouts/received`) la reemplaza en cada vuelta.

@DataClassName('WorkoutReceivedRow')
class WorkoutReceivedTable extends Table {
  @override
  String get tableName => 'workout_received';

  TextColumn get idUser => text()();
  TextColumn get idWorkout => text()();
  // JSON: `{workout, laps}`, la vista del API ya recortada a lo compartido.
  TextColumn get view => text()();
  // El nombre del caballo: quien lo recibe puede no tenerlo en el teléfono. Vacío si no tiene caballo.
  TextColumn get horseName => text().withDefault(const Constant(''))();
  // Quién lo compartió, para la píldora «Compartido · nombre».
  TextColumn get sharedBy => text().withDefault(const Constant(''))();
  // JSON: `{photos, videos, audios, details}`, la suma de mis enlaces.
  TextColumn get options => text().withDefault(const Constant('{}'))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  // El favorito cambió aquí y espera la red: la próxima vuelta lo sube antes de pedir la lista.
  BoolColumn get favoritePending => boolean().withDefault(const Constant(false))();
  // «Quitar de mi cuenta» sin red: se esconde ya y se quita en el servidor en la próxima vuelta.
  BoolColumn get removing => boolean().withDefault(const Constant(false))();
  DateTimeColumn get receivedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {idUser, idWorkout};
}
