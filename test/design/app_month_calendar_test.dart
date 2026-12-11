import 'package:eworkout/design/theme.dart';
import 'package:eworkout/design/widgets/app_month_calendar.dart';
import 'package:eworkout/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// El calendario propio (fase 6; Luis, 10-Dic): mes y semana desde el lunes, las marcas, los días que no se eligen, mantener
// presionado, «Hoy» y moverse entre meses.
void main() {
  final today = DateTime(2026, 12, 10);

  Future<void> pump(
    WidgetTester tester, {
    DateTime? selected,
    bool week = false,
    DateTime? firstDay,
    ValueChanged<DateTime>? onSelected,
    ValueChanged<DateTime>? onLongPress,
    ValueChanged<bool>? onWeekChanged,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.build(Brightness.light),
      home: Scaffold(
        body: AppMonthCalendar(
          selected: selected ?? today,
          today: today,
          week: week,
          firstDay: firstDay,
          onSelected: onSelected ?? (_) {},
          onLongPress: onLongPress,
          onWeekChanged: onWeekChanged,
          marksFor: (day) => day.day == 10 ? (done: 2, scheduled: 1) : (done: 0, scheduled: 0),
        ),
      ),
    ),
  );

  testWidgets('el mes: diciembre 2026 empieza en martes, con los 31 días y las marcas', (tester) async {
    await pump(tester);
    expect(find.text('Diciembre de 2026'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    // Los días llevan su fecha completa y sus marcas para el lector de pantalla.
    expect(find.bySemanticsLabel(RegExp('jueves, 10 de diciembre, 2 hechos, 1 agendado')), findsOneWidget);
    // El 1 de diciembre de 2026 es martes: hay un hueco el lunes.
    final first = tester.getTopLeft(find.text('1'));
    final second = tester.getTopLeft(find.text('2'));
    expect(second.dx, greaterThan(first.dx));
  });

  testWidgets('tocar elige; los días antes del primero no se eligen; mantener presionado avisa', (tester) async {
    DateTime? picked;
    DateTime? held;
    await pump(tester, firstDay: today, onSelected: (day) => picked = day, onLongPress: (day) => held = day);
    await tester.tap(find.text('9'));
    expect(picked, isNull);
    await tester.tap(find.text('15'));
    expect(picked, DateTime(2026, 12, 15));
    await tester.longPress(find.text('20'));
    expect(held, DateTime(2026, 12, 20));
  });

  testWidgets('las flechas cambian de mes; «Hoy» vuelve a hoy y lo elige', (tester) async {
    DateTime? picked;
    await pump(tester, onSelected: (day) => picked = day);
    await tester.tap(find.bySemanticsLabel('Siguiente'));
    await tester.pump();
    expect(find.text('Enero de 2027'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Hoy'));
    await tester.pump();
    expect(find.text('Diciembre de 2026'), findsOneWidget);
    expect(picked, today);
  });

  testWidgets('la semana: solo los 7 días de la semana elegida, de lunes a domingo', (tester) async {
    bool? week;
    await pump(tester, selected: DateTime(2026, 12, 11), week: true, onWeekChanged: (value) => week = value);
    for (final day in ['7', '8', '9', '10', '11', '12', '13']) {
      expect(find.text(day), findsOneWidget);
    }
    expect(find.text('14'), findsNothing);
    expect(find.text('6'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Semana'));
    expect(week, isFalse);
  });
}
