import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/design/widgets/app_sheet.dart';
import 'package:eworkout/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

// Prueba de humo del esqueleto: la app arranca en claro y en oscuro con la paleta dorada de la maqueta, la barra de 5 pestañas
// navega, el cronómetro abre a pantalla completa y la hoja de confirmar responde.
void main() {
  Future<void> pumpApp(WidgetTester tester, Brightness brightness) async {
    // Directo a las pestañas: el arranque y el acceso tienen sus propias pruebas. En inglés, como antes del selector.
    await TestPhone().pump(
      tester,
      brightness: brightness,
      initialLocation: AppRoutes.home,
      preferenceValues: {'ew2_language': 'en'},
    );
    await tester.pumpAndSettle();
  }

  for (final brightness in Brightness.values) {
    testWidgets('arranca en ${brightness.name} con la paleta de la maqueta y la barra de 5 pestañas', (tester) async {
      await pumpApp(tester, brightness);
      final context = tester.element(find.byType(AppNavBar));
      final colors = context.colors;
      final expected = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
      expect(Theme.of(context).brightness, brightness);
      expect(colors.primary, expected.primary);
      expect(Theme.of(context).colorScheme.primary, expected.primary);
      expect(Theme.of(context).colorScheme.surface, expected.screen);
      // Las 5 pestañas con sus íconos de Karelis; en oscuro, cada uno sobre su placa clara.
      expect(find.byType(AppKarelisIcon), findsNWidgets(5));
      final plates = find.descendant(
        of: find.byType(AppKarelisIcon),
        matching: find.byWidgetPredicate(
          (widget) => widget is Container && (widget.decoration as BoxDecoration?)?.color == AppPalette.karelisPlate,
        ),
      );
      expect(plates, brightness == Brightness.dark ? findsNWidgets(5) : findsNothing);
      for (final label in ['Chronometer', 'Horses', 'Trends', 'Calendar', 'More']) {
        expect(find.descendant(of: find.byType(AppNavBar), matching: find.text(label)), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('la barra cambia de pestaña y el cronómetro abre fuera de ella', (tester) async {
    await pumpApp(tester, Brightness.light);
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text('Calendar')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Calendar'), findsOneWidget);

    final context = tester.element(find.byType(AppNavBar));
    ProviderScope.containerOf(context).read(routerProvider).push(AppRoutes.chronometer);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Chronometer'), findsOneWidget);
    expect(find.byType(AppNavBar), findsNothing);
  });

  testWidgets('la hoja de confirmar: Cancelar con contorno y Eliminar en rojo', (tester) async {
    await pumpApp(tester, Brightness.light);
    final context = tester.element(find.byType(AppNavBar));
    final result = showAppConfirmSheet(
      context: context,
      title: 'Eliminar',
      icon: Icons.delete_outline_rounded,
      confirmLabel: 'Eliminar',
      confirmIcon: Icons.delete_outline_rounded,
      cancelLabel: 'Cancelar',
      destructive: true,
    );
    await tester.pumpAndSettle();
    // Solo los de la hoja: la pestaña de inicio ya tiene su propio botón (Trabajos).
    final inSheet = find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppButton));
    final buttons = tester.widgetList<AppButton>(inSheet).toList();
    expect(buttons.map((button) => button.variant), [AppButtonVariant.outline, AppButtonVariant.danger]);
    await tester.tap(find.widgetWithText(AppButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });
}
