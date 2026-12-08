// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'EQUITIME CRONÓMETRO';

  @override
  String get navChronometer => 'Cronómetro';

  @override
  String get navHorses => 'Caballos';

  @override
  String get navTrends => 'Tendencias';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navMore => 'Más';

  @override
  String get navComingSoon => 'En construcción';

  @override
  String get chronometerTitle => 'Cronómetro';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get networkOffline => 'Sin señal. Todo se guarda en el teléfono.';

  @override
  String get networkServerDown => 'No hay comunicación con el servidor. Todo se guarda en el teléfono.';

  @override
  String get networkBack => 'Conexión restablecida';

  @override
  String get errorNoConnection => 'Sin conexión a internet.';

  @override
  String get errorTimeout => 'El servidor tardó demasiado en responder.';

  @override
  String get errorServer => 'El servidor tuvo un problema. Intenta de nuevo.';

  @override
  String get errorGeneric => 'Algo salió mal. Intenta de nuevo.';
}
