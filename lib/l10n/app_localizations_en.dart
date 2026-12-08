// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'EQUITIME CHRONOMETER';

  @override
  String get navChronometer => 'Chronometer';

  @override
  String get navHorses => 'Horses';

  @override
  String get navTrends => 'Trends';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navMore => 'More';

  @override
  String get navComingSoon => 'Coming soon';

  @override
  String get chronometerTitle => 'Chronometer';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get networkOffline => 'No signal. Everything is saved on the phone.';

  @override
  String get networkServerDown => 'Can\'t reach the server. Everything is saved on the phone.';

  @override
  String get networkBack => 'Connection restored';

  @override
  String get errorNoConnection => 'No internet connection.';

  @override
  String get errorTimeout => 'The server took too long to respond.';

  @override
  String get errorServer => 'The server had a problem. Please try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';
}
