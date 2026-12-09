import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_failure.dart';
import '../../core/api/failure_messages.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/sync/outbox.dart';
import '../../l10n/app_localizations.dart';
import '../more/chronometer_preferences.dart';
import '../more/screens/chronometer_preferences_screen.dart';
import '../workouts/workouts_repository.dart';
import 'horse_models.dart';

// Los textos de Caballos: la base guarda en inglés y la app traduce (360, 4.2: sexo, edad y pelaje traducidos).

String genderLabel(AppLocalizations l10n, HorseGender gender) => switch (gender) {
  HorseGender.unassigned => l10n.genderUnassigned,
  HorseGender.stallion => l10n.genderStallion,
  HorseGender.mare => l10n.genderMare,
  HorseGender.gelding => l10n.genderGelding,
  HorseGender.colt => l10n.genderColt,
  HorseGender.filly => l10n.genderFilly,
};

String accessLabel(AppLocalizations l10n, AccessLevel level) => switch (level) {
  AccessLevel.owner => l10n.accessOwner,
  AccessLevel.trainer => l10n.accessTrainer,
  AccessLevel.guest => l10n.accessGuest,
  AccessLevel.blocked => l10n.accessBlocked,
};

String accessHint(AppLocalizations l10n, AccessLevel level) => switch (level) {
  AccessLevel.owner => l10n.accessOwnerHint,
  AccessLevel.trainer => l10n.accessTrainerHint,
  AccessLevel.guest => l10n.accessGuestHint,
  AccessLevel.blocked => l10n.accessBlockedHint,
};

// El ícono de cada nivel, como la página de usuarios de la 2.3.1.
IconData accessIcon(AccessLevel level) => switch (level) {
  AccessLevel.owner => Icons.workspace_premium_rounded,
  AccessLevel.trainer => Icons.fitness_center_rounded,
  AccessLevel.guest => Icons.visibility_outlined,
  AccessLevel.blocked => Icons.block_rounded,
};

String coatLabel(AppLocalizations l10n, UnassignedCoat coat) => ChronometerPreferencesScreen.coatLabel(l10n, coat);

Color coatColor(UnassignedCoat coat) => ChronometerPreferencesScreen.coatColor(coat);

String shortDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(date.toLocal());

String dateTime(BuildContext context, DateTime date) =>
    DateFormat.MMMd(Localizations.localeOf(context).toString()).add_jm().format(date.toLocal());

// «Potranca · 3 años · Castaño»: lo que haya.
String horseSummary(BuildContext context, HorseItem item) {
  final l10n = AppLocalizations.of(context);
  final age = item.ageAt(DateTime.now());
  return [
    genderLabel(l10n, item.gender),
    if (age != null) l10n.horseAge(age),
    coatLabel(l10n, item.coat),
    if ((item.horse.breed ?? '').trim().isNotEmpty) item.horse.breed!.trim(),
  ].join(' · ');
}

// «Hijo de X y Y», bien escrito también si falta el padre (360, 4.2).
String? pedigree(AppLocalizations l10n, String? sire, String? dame) {
  final father = (sire ?? '').trim();
  final mother = (dame ?? '').trim();
  if (father.isNotEmpty && mother.isNotEmpty) return l10n.horsePedigree(father, mother);
  if (father.isNotEmpty) return l10n.horsePedigreeSire(father);
  if (mother.isNotEmpty) return l10n.horsePedigreeDame(mother);
  return null;
}

String horseName(AppLocalizations l10n, String name) => name.trim().isEmpty ? l10n.horseUnnamed : name.trim();

// El motivo de una cuarentena o de un rechazo, por `code` (la app nunca muestra el texto del servidor).
String syncReason(AppLocalizations l10n, String? code) => switch (code) {
  'FORBIDDEN' => l10n.syncReasonForbidden,
  'ACCESS_BLOCKED' => l10n.syncReasonBlocked,
  SyncCodes.horseNotFound => l10n.syncReasonNotFound,
  SyncCodes.lastOwner => l10n.syncReasonLastOwner,
  SyncCodes.accessRemoved => l10n.syncReasonAccessRemoved,
  SyncCodes.horseDeleted => l10n.syncReasonHorseDeleted,
  'VALIDATION_FAILED' => l10n.syncReasonInvalid,
  WorkoutCodes.workoutDeleted => l10n.syncReasonWorkoutDeleted,
  WorkoutCodes.workoutNotFound || 'PARENT_NOT_FOUND' => l10n.syncReasonWorkoutNotFound,
  'HORSE_LOCKED' => l10n.syncReasonHorseLocked,
  'LAPS_LOCKED' => l10n.syncReasonLapsLocked,
  _ => l10n.syncReasonOther(code ?? '?'),
};

const _horseCodes = {'FORBIDDEN', 'ACCESS_BLOCKED', SyncCodes.horseNotFound, SyncCodes.lastOwner, 'VALIDATION_FAILED'};

// Un fallo de una acción en línea (usuarios, enlaces, borrar para todos).
String horseFailure(AppLocalizations l10n, ApiFailure failure, NetworkStatus network) {
  if (failure.code == 'SHARE_LINK_EXPIRED') return l10n.shareExpired;
  if (failure.code == 'SHARE_LINK_NOT_FOUND') return l10n.shareNotFound;
  if (_horseCodes.contains(failure.code)) return syncReason(l10n, failure.code);
  return failureMessage(l10n, failure, network: network) ?? l10n.errorGeneric;
}
