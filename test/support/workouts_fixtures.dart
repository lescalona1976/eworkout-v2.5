// Trabajos de prueba con la forma del API 2.0 (04-TRABAJOS, 4.1). Nombres inventados, como la maqueta.

Map<String, Object?> workoutJson({
  String id = 'w1',
  String? idHorse = 'h1',
  String date = '2026-12-07T06:42:10',
  String createdBy = 'u1',
  String createdByName = 'Ana Rojas',
  String surface = 'Dirt',
  String distance = '05 Furlongs',
  String trainer = '',
  String comments = '',
  int isVisibleComments = 0,
  int isCalendar = 0,
  int version = 3,
}) => {
  'id': id,
  'idHorse': idHorse,
  'date': date,
  'trainer': trainer,
  'jockey': '',
  'racecourse': '',
  'surface': surface,
  'distance': distance,
  'workoutType': 'Breezing',
  'workoutTime': '1:01.20',
  'trackCondition': 'fast',
  'weatherData': {'temperature': 22.5, 'humidity': 60, 'windSpeed': 8},
  'media': const [],
  'customColor': '',
  'isCalendar': isCalendar,
  'comments': comments,
  'isVisibleComments': isVisibleComments,
  'sessionId': null,
  'actualDistanceFurlongs': null,
  'registerDate': '2026-12-07T12:42:10.000Z',
  'createdBy': createdBy,
  'createdByName': createdByName,
  'updatedBy': createdBy,
  'version': version,
  'updatedAt': '2026-12-08T15:00:00.000Z',
};

const sampleLaps = [
  {'lap': 1, 'timeMs': 12300, 'totalMs': 12300, 'speedMph': 36.59},
  {'lap': 2, 'timeMs': 12100, 'totalMs': 24400, 'speedMph': 37.19},
];

// La vista (4.1): la respuesta de `PUT /workouts/:id` y de `/me`.
Map<String, Object?> workoutView({
  String id = 'w1',
  String? idHorse = 'h1',
  String date = '2026-12-07T06:42:10',
  String createdBy = 'u1',
  String trainer = '',
  String surface = 'Dirt',
  String comments = '',
  int version = 3,
  int isCalendar = 0,
  List<Map<String, Object?>> laps = sampleLaps,
  bool isFavorite = false,
  bool isNew = false,
}) => {
  'workout': workoutJson(
    id: id,
    idHorse: idHorse,
    date: date,
    createdBy: createdBy,
    trainer: trainer,
    surface: surface,
    comments: comments,
    version: version,
    isCalendar: isCalendar,
  ),
  'laps': laps,
  'me': {'isFavorite': isFavorite, 'isNew': isNew},
};

Map<String, Object?> workoutChange({
  String id = 'w1',
  String? idHorse = 'h1',
  String date = '2026-12-07T06:42:10',
  String createdBy = 'u1',
  int version = 3,
  int isCalendar = 0,
  List<Map<String, Object?>> laps = sampleLaps,
  bool isNew = false,
}) => {
  'kind': 'workout',
  'id': id,
  'at': '2026-12-08T15:00:00.000Z',
  ...workoutView(
    id: id,
    idHorse: idHorse,
    date: date,
    createdBy: createdBy,
    version: version,
    isCalendar: isCalendar,
    laps: laps,
    isNew: isNew,
  ),
};

Map<String, Object?> commentJson({
  String id = 'c1',
  String idWorkout = 'w1',
  String idUser = 'u2',
  String comments = 'Salió muy suelta.',
  int isVisibleComments = 1,
}) => {
  'id': id,
  'idWorkout': idWorkout,
  'idUser': idUser,
  'comments': comments,
  'isVisibleComments': isVisibleComments,
  'updatedAt': '2026-12-08T15:00:00.000Z',
  'firstName': 'Pedro',
  'lastName': 'Mora',
};

Map<String, Object?> commentChange({String id = 'c1', String idUser = 'u2', String comments = 'Salió muy suelta.'}) => {
  'kind': 'comment',
  'id': id,
  'at': '2026-12-08T15:00:00.000Z',
  'comment': commentJson(id: id, idUser: idUser, comments: comments),
};

Map<String, Object?> workoutRemoved(String idWorkout, {String reason = 'workout', String? idComment}) => {
  'kind': 'removed',
  'id': 't-$idWorkout',
  'at': '2026-12-08T15:00:00.000Z',
  'idWorkout': idWorkout,
  'reason': reason,
  'idComment': ?idComment,
};

// Un trabajo recibido por enlace (4.7b), como lo manda `GET /workouts/received`: ya recortado a lo que se eligió compartir.
Map<String, Object?> receivedJson({
  String id = 'w9',
  String? idHorse = 'h9',
  String horse = 'Luna Dorada',
  String date = '2026-12-05T06:42:10',
  bool isFavorite = false,
  bool photos = true,
  bool details = true,
}) => {
  'workout': {...workoutJson(id: id, idHorse: idHorse, date: date, createdBy: 'u7'), 'weatherData': null},
  'laps': sampleLaps,
  'me': {'isFavorite': isFavorite, 'isNew': false},
  'horse': idHorse == null ? null : {'name': horse},
  'sharedBy': {'firstName': 'Ana', 'lastName': 'Rojas'},
  'options': {'photos': photos, 'videos': false, 'audios': false, 'details': details},
};
