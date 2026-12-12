// Una transmisión con la forma del API 2.0 (09-EN_VIVO, 2.3). Nombres inventados, como la maqueta.

Map<String, Object?> liveJson({
  String id = 'l1',
  bool mine = false,
  String by = 'Iván Solís',
  bool ended = false,
  String? endReason,
  String phase = 'running',
  int elapsedMs = 26700,
  int signalAgeMs = 500,
  List<int> totals = const [12400],
  String comments = '',
  String? idScheduled,
  String? idWorkout,
  bool saved = false,
  List<String> horses = const ['Luna Tormenta'],
}) => {
  'id': id,
  'mine': mine,
  'createdBy': 'u9',
  'createdByName': by,
  'status': ended ? 'ended' : 'live',
  'endReason': endReason,
  'seq': 7,
  'phase': phase,
  'distance': '05 Furlongs',
  'surface': 'Dirt',
  'customColor': '',
  'elapsedMs': elapsedMs,
  'signalAgeMs': signalAgeMs,
  'laps': [
    for (final (index, total) in totals.indexed)
      {'lap': index + 1, 'timeMs': index == 0 ? total : total - totals[index - 1], 'totalMs': total, 'speedMph': 36.0},
  ],
  'weatherData': null,
  'comments': comments,
  'isVisibleComments': comments.isEmpty ? 0 : 1,
  'horses': [
    for (final (index, name) in horses.indexed)
      {
        'idHorse': 'h${index + 1}',
        'name': name,
        'sire': 'Gran Viento',
        'dame': 'Estrella Azul',
        'color': 'Chestnut',
        'media': const <Object>[],
        'idScheduled': idScheduled,
        'idWorkout': idWorkout,
        'saved': saved,
      },
  ],
};

Map<String, Object?> liveWatchJson(Map<String, Object?> live, {List<Map<String, Object?>> files = const []}) => {
  'live': live,
  'files': files,
  'viewers': 1,
};

Map<String, Object?> liveFileJson(String name, {String type = 'image/jpeg'}) => {
  'key': 'app/k/live/$name',
  'type': type,
  'filename': 'https://bucket.test/$name',
  'uploadedAt': '2026-12-12T12:40:00.000Z',
};
