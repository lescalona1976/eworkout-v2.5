import 'dart:convert';

import '../../core/db/app_database.dart';
import '../../core/session/profile_photo.dart';
import '../horses/horse_models.dart';
import '../workouts/workout_models.dart';
import '../workouts/workouts_repository.dart';
import 'legacy_database.dart';

// Los valores de la 2.3.1 como los pide el API 2.0 (04-TRABAJOS, 4.2; 03-CABALLOS, 4.2). Lo que el API no acepta queda vacío: un
// trabajo no se queda sin subir por un texto suelto. El original sigue en el archivo viejo.

const _zeroHorse = '00000000-0000-0000-0000-000000000000';
final _guid = RegExp(r'^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$');

bool isLegacyId(Object? value) => _guid.hasMatch(legacyText(value)) && value != _zeroHorse;

// «Sin caballo»: vacío o el de ceros.
String? legacyHorse(Object? value) => isLegacyId(value) ? '$value' : null;

String _cut(Object? value, int max) {
  final text = legacyText(value).trim();
  return text.length <= max ? text : text.substring(0, max);
}

String _among(Object? value, List<String> allowed) {
  final text = legacyText(value).trim();
  return allowed.contains(text) ? text : '';
}

int? _int(Object? value) => value is num ? value.toInt() : int.tryParse(legacyText(value));

double? _double(Object? value) => value is num ? value.toDouble() : double.tryParse(legacyText(value));

// `normalizeSurface` y `normalizeWorkoutType` de la 2.3.1 (`app_constants.dart`), salvo que lo desconocido queda vacío.
String _surface(Object? value) => switch (legacyText(value).trim().toLowerCase()) {
  'dirt' => 'Dirt',
  'turf' => 'Turf',
  'artificial' || 'synthetic' || 'all_weather' || 'sand' => 'Artificial',
  _ => '',
};

String _type(Object? value) => switch (legacyText(value).trim().toLowerCase()) {
  'gallop' => 'Gallop',
  'handily' || 'handling' || 'handgallop' => 'Handily',
  'breezing' || 'breeze' => 'Breezing',
  'work' => 'Work',
  _ => '',
};

// El clima, solo con las claves y los tipos que acepta el API.
String? _weather(Object? value) {
  Object? json = value;
  if (json is String) {
    if (json.isEmpty) return null;
    try {
      json = jsonDecode(json);
    } on FormatException {
      return null;
    }
  }
  if (json is! Map) return null;
  final out = <String, Object?>{
    for (final key in const ['temperature', 'humidity', 'windSpeed', 'visibility', 'pressure'])
      key: ?_double(json[key]),
    for (final (key, max) in const [('windDirection', 10), ('condition', 40), ('recordedAt', 40)])
      if (_cut(json[key], max).isNotEmpty) key: _cut(json[key], max),
  };
  return out.isEmpty ? null : jsonEncode(out);
}

// La hora del lugar, sin zona. Una que bajó del API 1 trae «Z» y no es la hora del lugar: no sirve.
String? legacyDate(Object? value) {
  final text = legacyText(value);
  if (text.endsWith('Z') || DateTime.tryParse(text) == null) return null;
  return WorkoutsRepository.dbDateTime(text).replaceFirst(' ', 'T');
}

// Los campos de un trabajo, de su fila o de la copia de la cola. Sin fecha, caballo ni marca de agendado: esos los decide quien
// importa.
Map<String, Object?> legacyWorkoutFields(LegacyRow row) {
  final furlongs = _int(row['actualDistanceFurlongs']);
  final color = legacyText(row['customColor']).trim();
  return {
    'trainer': _cut(row['trainer'], 255),
    'jockey': _cut(row['jockey'], 255),
    'racecourse': _cut(row['racecourse'], 255),
    'surface': _surface(row['surface']),
    'distance': _among(row['distance'], WorkoutValues.distances),
    'workoutType': _type(row['workoutType']),
    'trackCondition': _among(row['trackCondition'], WorkoutValues.trackConditions),
    'weatherData': _weather(row['weatherData']),
    'customColor': RegExp(r'^\d{1,10}$').hasMatch(color) ? color : '',
    'comments': _cut(row['comments'], 999),
    'isVisibleComments': _int(row['isVisibleComments']) == 1,
    'sessionId': isLegacyId(row['sessionId']) ? '${row['sessionId']}' : null,
    'actualDistanceFurlongs': furlongs != null && furlongs >= 1 && furlongs <= 10 ? furlongs : null,
  };
}

