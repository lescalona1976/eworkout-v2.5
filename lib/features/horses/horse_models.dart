import '../../core/db/app_database.dart';
import '../../core/sync/outbox.dart';
import '../more/chronometer_preferences.dart';

// Los caballos de la 2.5 (360 de Caballos; 03-CABALLOS). Los valores son los de la base, en inglés; la app los traduce.

// El sexo: los 6 valores de la base (03-CABALLOS, 4.2). La 2.3.1 los guardaba con mayúscula («Stallion»): se leen igual.
enum HorseGender {
  unassigned('unassigned'),
  stallion('stallion'),
  mare('mare'),
  gelding('gelding'),
  colt('colt'),
  filly('filly');

  const HorseGender(this.code);

  final String code;

  static HorseGender parse(String? value) {
    final text = (value ?? '').trim().toLowerCase();
    return values.firstWhere((gender) => gender.code == text, orElse: () => HorseGender.unassigned);
  }
}

// El pelaje: las 6 muestras de Más (`UnassignedCoat`), con las abreviaturas que lee la 2.3.1 (`getHorseColor`). El `''` y el
// `Unknown` de la base se leen como «Sin asignar» y nunca se reescriben (360, 4.4).
UnassignedCoat coatOf(String? color) => switch ((color ?? '').trim()) {
  'Black' || 'BLK' => UnassignedCoat.black,
  'Chestnut' || 'CH' => UnassignedCoat.chestnut,
  'Brown / Dark Brown' || 'B' || 'DB/BR' => UnassignedCoat.brown,
  'Grey / Roan' || 'GR/RO' => UnassignedCoat.grey,
  'White' || 'W' => UnassignedCoat.white,
  _ => UnassignedCoat.unassigned,
};

// El nivel de acceso (03-CABALLOS, § 3). Blocked y Suspended son lo mismo: bloqueado.
enum AccessLevel {
  owner('Owner'),
  trainer('Trainer'),
  guest('Guest'),
  blocked('Blocked');

  const AccessLevel(this.code);

  final String code;

  static AccessLevel parse(String? value) => switch (value) {
    'Owner' => AccessLevel.owner,
    'Trainer' => AccessLevel.trainer,
    'Guest' => AccessLevel.guest,
    _ => AccessLevel.blocked,
  };

  // Los permisos de Luis (8-Dic). El servidor manda; el teléfono solo esconde botones.
  bool get canSee => this != AccessLevel.blocked;
  bool get canTrain => this == AccessLevel.owner || this == AccessLevel.trainer;
  bool get canEdit => canTrain;
  bool get canManageUsers => this == AccessLevel.owner;
  bool get canShare => this == AccessLevel.owner;
  bool get canDeleteForAll => this == AccessLevel.owner;
  bool get canSchedule => canTrain;
  // Guest y bloqueado ven los trabajos desde su primer acceso (03-CABALLOS, § 3).
  bool get limitedHistory => this == AccessLevel.guest;
}

// Un caballo de mi lista: el caballo y mi acceso.
class HorseItem {
  const HorseItem({required this.horse, required this.access, this.removing = false});

  final HorseRow horse;
  final UserHorseRow access;
  // Quitado de mi lista, esperando la red.
  final bool removing;

  String get id => horse.id;
  String get name => horse.name;
  AccessLevel get level => AccessLevel.parse(access.accessType);
  HorseGender get gender => HorseGender.parse(horse.gender);
  UnassignedCoat get coat => coatOf(horse.color);
  DateTime? get dob => DateTime.tryParse(horse.dob ?? '');
  // Cuándo se registró el caballo en la base (o en el teléfono, si todavía no sube).
  DateTime? get registeredAt => DateTime.tryParse(horse.registerDate ?? '');
  DateTime? get firstAccessAt => DateTime.tryParse(access.firstAccessAt ?? '');
  DateTime? get accessChangedAt =>
      DateTime.tryParse(access.accessChangedAt ?? '') ?? DateTime.tryParse(access.registerDate ?? '');
  bool get isFavorite => access.isFavorite;
  bool get isNew => access.isNew;
  // Con cambios sin subir (o en cuarentena): la marca «Por subir» de la tarjeta.
  bool get pending => horse.syncState != RowSync.synced || access.syncState != RowSync.synced || removing;
  bool get quarantined => horse.syncState == RowSync.quarantine || access.syncState == RowSync.quarantine;
  // Nunca subió: el servidor todavía no lo conoce.
  bool get local => horse.version == 0;

