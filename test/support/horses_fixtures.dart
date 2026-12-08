// Caballos de prueba con la forma del API 2.0 (03-CABALLOS, 4.1). Nombres inventados, como la maqueta.

Map<String, Object?> horseJson({
  String id = 'h1',
  String name = 'Luna Tormenta',
  String gender = 'filly',
  String? color = 'Chestnut',
  String? sire = 'Gran Viento',
  String? dame = 'Estrella Azul',
  String? dob = '2023-03-14',
  String registerDate = '2023-03-20T10:00:00.000Z',
  int version = 3,
  int status = 1,
}) => {
  'id': id,
  'name': name,
  'registrationNumber': 'JC-2023-0412',
  'gender': gender,
  'color': color,
  'breed': null,
  'sire': sire,
  'dame': dame,
  'dob': dob,
  'weight': null,
  'height': null,
  'media': null,
  'status': status,
  'registerDate': registerDate,
  'createdBy': 'u1',
  'updatedBy': 'u1',
  'version': version,
  'updatedAt': '2026-12-08T15:00:00.000Z',
};

Map<String, Object?> accessJson({
  String id = 'a1',
  String accessType = 'Owner',
  bool isNew = false,
  bool isFavorite = false,
  String firstAccessAt = '2026-12-03T12:00:00.000Z',
  String accessChangedAt = '2026-10-12T12:00:00.000Z',
}) => {
  'id': id,
  'accessType': accessType,
  'isNew': isNew,
  'isFavorite': isFavorite,
  'firstAccessAt': firstAccessAt,
  'accessChangedAt': accessChangedAt,
  'version': 1,
  'updatedAt': '2026-12-08T15:00:00.000Z',
};

Map<String, Object?> horseChange({
  String id = 'h1',
  String name = 'Luna Tormenta',
  String gender = 'filly',
  String? color = 'Chestnut',
  String accessType = 'Owner',
  int version = 3,
  int status = 1,
  bool isNew = false,
  bool isFavorite = false,
  String? dob = '2023-03-14',
  String registerDate = '2023-03-20T10:00:00.000Z',
}) => {
  'kind': 'horse',
  'id': id,
  'at': '2026-12-08T15:00:00.000Z',
  'horse': accessType == 'Blocked'
      ? {'id': id, 'name': name, 'media': null}
      : horseJson(
          id: id,
          name: name,
          gender: gender,
          color: color,
          version: version,
          status: status,
          dob: dob,
          registerDate: registerDate,
        ),
  'access': accessJson(id: 'a-$id', accessType: accessType, isNew: isNew, isFavorite: isFavorite),
};

Map<String, Object?> removedChange(String idHorse, {String reason = 'access'}) => {
  'kind': 'removed',
  'id': 't-$idHorse',
  'at': '2026-12-08T15:00:00.000Z',
  'idHorse': idHorse,
  'reason': reason,
};

Map<String, Object?> changesPage(List<Map<String, Object?>> changes, {String cursor = 'c', bool hasMore = false}) => {
  'changes': changes,
  'nextCursor': cursor,
  'hasMore': hasMore,
  'serverTime': '2026-12-08T15:00:01.000Z',
};

// La respuesta de `PUT /horses/:id` y de `/me`.
Map<String, Object?> savedHorse({
  required String id,
  String accessId = 'a-h1',
  String name = 'Luna Tormenta',
  String gender = 'filly',
  String? sire = 'Gran Viento',
  int version = 1,
  bool isFavorite = false,
  bool isNew = false,
}) => {
  'horse': horseJson(id: id, name: name, gender: gender, sire: sire, version: version),
  'access': accessJson(id: accessId, isFavorite: isFavorite, isNew: isNew),
};
