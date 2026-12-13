import 'dart:convert';
import 'dart:io';

import 'package:eworkout/features/legacy/legacy_database.dart';
import 'package:sqlite3/sqlite3.dart';

// Un teléfono con la base v13 de la 2.3.1, con las mismas tablas (`local_database.dart`). Sus carpetas son temporales.
class LegacyPhone {
  LegacyPhone() : root = Directory.systemTemp.createTempSync('eworkout_231_') {
    db = sqlite3.open('${root.path}/${LegacySource.fileName}');
    db.execute('''
      CREATE TABLE user_local (id TEXT PRIMARY KEY, firstName TEXT NOT NULL, email TEXT NOT NULL);
      CREATE TABLE horse_local (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, registrationNumber TEXT, gender TEXT NOT NULL, color TEXT, breed TEXT,
        sire TEXT, dame TEXT, dob TEXT, weight REAL, height REAL, media TEXT, status INTEGER DEFAULT 1,
        registerDate TEXT NOT NULL, lastAccessDate TEXT NOT NULL, createdBy TEXT, updatedBy TEXT,
        syncStatus INTEGER DEFAULT 0, lastSync TEXT);
      CREATE TABLE workout_local (
        id TEXT PRIMARY KEY, idHorse TEXT NOT NULL, date TEXT NOT NULL, trainer TEXT, jockey TEXT, racecourse TEXT,
        surface TEXT, distance TEXT, workoutType TEXT, workoutTime TEXT, speed REAL, trackCondition TEXT, weatherData TEXT,
        media TEXT, customColor TEXT, isCalendar INTEGER DEFAULT 0, comments TEXT, isVisibleComments INTEGER DEFAULT 0,
        sessionId TEXT, actualDistanceFurlongs INTEGER, status INTEGER DEFAULT 1, registerDate TEXT NOT NULL,
        lastAccessDate TEXT NOT NULL, createdBy TEXT, updatedBy TEXT, syncStatus INTEGER DEFAULT 0, lastSync TEXT);
      CREATE TABLE workouttime_local (
        id TEXT PRIMARY KEY, idWorkout TEXT NOT NULL, lap TEXT NOT NULL, time TEXT NOT NULL, total TEXT NOT NULL, speed REAL,
        syncStatus INTEGER DEFAULT 0, lastSync TEXT);
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT, entityType TEXT NOT NULL, entityId TEXT NOT NULL, action TEXT NOT NULL,
        data TEXT NOT NULL, syncStatus INTEGER DEFAULT 0, retryCount INTEGER DEFAULT 0, createdAt TEXT NOT NULL, syncedAt TEXT,
        errorMessage TEXT);
      PRAGMA user_version = 13;
    ''');
  }

  final Directory root;
  late final Database db;

  File get file => File('${root.path}/${LegacySource.fileName}');
  Directory get documents => Directory('${root.path}/docs')..createSync();

  LegacySource get source => LegacySource(databases: () async => root, documents: () async => documents);

  void _insert(String table, Map<String, Object?> row) => db.execute(
    'INSERT INTO $table (${row.keys.map((key) => '"$key"').join(', ')}) VALUES (${row.keys.map((_) => '?').join(', ')})',
    [...row.values],
  );

  void user(String id) => _insert('user_local', {'id': id, 'firstName': 'Ana', 'email': 'ana@example.com'});

  Map<String, Object?> horse(String id, {String by = 'u1', int syncStatus = 0, Map<String, Object?> more = const {}}) {
    final row = {
      'id': id,
      'name': 'Relámpago',
      'gender': 'Mare',
      'color': 'CH',
      'breed': '',
      'dob': '2022-03-14T00:00:00.000',
      'weight': 450.0,
      'status': 1,
      'registerDate': '2026-11-01 08:00:00.000',
      'lastAccessDate': '2026-11-01 08:00:00.000',
      'createdBy': by,
      'updatedBy': by,
      'syncStatus': syncStatus,
      ...more,
    };
    _insert('horse_local', row);
    return row;
  }

  Map<String, Object?> workout(
    String id, {
    String by = 'u1',
    String horse = '',
    int syncStatus = 0,
    Map<String, Object?> more = const {},
  }) {
    final row = workoutRow(id, by: by, horse: horse, more: {'syncStatus': syncStatus, ...more});
    _insert('workout_local', row);
    return row;
  }

  static Map<String, Object?> workoutRow(
    String id, {
    String by = 'u1',
    String horse = '',
    Map<String, Object?> more = const {},
  }) => {
    'id': id,
    'idHorse': horse,
    'date': '2026-11-20 06:42:10.123456',
    'trainer': 'Luis',
    'jockey': '',
    'racecourse': '',
    'surface': 'sand',
    'distance': '02 Furlongs Plus',
    'workoutType': 'breeze',
    'trackCondition': 'fast',
    'weatherData': '',
    'media': '[]',
    'customColor': '',
    'isCalendar': 0,
    'comments': '',
    'isVisibleComments': 0,
    'sessionId': '',
    'status': 1,
    'registerDate': '2026-11-20 06:42:10.123456',
    'lastAccessDate': '2026-11-20 06:42:10.123456',
    'createdBy': by,
    'updatedBy': by,
    ...more,
  };

  void laps(String idWorkout, List<String> totals) {
    for (final (index, total) in totals.indexed) {
      _insert('workouttime_local', {
        'id': '$idWorkout-$index',
        'idWorkout': idWorkout,
        'lap': 'Lap nº 0${index + 1}',
        'time': total,
        'total': total,
      });
    }
  }

  void queue(
    String entityType,
    String entityId,
    String action,
    Map<String, Object?> data, {
    bool synced = false,
    String createdAt = '2026-11-20T06:45:00.000',
    String? syncedAt,
  }) => _insert('sync_queue', {
    'entityType': entityType,
    'entityId': entityId,
    'action': action,
    'data': jsonEncode(data),
    'syncStatus': synced ? 1 : 0,
    'createdAt': createdAt,
    'syncedAt': syncedAt,
  });

  // Un archivo de la 2.3.1 en la carpeta de documentos. Devuelve la ruta vieja: la carpeta de iOS ya cambió.
  String media(String name, List<int> bytes) {
    File('${documents.path}/$name').writeAsBytesSync(bytes);
    return '/var/mobile/Containers/Data/Application/VIEJA/Documents/$name';
  }

  void dispose() {
    db.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  }
}

Map<String, Object?> legacyMedia(
  String path, {
  String type = 'image/jpeg',
  String visibility = 'public',
  String by = 'u1',
}) => {
  'type': type,
  'filename': path,
  'uploadedAt': '2026-11-20T06:44:00.000',
  'uploadedBy': by,
  'visibility': visibility,
  'description': '',
  'syncStatus': 2,
};