  String get initials => horseInitials(name);

  // La edad en años cumplidos, o null sin fecha.
  int? ageAt(DateTime now) {
    final born = dob;
    if (born == null) return null;
    var years = now.year - born.year;
    if (now.month < born.month || (now.month == born.month && now.day < born.day)) years--;
    return years < 0 ? 0 : years;
  }
}

// Lo que el formulario guarda.
class HorseDraft {
  const HorseDraft({
    required this.name,
    required this.gender,
    required this.color,
    this.registrationNumber,
    this.sire,
    this.dame,
    this.dob,
    this.weight,
    this.height,
  });

  final String name;
  final String gender;
  final String? color;
  final String? registrationNumber;
  final String? sire;
  final String? dame;
  // «2023-03-14».
  final String? dob;
  final double? weight;
  final double? height;

  // Los campos del formulario con su nombre de columna. La raza no está en el formulario: se respeta y no se pisa.
  Map<String, Object?> toFields() => {
    'name': name,
    'gender': gender,
    'color': color,
    'registrationNumber': registrationNumber,
    'sire': sire,
    'dame': dame,
    'dob': dob,
    'weight': weight,
    'height': height,
  };
}

// Una fila de «Por subir».
class PendingChange {
  const PendingChange({required this.row, required this.horseName, required this.horseVersion, this.workout});

  final OutboxRow row;
  // El del caballo, o el del caballo del trabajo.
  final String horseName;
  // 0: el alta todavía no subió.
  final int horseVersion;
  // Un cambio de Trabajos: el trabajo, para su fecha y si ya subió.
  final WorkoutRow? workout;

  bool get quarantined => row.state == OutboxState.quarantine;
}

// El fecha de la base como «2023-03-14».
String isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

// Las iniciales del caballo: las dos primeras letras de una palabra, o la primera de las dos primeras palabras.
String horseInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
  if (words.isEmpty) return '';
  if (words.length == 1) return words.first.substring(0, words.first.length >= 2 ? 2 : 1).toUpperCase();
  return (words[0][0] + words[1][0]).toUpperCase();
}

// El orden de la lista (Luis, 8-Dic), uno a la vez, como la hoja de orden de eAuction 2.0 (`openPedigreeSort`). El de entrada
// es el nombre, como la 2.3.1; «Favoritos primero» se retiró (los favoritos y los nuevos tienen su píldora). Con Trabajos llega
// «Último trabajo», que es el de entrada desde el 9-Dic (Luis, 8-Dic: «con Trabajos llega Último trabajo y pasa a ser el de
// entrada»). Lo que no tiene fecha va al final, y en un empate manda el nombre, para que la lista no salte. Un valor guardado
// que ya no existe (`smart`) vuelve al de entrada.
enum HorseSort {
  lastWorkout,
  name,
  registered,
  birth;

  static const standard = HorseSort.lastWorkout;

  static HorseSort parse(String? value) => values.firstWhere((sort) => sort.name == value, orElse: () => standard);

  // [lastWorkouts]: la hora exacta del último trabajo de cada caballo (por id), para «Último trabajo».
  int compare(HorseItem a, HorseItem b, [Map<String, DateTime> lastWorkouts = const {}]) {
    final first = switch (this) {
      HorseSort.lastWorkout => _newestFirst(lastWorkouts[a.id], lastWorkouts[b.id]),
      HorseSort.name => 0,
      HorseSort.registered => _newestFirst(a.registeredAt, b.registeredAt),
      HorseSort.birth => _newestFirst(a.dob, b.dob),
    };
    if (first != 0) return first;
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return byName != 0 ? byName : a.id.compareTo(b.id);
  }

  static int _newestFirst(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == null ? (b == null ? 0 : 1) : -1;
    return b.compareTo(a);
  }
}
