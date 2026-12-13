import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/app/config.dart';
import 'package:eworkout/app/shell/app_menu_drawer.dart';
import 'package:eworkout/design/widgets/app_bar_back_button.dart';
import 'package:eworkout/design/widgets/app_bottom_bar.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/design/widgets/app_menu_bar.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/design/widgets/app_sheet.dart';
import 'package:eworkout/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/app_harness.dart';

// Prueba de humo del esqueleto: la app arranca en claro y en oscuro con la paleta dorada de la maqueta, la barra de 5 pestañas
// navega, el cronómetro abre a pantalla completa y la hoja de confirmar responde. La navegación v3: el cronómetro sin pestañas,
// con ☰, el menú lateral y sus herramientas abajo.
void main() {
  // Directo a las pestañas (Caballos: el cronómetro no lleva la barra): el arranque y el acceso tienen sus propias pruebas. En
  // inglés, como antes del selector.
  Future<void> pumpApp(WidgetTester tester, Brightness brightness, {String location = AppRoutes.horses}) async {
    await TestPhone().pump(
      tester,
      brightness: brightness,
      initialLocation: location,
      preferenceValues: {'ew2_language': 'en'},
    );
    await tester.pumpAndSettle();
  }

  // El destino marcado del menú lateral.
  Finder selectedRow() => find.descendant(
    of: find.byType(AppMenuDrawer),
    matching: find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.selected == true),
  );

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

  testWidgets('navegación v3: el cronómetro sin pestañas, con ☰, menú lateral y herramientas', (tester) async {
    await pumpApp(tester, Brightness.light, location: AppRoutes.home);
    // Abajo, las herramientas en la misma caja; ninguna pestaña.
    expect(find.byType(AppNavBar), findsOneWidget);
    expect(find.byType(AppBottomBar), findsOneWidget);
    for (final label in ['Workouts', 'Camera', 'Note', 'Comment', 'Settings']) {
      expect(find.descendant(of: find.byType(AppNavBar), matching: find.text(label)), findsOneWidget);
    }
    expect(find.descendant(of: find.byType(AppNavBar), matching: find.text('Horses')), findsNothing);

    // Cámara (fase 5): la primera vez, la hoja dice para qué es antes del aviso del sistema; cerrarla no abre la cámara.
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text('Camera')));
    await tester.pumpAndSettle();
    expect(find.text('Use the camera'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Use the camera'), findsNothing);
    expect(find.byType(AppNavBar), findsOneWidget);

    // El ☰ abre el menú (propuesta A, 9-Dic): la marca, tu perfil, los dos grupos y los seis destinos con su línea, el
    // cronómetro marcado y la versión al pie.
    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    final drawer = find.byType(AppMenuDrawer);
    for (final label in [
      'EQUITIME',
      'CHRONOMETER',
      'See my profile',
      'TIMING',
      'YOUR STABLE',
      'Chronometer',
      'Time a workout',
      'Workouts',
      'Horses',
      'Trends',
      'Calendar',
      'More',
      'Version ${AppConfig.versionLabel}',
    ]) {
      expect(
        find.descendant(of: drawer, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(find.descendant(of: selectedRow(), matching: find.text('Chronometer')), findsOneWidget);
    // Caballos: el menú se cierra y vuelve la barra de pestañas.
    await tester.tap(find.descendant(of: drawer, matching: find.text('Horses')));
    await tester.pumpAndSettle();
    expect(drawer, findsNothing);
    expect(find.descendant(of: find.byType(AppNavBar), matching: find.text('Calendar')), findsOneWidget);

    // Trabajos, encima de todo: ☰ en lugar de Volver, y su menú marca Trabajos.
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text('Chronometer')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text('Workouts')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppMenuBar, 'Workouts'), findsOneWidget);
    expect(find.byType(AppBarBackButton), findsNothing);
    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    expect(find.descendant(of: selectedRow(), matching: find.text('Workouts')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el ☰ está en las seis pantallas principales y su menú marca la actual (Luis, 13-Dic)', (tester) async {
    // El teléfono más angosto: la cabecera de Caballos lleva ☰, logo, título, «Agregar» y ayuda.
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, Brightness.light, location: AppRoutes.home);
    for (final name in ['Horses', 'Trends', 'Calendar', 'More', 'Workouts', 'Chronometer']) {
      await tester.tap(find.byType(AppMenuButton));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AppMenuDrawer), matching: find.text(name)));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppMenuBar, name), findsOneWidget, reason: name);
      await tester.tap(find.byType(AppMenuButton));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: selectedRow(), matching: find.text(name)),
        findsOneWidget,
        reason: name,
      );
      await tester.tapAt(const Offset(350, 400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('Ajustes del cronómetro abre las preferencias encima de todo', (tester) async {
    await pumpApp(tester, Brightness.light, location: AppRoutes.home);
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text('Settings')));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).last);
    expect(GoRouter.of(context).state.uri.path, AppRoutes.chronometerSettings);
    expect(find.byType(AppMenuButton), findsNothing);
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
    // Solo los de la hoja.
    final inSheet = find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppButton));
    final buttons = tester.widgetList<AppButton>(inSheet).toList();
    expect(buttons.map((button) => button.variant), [AppButtonVariant.outline, AppButtonVariant.danger]);
    await tester.tap(find.widgetWithText(AppButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });
}
