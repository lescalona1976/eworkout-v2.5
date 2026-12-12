import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../chronometer/track/track_model.dart';
import '../chronometer/track/track_view.dart';
import 'workout_models.dart';

// Los textos de un trabajo. Los valores de la base van en inglés (Dirt, Breezing, Gate A: «los tipos en inglés», N9); la
// fecha y la hora, en el idioma del teléfono.

String _locale(BuildContext context) => Localizations.localeOf(context).toString();

// «Hoy · 6:42 a. m.», «Ayer · 6:10 a. m.» o «5 dic 2026 · 6:10 a. m.». La hora es la del lugar donde se cronometró, como la
// guarda la base (decisión del 8-Dic sobre la zona horaria).
//
// Si quien mira está en otra zona que el lugar (el trabajo trae su desfase, 04 § 7.5), se muestran las dos horas: «Hoy · 6:42 a. m.,
// hora del lugar (7:42 a. m. aquí)». Si aquí ya es otro día, la hora de aquí lleva su fecha.
String workoutWhen(BuildContext context, DateTime? date, {int? utcOffset, DateTime? now}) {
  if (date == null) return '';
  final l10n = AppLocalizations.of(context);
  final locale = _locale(context);
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final day = DateUtils.dateOnly(date);
  final time = DateFormat.jm(locale).format(date);
  final dayText = switch (today.difference(day).inDays) {
    0 => l10n.workoutToday,
    1 => l10n.workoutYesterday,
    _ => DateFormat.yMMMd(locale).format(date),
  };
  final place = l10n.workoutDateTime(dayText, time);
  if (utcOffset == null) return place;
  final here = workoutInstant(date.toIso8601String(), utcOffset)!.toLocal();
  if (here.timeZoneOffset.inMinutes == utcOffset) return place;
  final hereTime = DateFormat.jm(locale).format(here);
  final hereText = DateUtils.isSameDay(here, date)
      ? hereTime
      : l10n.workoutDateTime(DateFormat.MMMd(locale).format(here), hereTime);
  return l10n.workoutPlaceAndHere(place, hereText);
}

String workoutTime(BuildContext context, DateTime? date) =>
    date == null ? '' : DateFormat.jm(_locale(context)).format(date);

// La salida corta: «5F», «Gate A». Con la distancia confirmada de la 2.3.1, esa manda (`workout_carousel_page.dart:2132`).
String workoutStart(WorkoutItem item) {
  final actual = item.workout.actualDistanceFurlongs;
  if (actual != null && actual > 0) return '${actual}F';
  return distanceShort(item.workout.distance);
}

// «good» → «Good»: los valores de la base, con mayúscula.
String capitalized(String value) => value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

// La línea de arriba de la pista: «Distancia 5F · Dirt · Breezing · 5 lapsos» (Luis, 8-Dic: es la distancia, no la salida).
String workoutSummary(AppLocalizations l10n, WorkoutItem item) => [
  if (workoutStart(item).isNotEmpty) l10n.workoutDistanceValue(workoutStart(item)),
  if (item.workout.surface.isNotEmpty) item.workout.surface,
  if (item.workout.workoutType.isNotEmpty) item.workout.workoutType,
  l10n.workoutLapsCount(item.laps.length),
].join(' · ');

String audienceLabel(AppLocalizations l10n, MediaAudience audience) => switch (audience) {
  MediaAudience.public => l10n.audiencePublic,
  MediaAudience.team => l10n.audienceTeam,
  MediaAudience.private => l10n.audiencePrivate,
};

IconData audienceIcon(MediaAudience audience) => switch (audience) {
  MediaAudience.public => Icons.public_rounded,
  MediaAudience.team => Icons.group_outlined,
  MediaAudience.private => Icons.lock_outline_rounded,
};

// El color del trazo: el del trabajo (el número de color de Flutter que guarda la 2.3.1) o, sin él, el de la preferencia.
Color? workoutColor(String customColor) {
  final value = int.tryParse(customColor.trim());
  return value == null ? null : AppChronometerPalette.fromArgb(value);
}

TrackSurface trackSurface(String surface) => switch (surface) {
  'Turf' => TrackSurface.turf,
  'Artificial' => TrackSurface.artificial,
  _ => TrackSurface.dirt,
};

// La salida y los lapsos de la pista, como la 2.3.1 (`workout_carousel_page.dart:2847-2876`): sin distancia, 5F; con la
// distancia confirmada, la ruta son los últimos furlongs antes de la raya; si no, los lapsos marcados o, si son menos, hasta la
// raya. Con el tope de la pista de eAuction (`lapsMax`).
({TrackStart start, int laps}) trackRoute(WorkoutItem item) {
  final distance = item.workout.distance.isEmpty ? '05 Furlongs' : item.workout.distance;
  var start = TrackStart.fromDistance(distance);
  var laps = item.laps.length;
  final actual = item.workout.actualDistanceFurlongs;
  if (actual != null && actual > 0 && !start.isGate) {
    start = TrackStart.values.firstWhere(
      (candidate) => !candidate.isGate && candidate != TrackStart.wire && candidate.wireLaps == actual,
      orElse: () => start,
    );
    laps = actual;
  } else if (laps < start.wireLaps) {
    laps = start.wireLaps;
  }
  return (start: start, laps: laps.clamp(0, start.lapsMax));
}

// La superficie en el idioma del teléfono (Tendencias); lo desconocido, «Sin dato».
String surfaceName(AppLocalizations l10n, String surface) => switch (surface) {
  'Dirt' => l10n.surfaceDirt,
  'Turf' => l10n.surfaceTurf,
  'Artificial' => l10n.surfaceArtificial,
  _ => l10n.trendsUnknown,
};
