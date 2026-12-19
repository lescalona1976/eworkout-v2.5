import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../core/files/file_uploads.dart';

// La base que dejó la 2.3.1 en este teléfono (`eworkout_local.db`, SQLite v13; 360_DATOS_231_20261212). Nunca se toca: se copia a
// la carpeta temporal, se lee la copia y la copia se borra. De la cola vieja solo salen trabajos, caballos y favoritos: sus filas
// del perfil pueden traer una contraseña en claro y no se leen.

typedef LegacyRow = Map<String, Object?>;

// Una fila de `sync_queue`. La 2.3.1 nunca la limpia: dice qué se intentó, cuándo y si subió.
@immutable
class LegacyQueueRow {
  const LegacyQueueRow({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.data,
    required this.synced,
    required this.createdAt,
    required this.syncedAt,
  });

  final int id;
  final String entityType;
  final String entityId;
  // CREATE, UPDATE o DELETE.
  final String action;
  final LegacyRow data;
  final bool synced;
  final DateTime? createdAt;
  final DateTime? syncedAt;

  bool get removes => action == 'DELETE';
}

@immutable
class LegacySnapshot {
  const LegacySnapshot({
    this.users = const {},
    this.horses = const [],
    this.workouts = const [],
    this.laps = const {},
    this.queue = const [],
  });

  // Las cuentas que pasaron por este teléfono.
  final Set<String> users;
  final List<LegacyRow> horses;
  final List<LegacyRow> workouts;
  // Por trabajo.
  final Map<String, List<LegacyRow>> laps;
  // En el orden en que se hicieron.
  final List<LegacyQueueRow> queue;

  List<LegacyQueueRow> queueOf(String entityType, String entityId) => [
    for (final row in queue)
      if (row.entityType == entityType && row.entityId == entityId) row,
  ];
}

String legacyText(Object? value) => value == null ? '' : '$value';

// Lo que necesita el importador del teléfono. Las pruebas lo apuntan a otra carpeta.
class LegacySource {
  const LegacySource({required this.databases, required this.documents});

  // Dónde la guardaba sqflite: `databases/` en Android y `Documents` en iOS.
  final Future<Directory> Function() databases;
  // Donde la 2.3.1 dejó las fotos, los videos y las notas, sueltos.
  final Future<Directory> Function() documents;

  static const fileName = 'eworkout_local.db';
  // SQLite puede dejar cambios en estos archivos: van con la base.
  // El `-shm` es un índice de memoria que SQLite rehace: se borra con los demás, pero no se copia.
  static const _parts = ['', '-wal', '-shm', '-journal'];

  Future<String> get _path async => '${(await databases()).path}/$fileName';

  Future<bool> exists() async => File(await _path).exists();

  // null si no hay base vieja (instalación nueva, o ya se borró).
  Future<LegacySnapshot?> read() async {
    if (!await exists()) return null;
    final path = await _path;
    final copy = await Directory.systemTemp.createTemp('ew231_');
    try {
      for (final part in _parts) {
        if (part == '-shm') continue;
        final file = File('$path$part');
        if (await file.exists()) await file.copy('${copy.path}/$fileName$part');
      }
      final target = '${copy.path}/$fileName';
      return await _readApart(target);
    } finally {
      await copy.delete(recursive: true);
    }
  }

  // En otro hilo: con miles de trabajos, la pantalla no se detiene.
  static Future<LegacySnapshot> _readApart(String path) => Isolate.run(() => readLegacyDatabase(path));

