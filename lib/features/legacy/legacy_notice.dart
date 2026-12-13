import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/session/session_controller.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../chronometer/chrono_request.dart';
import '../chronometer/chronometer_controller.dart';
import 'legacy_import.dart';

// «Recuperamos 3 trabajos de este teléfono» (maqueta del 13-Dic, opción A de Luis): una sola vez, cuando la sincronía recuperó
// trabajos de la 2.3.1. Si no había ninguno, no sale nada.

class LegacyNoticeController extends Notifier<LegacyImportResult?> {
  @override
  LegacyImportResult? build() {
    // Lo recuperado es de esa cuenta: si sale antes de verlo, no se le anuncia a la siguiente.
    ref.listen(sessionProvider.select((session) => session.user?.id), (_, _) => state = null);
    return null;
  }

  void recovered(LegacyImportResult result) {
    if (result.workouts > 0) state = result;
  }

  void shown() => state = null;
}

final legacyNoticeProvider = NotifierProvider<LegacyNoticeController, LegacyImportResult?>(LegacyNoticeController.new);

class LegacyNoticeHost extends ConsumerStatefulWidget {
  const LegacyNoticeHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LegacyNoticeHost> createState() => _LegacyNoticeHostState();
}

class _LegacyNoticeHostState extends ConsumerState<LegacyNoticeHost> {
  // En la primera entrada también sale la hoja «¿Te avisamos?», que lo taparía: se mira de nuevo hasta que no haya nada encima.
  static const _retry = Duration(seconds: 1);
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _show() {
    _timer?.cancel();
    if (!mounted) return;
    final result = ref.read(legacyNoticeProvider);
    if (result == null) return;
    final router = ref.read(routerProvider);
    final path = router.routerDelegate.currentConfiguration.uri.path;
    final outside = path == AppRoutes.splash || AppRoutes.public.contains(path);
    final covered = rootNavigatorKey.currentState?.canPop() ?? true;
    final context = rootNavigatorKey.currentContext;
    if (outside || covered || context == null || !context.mounted) {
      _timer = Timer(_retry, _show);
      return;
    }
    ref.read(legacyNoticeProvider.notifier).shown();
    final l10n = AppLocalizations.of(context);
    // Con el cronómetro corriendo, arriba y sin «Ver», como los recordatorios: no tapa el reloj ni saca de ahí.
    final running = path == AppRoutes.home && ref.read(chronoPhaseProvider) == ChronometerPhase.running;
    final id = result.latestId;
    showAppToast(
      context,
      l10n.legacyRecovered(result.workouts),
      long: true,
      top: running,
      actionLabel: running ? null : l10n.chronoView,
      // El más reciente; si solo eran agendados, que no salen en el carrusel, el Calendario en su día.
      onAction: running
          ? null
          : () => id == null
                ? router.go(AppRoutes.calendarDay(result.scheduledDay))
                : unawaited(router.push(AppRoutes.workoutsOf(id: id))),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(legacyNoticeProvider, (_, next) {
      if (next != null) _show();
    });
    return widget.child;
  }
}
