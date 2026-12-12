import '../../workouts/workouts_providers.dart';

// Qué avisos debe tener el teléfono (fase 6, 360_RECORDATORIOS_20261210; Luis, 10-Dic): por cada agendado de un caballo
// mío o compartido, también si solo lo miro (Luis, 12-Dic), y cuya hora no pasó, uno 5 minutos antes y otro a la hora. Una sesión da 2 avisos, no 2 por caballo. Es una función pura: de los
// agendados y la hora salen los avisos; la conciliación los compara con los que el sistema tiene pendientes.

enum ReminderKind { soon, now }

/// Cuánto antes va el primer aviso.
const reminderLead = Duration(minutes: 5);

/// Los próximos que se programan: iOS admite 64 avisos pendientes por app; 30 agendados son 60.
const reminderMaxEntries = 30;

/// Todo payload propio empieza así: los avisos que no lo llevan (el push, después) no se tocan al conciliar.
const reminderPayloadPrefix = 'ewr|';

/// El canal Android de la 2.5, con `first_call` (tramo 3b, 360_PUSH_20261211, hallazgo 2): el de la 2.3.1
/// (`equitime_chronometer_id`) tiene el sonido del sistema y un canal no cambia después de creado. Lo usa también el push del API.
const reminderChannelId = 'equitime_avisos';

/// Los canales que dejó la 2.3.1: se borran para que no queden sueltos en los ajustes del teléfono.
const legacyReminderChannels = ['equitime_chronometer_id', 'eworkout_chronometer_id'];

class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.key,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    required this.exact,
  });

  final int id;
  // La llave del agendado (`CalendarEntry.key`): la sesión o el id.
  final String key;
  final ReminderKind kind;
  // El instante, en UTC.
  final DateTime at;
  final String title;
  final String body;
  // A la hora exacta (Android con «Alarmas y recordatorios») o aproximada.
  final bool exact;

  // La firma va en el payload: si cambia la hora, el texto, el modo o el canal, el aviso se reemplaza. Con el canal, los avisos
  // ya programados en el de la 2.3.1 se vuelven a programar en el nuevo (al sonar, recrearían el viejo con su sonido).
  String get payload =>
      '$reminderPayloadPrefix$key|${kind.name}|${_fnv('${at.millisecondsSinceEpoch}|$title|$body|$exact|$reminderChannelId')}';

  /// La llave del agendado de un payload propio; null si no es nuestro.
  static String? keyOf(String? payload) {
    if (payload == null || !payload.startsWith(reminderPayloadPrefix)) return null;
    final parts = payload.substring(reminderPayloadPrefix.length).split('|');
    return parts.length < 3 ? null : parts.sublist(0, parts.length - 2).join('|');
  }
}

/// Un id estable para el sistema (31 bits, positivo): el mismo agendado y tipo dan siempre el mismo, para cancelarlo o
/// reemplazarlo sin guardar nada.
int reminderId(String key, ReminderKind kind) => _fnv('$key|${kind.name}') & 0x7fffffff;

int _fnv(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

/// Los avisos de [entries] a partir de [now]. [describe] arma el cuerpo («Luna Tormenta, Bravo Real · 4 furlongs · 6:30 a. m.»).
List<PlannedReminder> planReminders({
  required Iterable<CalendarEntry> entries,
  required DateTime now,
  required String soonTitle,
  required String nowTitle,
  required String Function(CalendarEntry entry) describe,
  required bool exact,
  int maxEntries = reminderMaxEntries,
}) {
  final upcoming = <(DateTime, CalendarEntry)>[
    for (final entry in entries)
      if (entry.scheduled && entry.followed.isNotEmpty)
        if (entry.first.instant case final at? when at.isAfter(now)) (at.toUtc(), entry),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return [
    for (final (at, entry) in upcoming.take(maxEntries)) ...[
      if (at.subtract(reminderLead).isAfter(now))
        _planned(entry, ReminderKind.soon, at.subtract(reminderLead), soonTitle, describe(entry), exact),
      _planned(entry, ReminderKind.now, at, nowTitle, describe(entry), exact),
    ],
  ];
}

PlannedReminder _planned(CalendarEntry entry, ReminderKind kind, DateTime at, String title, String body, bool exact) =>
    PlannedReminder(
      id: reminderId(entry.key, kind),
      key: entry.key,
      kind: kind,
      at: at,
      title: title,
      body: body,
      exact: exact,
    );
