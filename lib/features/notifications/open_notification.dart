import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/sync/sync_controller.dart';
import '../chronometer/chrono_request.dart';
import '../live/live_now.dart';
import '../workouts/workout_models.dart';
import '../workouts/workouts_providers.dart';
import '../workouts/workouts_repository.dart';
import 'notifications_api.dart';
import 'notifications_providers.dart';
import 'push_service.dart';

// Abrir el aviso de un trabajo: el toque del push, su «Abrir» con la app abierta y la bandeja (tramo 3c) abren lo mismo, desde
// aquí (360 de la app, «Aguas abajo»). Con la regla del agendador (Luis, 12-Dic): el cronómetro se abre solo a quien agendó; a los
// demás, el Calendario en su día, donde se confirma antes de cronometrarlo.

// Lo que se espera a la sincronización antes de abrir: sin red, se abre lo que el teléfono ya tiene.
const noticeSyncWait = Duration(seconds: 6);

/// El visor. Si el de arriba ya es ese, no se abre dos veces.
void openLive(GoRouter router, String idLive) {
  if (topPath(router) == AppRoutes.live(idLive)) return;
  unawaited(router.push(AppRoutes.live(idLive)));
}

/// Un agendado que otra persona ya está transmitiendo (Luis, 12-Dic): abre el visor en vez del Calendario. Devuelve true si ya abrió, o
/// si no se puede navegar.
Future<bool> openScheduledLive(
  WidgetRef ref,
  GoRouter router,
  CalendarEntry entry, {
  required bool Function() stillHere,
}) async {
  if (!entry.scheduled) return false;
  final live = await ref.read(liveNowProvider.notifier).forScheduled({for (final item in entry.items) item.id});
  if (!stillHere()) return true;
  if (live == null) return false;
  openLive(router, live.id);
  return true;
}

/// Marca leída la fila del aviso en la bandeja y recuenta. Sin red falla en silencio: sigue sin leer (eAuction, igual).
Future<void> markNoticeRead(WidgetRef ref, String idNotification) async {
  if (idNotification.isEmpty) return;
  try {
    await ref.read(notificationsApiProvider).markRead(idNotification);
  } on Object catch (error) {
    debugPrint('markNoticeRead => $error');
  }
  ref.invalidate(unreadNotificationsProvider);
}

/// Sincroniza (con tope) y abre: mi agendado pendiente en el cronómetro, el trabajo hecho en el carrusel; si no, el caballo o el
/// Calendario en su día. [stillHere] dice si se puede navegar todavía (la pantalla sigue y hay sesión).
Future<void> openWorkoutNotice(
  WidgetRef ref,
  GoRouter router,
  PushMessage message, {
  required bool Function() stillHere,
}) async {
  // En vivo (fase 7): el visor, que si ya terminó abre el trabajo.
  if (message.isLive) {
    openLive(router, message.idLive);
    return;
  }
  try {
    await ref.read(syncControllerProvider.notifier).sync().timeout(noticeSyncWait);
  } on Object catch (error) {
    debugPrint('openWorkoutNotice => sin sincronizar: $error');
  }
  List<WorkoutItem> items;
  try {
    items = await ref.read(calendarProvider.future);
  } on Object {
    items = const [];
  }
  if (!stillHere()) return;
  final item = items.where((item) => item.id == message.workoutId).firstOrNull;
  if (item != null && message.type == PushType.scheduled) {
    final entry = CalendarEntry.group(items).where((entry) => entry.items.contains(item)).firstOrNull;
    // Pendiente y lo agendé yo: el cronómetro con el agendado (como el recordatorio).
    if (entry != null && entry.runsDirectly) {
      ref.read(chronoRequestProvider.notifier).send(ChronoRequest(scheduled: entry));
      router.go(AppRoutes.home);
      return;
    }
    if (entry != null && await openScheduledLive(ref, router, entry, stillHere: stillHere)) return;
  }
  // Hecho: el trabajo en el carrusel.
  if (item != null && !WorkoutsRepository.scheduled(item.workout)) {
    // Sin esperar: el futuro de `push` termina al volver.
    unawaited(router.push(AppRoutes.workoutsOf(idHorse: item.workout.idHorse, id: item.id)));
    return;
  }
  // Un agendado de otro, borrado o que todavía no bajó: el Calendario en su día, o el caballo.
  if (message.type == PushType.executed && message.idHorse.isNotEmpty) {
    router.go(AppRoutes.horseDetail(message.idHorse));
    return;
  }
  final date = item?.date ?? message.date;
  router.go(AppRoutes.calendarDay(date == null ? null : DateTime(date.year, date.month, date.day)));
}