  // Un archivo de la 2.3.1 por su nombre: iOS cambia la ruta de la carpeta al actualizar la app. Un video que no está con su
  // nombre exacto se busca por el mismo nombre (360_DATOS_231 § 10; prueba de Luis, 18-Dic). Si el trabajo se guardó antes de que
  // la 2.3.1 terminara de procesar el video, quedó anotado el nombre que ella predijo, no el del archivo:
  // - en iOS anotaba `.mov` y el grabador guardaba `.mp4`;
  // - en Android, el grabador le agrega la fecha (`<nombre>-2026-12-18-21-06-20.mp4`).
  // El nombre lleva un uuid: no se confunde con otro. El tipo real lo dicen sus primeros bytes, no el nombre.
  Future<File?> media(String oldPath) async {
    final name = oldPath.split('/').last;
    if (name.isEmpty) return null;
    final folder = Directory((await documents()).path);
    final exact = File('${folder.path}/$name');
    if (await _usable(exact)) return exact;
    final base = videoBase(name);
    if (base == null || !await folder.exists()) return null;
    final twins = <File>[
      await for (final entry in folder.list(followLinks: false))
        if (entry is File && videoMatches(base, entry.path.split('/').last)) entry,
    ];
    // El más grande: si quedaron dos (el crudo y una copia a medias), el completo.
    twins.sort((a, b) => b.lengthSync().compareTo(a.lengthSync()));
    for (final file in twins) {
      if (await _usable(file)) return file;
    }
    return null;
  }

  static Future<bool> _usable(File file) async => await file.exists() && await file.length() > 0;

  /// El nombre de un video sin su terminación; null si no es `.mov` ni `.mp4`.
  static String? videoBase(String name) {
    final dot = name.lastIndexOf('.');
    if (dot <= 0) return null;
    final extension = name.substring(dot + 1).toLowerCase();
    return extension == 'mov' || extension == 'mp4' ? name.substring(0, dot) : null;
  }

  /// Si [candidate] es el mismo video que [base]: con cualquiera de las dos terminaciones, o con la fecha que agrega el grabador
  /// de Android (`<base>-yyyy-MM-dd-HH-mm-ss`).
  static bool videoMatches(String base, String candidate) {
    final other = videoBase(candidate);
    if (other == null) return false;
    return other == base ||
        RegExp('^${RegExp.escape(base)}-\\d{4}-\\d{2}-\\d{2}-\\d{2}-\\d{2}-\\d{2}\$').hasMatch(other);
  }

  Future<void> delete() async {
    final path = await _path;
    for (final part in _parts) {
      final file = File('$path$part');
      if (await file.exists()) await file.delete();
    }
  }
}

// Lee la base entera. Una tabla o una columna que falte (una versión anterior a la v13) cuenta como vacía.
LegacySnapshot readLegacyDatabase(String path) {
  final db = sqlite3.open(path);
  try {
    List<LegacyRow> rows(String table, {String columns = '*', String tail = ''}) {
      final known = db.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", [table]);
      if (known.isEmpty) return const [];
      return [for (final row in db.select('SELECT $columns FROM $table $tail')) Map<String, Object?>.of(row)];
    }

    final laps = <String, List<LegacyRow>>{};
    for (final lap in rows('workouttime_local')) {
      laps.putIfAbsent(legacyText(lap['idWorkout']), () => []).add(lap);
    }
    final queue = <LegacyQueueRow>[];
    for (final row in rows(
      'sync_queue',
      tail: "WHERE entityType IN ('horse', 'userhorse', 'userhorseworkout', 'workout', 'workouttime') ORDER BY id",
    )) {
      Object? data;
      try {
        data = jsonDecode(legacyText(row['data']));
      } on FormatException {
        // Una fila dañada no impide leer las demás.
        data = null;
      }
      queue.add(
        LegacyQueueRow(
          id: row['id'] as int,
          entityType: legacyText(row['entityType']),
          entityId: legacyText(row['entityId']),
          action: legacyText(row['action']),
          data: data is Map ? Map<String, Object?>.from(data) : const {},
          synced: row['syncStatus'] == 1,
          createdAt: DateTime.tryParse(legacyText(row['createdAt'])),
          syncedAt: DateTime.tryParse(legacyText(row['syncedAt'])),
        ),
      );
    }
    return LegacySnapshot(
      users: {for (final user in rows('user_local', columns: 'id')) legacyText(user['id'])},
      horses: rows('horse_local'),
      workouts: rows('workout_local'),
      laps: laps,
      queue: queue,
    );
  } finally {
    db.close();
  }
}

final legacySourceProvider = Provider<LegacySource>(
  (ref) => LegacySource(
    databases: () async => Platform.isAndroid
        ? Directory('${(await getApplicationSupportDirectory()).parent.path}/databases')
        : await getApplicationDocumentsDirectory(),
    documents: ref.watch(documentsDirectoryProvider),
  ),
);