final _clock = RegExp(r'^(?:(\d{1,2}):)?(?:(\d{1,2}):)?(\d{1,2})(?:\.(\d{1,3}))?$');

// «HH:MM:SS.CC», «MM:SS.CC» o «SS.CC» en milisegundos, como lo lee el API 2.0 (`parseClock`). null si no es un reloj.
int? legacyClock(Object? value) {
  final match = _clock.firstMatch(legacyText(value).trim());
  if (match == null) return null;
  final first = match.group(1), second = match.group(2);
  final hours = second == null ? 0 : int.parse(first!);
  final minutes = int.parse(second ?? first ?? '0');
  final fraction = match.group(4);
  final ms = fraction == null ? 0 : int.parse(fraction.padRight(3, '0'));
  return ((hours * 60 + minutes) * 60 + int.parse(match.group(3)!)) * 1000 + ms;
}

// Los acumulados en orden, sin repetidos (la 2.3.1 duplicaba lapsos al bajar; 04 § 7.4).
List<int> legacyLapTotals(Iterable<LegacyRow> laps) => ({
  for (final lap in laps)
    if (legacyClock(lap['total']) case final total? when total > 0) total,
}.toList()..sort());

// Con [over], un cambio sobre el caballo de la nube: lo vacío aquí nunca borra lo de allá.
HorseDraft legacyHorseDraft(LegacyRow row, {HorseRow? over}) {
  String? text(String key, int max) {
    final value = _cut(row[key], max);
    return value.isEmpty ? null : value;
  }

  double? measure(String key, double max) {
    final value = _double(row[key]);
    return value != null && value >= 0 && value <= max ? value : null;
  }

  final dob = legacyText(row['dob']);
  final gender = HorseGender.parse(legacyText(row['gender']));
  return HorseDraft(
    name: text('name', 255) ?? over?.name ?? '',
    gender: gender == HorseGender.unassigned ? over?.gender ?? gender.code : gender.code,
    color: text('color', 255) ?? over?.color,
    registrationNumber: text('registrationNumber', 100) ?? over?.registrationNumber,
    sire: text('sire', 255) ?? over?.sire,
    dame: text('dame', 255) ?? over?.dame,
    dob: DateTime.tryParse(dob) == null ? over?.dob : dob.substring(0, 10),
    weight: measure('weight', 9999.99) ?? over?.weight,
    height: measure('height', 99.99) ?? over?.height,
  );
}

// Un archivo que la 2.3.1 nunca subió: su nombre sigue siendo una ruta del teléfono.
typedef LegacyFile = ({String path, bool audio, String audience, String? moment, String uploadedBy});

List<LegacyFile> legacyLocalFiles(Object? media) => [
  for (final item in mediaItemsOf(media))
    if (isLocalPath(legacyText(item['filename'])))
      (
        path: legacyText(item['filename']),
        audio: legacyText(item['type']).startsWith('audio'),
        // «Durante» era `team` y «después», `additional` (doc 01, 8-Dic): las notas son del equipo, como las de la 2.5.
        audience: switch (item['visibility']) {
          'public' => 'public',
          'private' => 'private',
          _ => 'team',
        },
        moment: !legacyText(item['type']).startsWith('audio')
            ? null
            : item['visibility'] == 'team'
            ? 'during'
            : 'after',
        uploadedBy: legacyText(item['uploadedBy']),
      ),
];
