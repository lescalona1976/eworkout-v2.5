import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../workouts/workouts_providers.dart';

// Abrir el cronómetro con algo puesto (fase 6): los caballos (la ficha, tocar el caballo) o un agendado (la ficha, el Calendario,
// «Agendados de hoy»). La pestaña del cronómetro vive siempre: el pedido espera aquí y ella lo toma cuando puede, con el
// cronómetro en reposo. Si está corriendo, no se pisa nada.
class ChronoRequest {
  const ChronoRequest({this.horses = const [], this.scheduled});

  final List<String> horses;
  final CalendarEntry? scheduled;
}

class ChronoRequestController extends Notifier<ChronoRequest?> {
  @override
  ChronoRequest? build() => null;

  void send(ChronoRequest request) => state = request;

  // La pestaña lo tomó (o lo descartó): se limpia.
  ChronoRequest? take() {
    final request = state;
    state = null;
    return request;
  }
}

final chronoRequestProvider = NotifierProvider<ChronoRequestController, ChronoRequest?>(ChronoRequestController.new);

// Deja el pedido y va a la pestaña del cronómetro.
void openChronometer(BuildContext context, WidgetRef ref, ChronoRequest request) {
  ref.read(chronoRequestProvider.notifier).send(request);
  context.go(AppRoutes.home);
}
