import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/core/sync/outbox.dart';
import 'package:eworkout/core/sync/sync_controller.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_bar_back_button.dart';
import 'package:eworkout/design/widgets/app_card_tabs.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/design/widgets/app_message.dart';
import 'package:eworkout/design/widgets/app_initials_circle.dart';
import 'package:eworkout/design/widgets/app_mdi_icon.dart';
import 'package:eworkout/design/widgets/app_text_field.dart';
import 'package:eworkout/features/horses/horse_actions.dart';
import 'package:eworkout/features/horses/horse_models.dart';
import 'package:eworkout/features/horses/widgets/horse_card.dart';
import 'package:eworkout/features/horses/widgets/horse_widgets.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../support/app_harness.dart';
import '../../support/fake_video.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';

// Las pantallas de Caballos (maqueta, entregas 1 y 2) por nivel de acceso: la lista con sus accesos directos, «⋯», la ficha, el
// botón del cronómetro (la regla de la 2.3.1), el alta sin red, «Por subir», borrar para todos, usuarios y recibir un enlace.
void main() {
  final l10n = AppLocalizationsEs();

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  // Cuatro caballos, uno por nivel. Rayo es favorito y Sombra es nuevo; el orden de entrada es el nombre (Luis, 8-Dic).
  List<Map<String, Object?>> stable() => [
    horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Owner'),
    horseChange(id: 'h2', name: 'Rayo del Bajío', gender: 'colt', accessType: 'Trainer', isFavorite: true),
    horseChange(id: 'h3', name: 'Sombra Negra', gender: 'gelding', color: 'Black', accessType: 'Guest', isNew: true),
    horseChange(id: 'h4', name: 'Plata Gris', accessType: 'Blocked'),
  ];

  // Dónde está la app, también tras un `push` dentro de la pestaña (go_router lo guarda como `ImperativeRouteMatch`).
  Uri location(WidgetTester tester) {
    final config = GoRouter.of(tester.element(find.byType(Scaffold).last)).routerDelegate.currentConfiguration;
    var uri = config.uri;
    void visit(List<RouteMatchBase> matches) {
      for (final match in matches) {
        if (match is ImperativeRouteMatch) uri = match.matches.uri;
        if (match is ShellRouteMatch) visit(match.matches);
      }
    }

    visit(config.matches);
    return uri;
  }

  Map<String, dynamic> bodyOf(TestPhone phone, String route) =>
      jsonDecode(jsonEncode(phone.api.calls(route).last.data)) as Map<String, dynamic>;

  // Con la sesión guardada, el arranque baja los caballos y se toca «Caballos».
  Future<TestPhone> openHorses(
    WidgetTester tester, {
    List<Map<String, Object?>>? horses,
    List<Override> extraOverrides = const [],
    void Function(TestPhone phone)? prepare,
  }) async {
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [FakeReply(200, changesPage(horses ?? stable()))]);
    prepare?.call(phone);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false}, extraOverrides: extraOverrides);
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    // El cronómetro no lleva la barra de pestañas (navegación v3): se llega por el ☰.
    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navHorses).last);
    await tester.pumpAndSettle();
    return phone;
  }

  Finder card(String name) => find.ancestor(of: find.text(name), matching: find.byType(HorseCard));

  Finder inCard(String name, String text) => find.descendant(of: card(name), matching: find.text(text));
  // Los accesos directos de la tarjeta son solo ícono (Luis, 8-Dic): se buscan por su nombre, el del aviso al mantener el dedo.
  Finder shortcutIn(String name, String label) => find.descendant(of: card(name), matching: find.byTooltip(label));

  // La lista se arma al bajar: lo de abajo aparece desplazándose.
  Future<void> reveal(WidgetTester tester, String name) async {
    final finder = find.text(name);
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, AppSize.touch * 4, scrollable: find.byType(Scrollable).first);
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    // El botón del cronómetro espera a ver si es doble toque.
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'la lista sale del teléfono por nombre, sin subir a favoritos ni nuevos; cada nivel con sus accesos directos',
    (tester) async {
      await openHorses(tester);
      // El orden, de arriba abajo (el último se arma al bajar).
      final names = tester.widgetList<HorseCard>(find.byType(HorseCard)).map((widget) => widget.item.name).toList();
      expect(names.take(3), ['Luna Tormenta', 'Plata Gris', 'Rayo del Bajío']);

      for (final text in [l10n.horseTrain, l10n.horseEdit, l10n.horseTrends, l10n.horseUsers, l10n.horseShare]) {
        expect(shortcutIn('Luna Tormenta', text), findsOneWidget, reason: 'Owner: $text');
      }
      expect(shortcutIn('Luna Tormenta', l10n.horseWorkouts), findsNothing);

      for (final text in [l10n.horseTrain, l10n.horseEdit, l10n.horseWorkouts, l10n.horseTrends]) {
        expect(shortcutIn('Rayo del Bajío', text), findsOneWidget, reason: 'Trainer: $text');
      }
      // Solo ícono: ningún texto de acceso directo dentro de la tarjeta, y todos en una sola fila.
      expect(inCard('Rayo del Bajío', l10n.horseEdit), findsNothing);
      final rows = {
        for (final text in [l10n.horseTrain, l10n.horseEdit, l10n.horseWorkouts, l10n.horseTrends])
          tester.getTopLeft(shortcutIn('Rayo del Bajío', text)).dy,
      };
      expect(rows, hasLength(1));
      expect(shortcutIn('Rayo del Bajío', l10n.horseShare), findsNothing);
      expect(shortcutIn('Rayo del Bajío', l10n.horseUsers), findsNothing);

      expect(shortcutIn('Sombra Negra', l10n.horseWorkouts), findsOneWidget);
      expect(shortcutIn('Sombra Negra', l10n.horseTrends), findsOneWidget);
      expect(shortcutIn('Sombra Negra', l10n.horseTrain), findsNothing);
      expect(shortcutIn('Sombra Negra', l10n.horseEdit), findsNothing);
      expect(inCard('Sombra Negra', l10n.horseNewBadge), findsOneWidget);
      expect(find.textContaining('Ves sus trabajos desde el'), findsOneWidget);
      // Traducidos: «Castrado · … · Negro».
      expect(find.textContaining('Castrado'), findsOneWidget);

      await reveal(tester, 'Plata Gris');
      expect(find.textContaining('Bloqueado desde'), findsOneWidget);
      expect(shortcutIn('Plata Gris', l10n.horseTrain), findsNothing);
      // El caballo se dibuja con los íconos de Karelis, nunca con una pata.
      expect(find.byIcon(Icons.pets), findsNothing);
    },
  );

  testWidgets('«⋯» guarda lo poco frecuente según el nivel', (tester) async {
    await openHorses(tester);
    Future<List<String>> sheetOf(String name) async {
      await reveal(tester, name);
      final more = find.descendant(of: card(name), matching: find.byIcon(Icons.more_horiz_rounded));
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      final found = [
        for (final text in [l10n.scheduleTitle, l10n.horseRemove, l10n.horseDeleteAll])
          if (find.text(text).evaluate().isNotEmpty) text,
      ];
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      return found;
    }

    expect(await sheetOf('Luna Tormenta'), [l10n.scheduleTitle, l10n.horseRemove, l10n.horseDeleteAll]);
    expect(await sheetOf('Rayo del Bajío'), [l10n.scheduleTitle, l10n.horseRemove]);
    expect(await sheetOf('Sombra Negra'), [l10n.horseRemove]);
    expect(await sheetOf('Plata Gris'), [l10n.horseRemove]);
  });

  testWidgets('la ficha del Owner: accesos directos, pestañas y datos; tocar la tarjeta la abre', (tester) async {
    await openHorses(tester);
    await reveal(tester, 'Luna Tormenta');
    await tester.tap(find.text('Luna Tormenta'));
    await tester.pumpAndSettle();
    expect(location(tester).path, '/horses/h1');
    // Los accesos de la ficha: una fila de botones de solo ícono, sin palabras (Luis, 8-Dic).
    for (final text in [l10n.horseTrain, l10n.horseEdit, l10n.horseUsers, l10n.horseShare]) {
      expect(find.byTooltip(text), findsOneWidget, reason: text);
      expect(find.text(text), findsNothing, reason: text);
    }
    expect(find.text(l10n.horseTabData), findsOneWidget);
    expect(find.text('Gran Viento'), findsOneWidget);
    expect(find.text('JC-2023-0412'), findsOneWidget);
    // La pestaña Trabajos sin trabajos: el mensaje y «Agregar trabajo», que abre el cronómetro (entrega 3, Luis 9-Dic).
    // La pestaña: la cifra de arriba dice lo mismo.
    await tester.tap(find.descendant(of: find.byType(AppCardTabs), matching: find.text(l10n.horseWorkouts)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.horseWorkoutsEmptyTitle), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.horseWorkoutAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horseWorkoutAdd));
    await tester.pumpAndSettle();
    expect(location(tester).path, '/home');
  });

  testWidgets('la ficha del Guest: sin accesos directos, con el aviso de su fecha; abrirla limpia «Nuevo»', (
    tester,
  ) async {
    final phone = await openHorses(
      tester,
      prepare: (phone) => phone.api.on('PUT /horses/h3/me', [
        FakeReply(200, savedHorse(id: 'h3', accessId: 'a-h3', name: 'Sombra Negra', version: 3)),
      ]),
    );
    await tester.tap(find.text('Sombra Negra'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(l10n.horseTrain), findsNothing);
    expect(find.byTooltip(l10n.horseEdit), findsNothing);
    // La pestaña: la cifra de arriba dice lo mismo.
    await tester.tap(find.descendant(of: find.byType(AppCardTabs), matching: find.text(l10n.horseWorkouts)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ves los trabajos desde el'), findsOneWidget);
    expect(bodyOf(phone, 'PUT /horses/h3/me'), {'isNew': false});
  });

  // La foto del caballo (maqueta de fotos y archivos, cuadros 2 a 4; Luis, 9-Dic): solo quien edita la cambia.
  testWidgets('la portada: sin foto, el Owner ve «Agregar foto» y abre la hoja sin «Quitar»; el Guest no ve el botón', (
    tester,
  ) async {
    await openHorses(tester);
    await reveal(tester, 'Luna Tormenta');
    await tester.tap(find.text('Luna Tormenta'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(l10n.horsePhotoChange), findsNothing);
    await tester.tap(find.bySemanticsLabel(l10n.horsePhotoAdd));
    await tester.pumpAndSettle();
    expect(find.text(l10n.horsePhoto), findsOneWidget);
    expect(find.text(l10n.profilePhotoCamera), findsOneWidget);
    expect(find.text(l10n.profilePhotoGallery), findsOneWidget);
    expect(find.text(l10n.profilePhotoRemove), findsNothing);
    await tester.tapAt(const Offset(AppSpace.l, AppSpace.l));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppBarBackButton));
    await tester.pumpAndSettle();

    await reveal(tester, 'Sombra Negra');
    await tester.tap(find.text('Sombra Negra'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(l10n.horsePhotoAdd), findsNothing);
    expect(find.bySemanticsLabel(l10n.horsePhotoChange), findsNothing);
  });

  testWidgets(
    'con foto, la cámara la cambia o la quita: quitarla va a la cola y sube sola (DELETE /horses/:id/photo)',
    (tester) async {
      final withPhoto = horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Owner');
      (withPhoto['horse']! as Map<String, Object?>)['media'] = [
        {'type': 'image', 'filename': 'app/k/horse/luna.jpg'},
      ];
      final phone = await openHorses(
        tester,
        horses: [withPhoto],
        prepare: (phone) => phone.api.on('DELETE /horses/h1/photo', [
          FakeReply(200, {'horse': horseJson(version: 4), 'access': accessJson(id: 'a-h1')}),
        ]),
      );
      await tester.tap(find.text('Luna Tormenta'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(l10n.horsePhotoAdd), findsNothing);
      await tester.tap(find.bySemanticsLabel(l10n.horsePhotoChange));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.profilePhotoRemove));
      await tester.pumpAndSettle();
      expect(find.text(l10n.photoRemoved), findsOneWidget);
      expect(phone.api.calls('DELETE /horses/h1/photo'), hasLength(1));
      // Ya sin foto: «Agregar foto» al centro.
      expect(find.bySemanticsLabel(l10n.horsePhotoAdd), findsOneWidget);
    },
  );

  testWidgets('editando, la foto que termina de subir se ve sin salir (Luis, 9-Dic, en el iPhone)', (tester) async {
    final phone = await openHorses(
      tester,
      horses: [horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Owner')],
    );
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push(AppRoutes.horseEdit('h1'));
    await tester.pumpAndSettle();
    String? shown() => tester.widgetList<AppInitialsCircle>(find.byType(AppInitialsCircle)).first.photoUrl;
    expect(shown(), isEmpty);
    // Lo que hace la cola al terminar de subir: el caballo trae la foto nueva.
    await tester.runAsync(
      () => (phone.database.update(phone.database.horseTable)..where((row) => row.id.equals('h1'))).write(
        const HorseTableCompanion(media: Value('[{"type":"image","filename":"app/k/horse/nueva.jpg"}]')),
      ),
    );
    await tester.pumpAndSettle();
    expect(shown(), contains('nueva.jpg'));
  });

  group('el botón del cronómetro, como en la 2.3.1 (Luis, 8-Dic)', () {
    test('un toque: trabajos si tiene, entrenar si no; doble toque: siempre entrenar', () {
      expect(trainTarget(hasWorkouts: true, doubleTap: false), TrainTarget.workouts);
      expect(trainTarget(hasWorkouts: false, doubleTap: false), TrainTarget.chronometer);
      expect(trainTarget(hasWorkouts: true, doubleTap: true), TrainTarget.chronometer);
      expect(trainTarget(hasWorkouts: false, doubleTap: true), TrainTarget.chronometer);
    });

    testWidgets('sin trabajos, un toque va a entrenar', (tester) async {
      await openHorses(tester);
      await tapAndWait(tester, shortcutIn('Luna Tormenta', l10n.horseTrain));
      expect(location(tester).path, '/home');
    });

    testWidgets('con trabajos, un toque va a sus trabajos; el doble toque, a entrenar', (tester) async {
      await openHorses(tester, extraOverrides: [horseHasWorkoutsProvider.overrideWith((ref, id) => true)]);
      await tapAndWait(tester, shortcutIn('Luna Tormenta', l10n.horseTrain));
      expect(location(tester).toString(), '/horses/h1?tab=workouts');
      expect(find.text(l10n.horseWorkoutsEmptyTitle), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(l10n.back).first);
      await tester.pumpAndSettle();
      final train = shortcutIn('Luna Tormenta', l10n.horseTrain);
      await tester.tap(train);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(train);
      await tester.pumpAndSettle();
      expect(location(tester).path, '/home');
    });

    testWidgets('sin permiso para entrenar, el botón no está (Guest y bloqueado)', (tester) async {
      await openHorses(tester);
      expect(shortcutIn('Sombra Negra', l10n.horseTrain), findsNothing);
      await reveal(tester, 'Plata Gris');
      expect(shortcutIn('Plata Gris', l10n.horseTrain), findsNothing);
    });
  });

  testWidgets('la estrella es un botón y confirma con el aviso corto; con red no sale «Por subir»', (tester) async {
    await openHorses(
      tester,
      prepare: (phone) => phone.api.on('PUT /horses/h2/me', [
        FakeReply(200, savedHorse(id: 'h2', accessId: 'a-h2', name: 'Rayo del Bajío', version: 2, isFavorite: false)),
      ]),
    );
    // Rayo del Bajío ya es favorito: la estrella lo quita.
    final star = find.descendant(of: card('Rayo del Bajío'), matching: find.byTooltip(l10n.horseFavoriteRemove));
    expect(star, findsOneWidget);
    await tester.tap(star);
    await tester.pumpAndSettle();
    expect(find.text(l10n.horseFavoriteRemoved), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    // Con red, lo que sube no deja marcas en la lista (Luis, 8-Dic).
    expect(find.text(l10n.horsePendingBadge), findsNothing);
    expect(find.textContaining(l10n.horsesPendingChip(1)), findsNothing);
  });

  testWidgets(
    'ordenar la lista en su hoja: nombre, registro y nacimiento; se dice a la vista y se recuerda (Luis, 8-Dic)',
    (tester) async {
      final phone = await openHorses(
        tester,
        horses: [
          horseChange(id: 'h1', name: 'Luna Tormenta', dob: '2021-05-01', registerDate: '2024-01-10T10:00:00.000Z'),
          horseChange(
            id: 'h2',
            name: 'Rayo del Bajío',
            isFavorite: true,
            dob: null,
            registerDate: '2026-06-01T10:00:00.000Z',
          ),
          horseChange(id: 'h3', name: 'Canela Fina', dob: '2024-02-02', registerDate: '2025-08-15T10:00:00.000Z'),
        ],
      );
      List<String> names() =>
          tester.widgetList<HorseCard>(find.byType(HorseCard)).map((card) => card.item.name).toList();
      Future<void> choose(String label) async {
        await tester.tap(find.byTooltip(l10n.horsesSort));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      // El de entrada es «Último trabajo» (9-Dic): sin trabajos empatan y manda el nombre, aunque Rayo sea favorito. No lleva la
      // línea del orden.
      expect(names(), ['Canela Fina', 'Luna Tormenta', 'Rayo del Bajío']);
      expect(find.textContaining('Orden:'), findsNothing);
      // Sin «Favoritos primero» en la hoja.
      await tester.tap(find.byTooltip(l10n.horsesSort));
      await tester.pumpAndSettle();
      expect(find.text('Favoritos primero'), findsNothing);
      await tester.tap(find.text(l10n.horseSortLast));
      await tester.pumpAndSettle();

      // Los más recientes primero, con la línea del orden.
      await choose(l10n.horseSortRegistered);
      expect(names(), ['Rayo del Bajío', 'Canela Fina', 'Luna Tormenta']);
      expect(find.text(l10n.horsesSortedBy(l10n.horseSortRegistered)), findsOneWidget);

      // Los más jóvenes primero; el que no tiene fecha, al final.
      await choose(l10n.horseSortBirth);
      expect(names(), ['Canela Fina', 'Luna Tormenta', 'Rayo del Bajío']);
      expect(phone.preferences.horseSort, 'birth');

      await choose(l10n.horseSortName);
      expect(names(), ['Canela Fina', 'Luna Tormenta', 'Rayo del Bajío']);
      expect(find.text(l10n.horsesSortedBy(l10n.horseSortName)), findsOneWidget);

      await choose(l10n.horseSortLast);
      expect(find.textContaining('Orden:'), findsNothing);
    },
  );

  testWidgets('el orden «Favoritos primero» que quedó guardado vuelve al de entrada, «Último trabajo»', (tester) async {
    expect(HorseSort.parse('smart'), HorseSort.lastWorkout);
    expect(HorseSort.parse(null), HorseSort.lastWorkout);
    expect(HorseSort.parse('name'), HorseSort.name);
    expect(HorseSort.parse('birth'), HorseSort.birth);
  });

  testWidgets('el formulario: la foto arriba como en el perfil y el sexo con su símbolo, como eAuction (Luis, 8-Dic)', (
    tester,
  ) async {
    await openHorses(tester, horses: const []);
    await tester.tap(find.text(l10n.horsesAdd));
    await tester.pumpAndSettle();
    expect(find.byType(AppInitialsCircle), findsOneWidget);
    await tester.enterText(
      find.descendant(of: find.widgetWithText(AppTextField, l10n.horseName), matching: find.byType(EditableText)),
      'Canela Fina',
    );
    await tester.pumpAndSettle();
    // Las iniciales siguen al nombre mientras se escribe.
    expect(find.descendant(of: find.byType(AppInitialsCircle), matching: find.text('CF')), findsOneWidget);
    await tester.tap(find.text(l10n.horseGender));
    await tester.pumpAndSettle();
    // Seis sexos en la hoja, cada uno con su símbolo, más el de la fila del formulario.
    expect(find.byType(HorseGenderIcon), findsNWidgets(HorseGender.values.length + 1));
    final names = tester.widgetList<AppMdiIcon>(find.byType(AppMdiIcon)).map((icon) => icon.name).toSet();
    expect(names, {'gender-male', 'gender-female', 'gender-male-female'});
    await tester.tap(find.text(l10n.genderGelding));
    await tester.pumpAndSettle();
    final row = tester.widget<HorseGenderIcon>(find.byType(HorseGenderIcon));
    expect(row.gender, HorseGender.gelding);
  });

  testWidgets('sin red: el alta se guarda en el teléfono, se ve «Por subir» y su pantalla lo explica', (tester) async {
    final phone = await openHorses(tester, horses: const []);
    expect(find.text(l10n.horsesEmptyTitle), findsOneWidget);
    phone.network.setInterface(false);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horsesAdd));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.widgetWithText(AppTextField, l10n.horseName), matching: find.byType(EditableText)),
      'Canela',
    );
    await tester.ensureVisible(find.text(l10n.horseSave));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horseSave));
    await tester.pumpAndSettle();
    expect(find.text(l10n.horseCreated('Canela')), findsOneWidget);
    expect(find.text('Canela'), findsOneWidget);
    expect(find.text(l10n.horsePendingBadge), findsOneWidget);
    expect(find.text(l10n.horsesPendingChip(1)), findsOneWidget);
    final rows = await phone.database.select(phone.database.outboxTable).get();
    expect(rows.single.entity, 'horse');
    expect(rows.single.state, OutboxState.pending);

    await tester.tap(find.text(l10n.horsesPendingChip(1)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pendingTitle), findsOneWidget);
    expect(find.textContaining(l10n.pendingNewHorse), findsOneWidget);
    expect(find.text(l10n.pendingWaiting), findsOneWidget);
  });

  testWidgets('cerrar sesión con caballos sin subir: intenta subirlos y, si no puede, avisa', (tester) async {
    final phone = await openHorses(tester);
    phone.network.setInterface(false);
    await tester.pumpAndSettle();
    // La estrella de Luna, sin red: queda en la cola.
    await reveal(tester, 'Luna Tormenta');
    await tester.tap(find.descendant(of: card('Luna Tormenta'), matching: find.byIcon(Icons.star_border_rounded)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navMore).last);
    await tester.pumpAndSettle();
    final signOut = find.text(l10n.signOut);
    await tester.scrollUntilVisible(signOut, AppSize.touch, scrollable: find.byType(Scrollable).last);
    // Lejos del aviso de «sin red» de abajo.
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    expect(find.text(l10n.signOutPendingTitle), findsOneWidget);
    // Lo intentó subir antes de preguntar.
    expect(phone.api.calls('PUT /horses/h1/me'), isNotEmpty);
  });

  testWidgets('«Por subir»: la cuarentena dice su motivo y se puede descartar', (tester) async {
    final phone = await openHorses(
      tester,
      prepare: (phone) => phone.api.on('PUT /horses/h2/me', [FakeReply.error(403, 'ACCESS_BLOCKED')]),
    );
    // La estrella de Rayo: el servidor la rechaza.
    await tester.tap(find.descendant(of: card('Rayo del Bajío'), matching: find.byIcon(Icons.star_rounded)));
    await tester.pumpAndSettle();
    expect(phone.api.calls('PUT /horses/h2/me'), hasLength(1));
    await tester.tap(find.text(l10n.horsesPendingChip(1)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.syncReasonBlocked), findsOneWidget);
    await tester.tap(find.text(l10n.pendingDiscard));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.pendingDiscard).last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.pendingEmpty), findsOneWidget);
  });

  testWidgets('al entrar a Calendario, Caballos o Trabajos pide los cambios de los demás, no más de una vez cada 30 s', (
    tester,
  ) async {
    var shift = Duration.zero;
    SyncController.now = () => DateTime.now().add(shift);
    addTearDown(() => SyncController.now = DateTime.now);
    final phone = await openHorses(tester);
    int pulls() => phone.api.calls('GET /sync/changes').length;
    final before = pulls();
    Future<void> tab(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    // Recién sincronizado: cambiar de pestaña seguido no pide nada.
    await tab(l10n.navCalendar);
    await tab(l10n.navHorses);
    expect(pulls(), before);
    // Pasados los 30 s, entrar a Calendario pide; volver enseguida a Caballos, no.
    shift += SyncController.minGapOnOpen + const Duration(seconds: 1);
    await tab(l10n.navCalendar);
    expect(pulls(), before + 1);
    await tab(l10n.navHorses);
    expect(pulls(), before + 1);
    // Ni Tendencias ni Más piden.
    shift += SyncController.minGapOnOpen + const Duration(seconds: 1);
    await tab(l10n.navTrends);
    await tab(l10n.navMore);
    expect(pulls(), before + 1);
    // Abrir Trabajos también pide.
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.workouts);
    await tester.pumpAndSettle();
    expect(pulls(), before + 2);
  });

  testWidgets('borrar para todos sin red: el mensaje de Mis dispositivos, sin borrar, y al volver la red carga solo', (
    tester,
  ) async {
    final phone = await openHorses(tester);
    final more = find.descendant(of: card('Luna Tormenta'), matching: find.byIcon(Icons.more_horiz_rounded));
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    phone.network
      ..server = false
      ..setInterface(false);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horseDeleteAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
    expect(find.text(l10n.stateOfflineBody), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
    // Sin saber cuánto se pierde, no se borra.
    await tester.tap(find.text(l10n.horseDeleteConfirm));
    await tester.pumpAndSettle();
    expect(phone.api.calls('DELETE /horses/h1'), isEmpty);
    phone.api.on('GET /horses/h1/impact', [
      const FakeReply(200, {'users': 3, 'workouts': 12}),
    ]);
    phone.network
      ..server = true
      ..setInterface(true);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text(l10n.stateOfflineTitle), findsNothing);
    expect(find.text(l10n.horseDeleteImpact(3, 12)), findsOneWidget);
  });

  testWidgets('borrar para todos: la hoja roja dice cuánto se pierde y el caballo se va', (tester) async {
    final phone = await openHorses(
      tester,
      prepare: (phone) {
        phone.api.on('GET /horses/h1/impact', [
          const FakeReply(200, {'users': 3, 'workouts': 12}),
        ]);
        phone.api.on('DELETE /horses/h1', [
          const FakeReply(200, {'deleted': true}),
        ]);
      },
    );
    final more = find.descendant(of: card('Luna Tormenta'), matching: find.byIcon(Icons.more_horiz_rounded));
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horseDeleteAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.horseDeleteImpact(3, 12)), findsOneWidget);
    await tester.tap(find.text(l10n.horseDeleteConfirm));
    await tester.pumpAndSettle();
    expect(phone.api.calls('DELETE /horses/h1'), hasLength(1));
    expect(find.text(l10n.horseDeleted('Luna Tormenta')), findsOneWidget);
    expect(card('Luna Tormenta'), findsNothing);
  });

  testWidgets('quitar de mi lista deslizando: se va ya y sube su baja', (tester) async {
    final phone = await openHorses(
      tester,
      prepare: (phone) => phone.api.on('DELETE /horses/h2/me', [
        const FakeReply(200, {'removed': true}),
      ]),
    );
    await tester.drag(card('Rayo del Bajío'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.horseRemoveConfirm));
    await tester.pumpAndSettle();
    expect(card('Rayo del Bajío'), findsNothing);
    expect(phone.api.calls('DELETE /horses/h2/me'), hasLength(1));
  });

  testWidgets('usuarios sin red: «Sin conexión» como en Mis dispositivos, nunca «Sin usuarios»', (tester) async {
    await openHorses(tester);
    await tester.ensureVisible(shortcutIn('Luna Tormenta', l10n.horseUsers));
    await tester.pumpAndSettle();
    await tester.tap(shortcutIn('Luna Tormenta', l10n.horseUsers));
    await tester.pumpAndSettle();
    expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
    expect(find.text(l10n.horseUsersEmpty), findsNothing);
  });

  testWidgets('usuarios con red: sin correos, con su acceso; cambiar es una sola llamada', (tester) async {
    final phone = await openHorses(
      tester,
      prepare: (phone) {
        phone.api.on('GET /horses/h1/users', [
          const FakeReply(200, {
            'users': [
              {'idUser': 'user-1', 'firstName': 'Luis', 'lastName': 'E.', 'accessType': 'Owner', 'isYou': true},
              {'idUser': 'u9', 'firstName': 'Mario', 'lastName': 'R.', 'accessType': 'Trainer', 'isYou': false},
            ],
          }),
        ]);
        phone.api.on('PUT /horses/h1/users/u9', [
          const FakeReply(200, {'idUser': 'u9', 'accessType': 'Guest'}),
        ]);
      },
    );
    await tester.ensureVisible(shortcutIn('Luna Tormenta', l10n.horseUsers));
    await tester.pumpAndSettle();
    await tester.tap(shortcutIn('Luna Tormenta', l10n.horseUsers));
    await tester.pumpAndSettle();
    expect(find.text(l10n.horseUsersYou), findsOneWidget);
    expect(find.text('Mario R.'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
    await tester.tap(find.text('Mario R.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.accessGuest).last);
    await tester.pumpAndSettle();
    expect(bodyOf(phone, 'PUT /horses/h1/users/u9'), {'accessType': 'Guest'});
    expect(find.text(l10n.horseUsersChanged), findsOneWidget);
  });

  testWidgets('recibir un enlace: vista previa y «Aceptar»; el caballo entra a la lista', (tester) async {
    final phone = await openHorses(
      tester,
      horses: const [],
      prepare: (phone) {
        phone.api.on('GET /share-links/tok123', [
          FakeReply(200, {
            'horse': horseJson(id: 'h7', name: 'Canela'),
            'accessType': 'Trainer',
            'sharedBy': {'firstName': 'Luis', 'lastName': 'E.'},
            'expiresAt': '2026-12-11T15:00:00.000Z',
            'expired': false,
            'myAccess': null,
            'outcome': 'new',
          }),
        ]);
        phone.api.on('POST /share-links/tok123/accept', [
          FakeReply(200, {
            'outcome': 'new',
            'horse': horseJson(id: 'h7', name: 'Canela'),
            'access': accessJson(id: 'a7', accessType: 'Trainer', isNew: true),
          }),
        ]);
      },
    );
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go('/h/tok123');
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareReceiveTitle), findsOneWidget);
    expect(find.text(l10n.shareReceiveAs(l10n.accessTrainer)), findsOneWidget);
    // Nada se agrega al abrir.
    expect(phone.api.calls('POST /share-links/tok123/accept'), isEmpty);
    await tester.tap(find.text(l10n.shareReceiveAccept));
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareAccepted('Canela')), findsOneWidget);
    expect(location(tester).path, '/horses/h7');
  });

  // Maqueta del aviso de subir de nivel (14-Dic): de qué nivel a cuál, y «Ver caballo» si no cambia nada.
  Future<TestPhone> receive(
    WidgetTester tester, {
    required String level,
    required String mine,
    required String outcome,
    List<Map<String, Object?>>? horses,
  }) async {
    final phone = await openHorses(
      tester,
      horses: horses,
      prepare: (phone) {
        phone.api.on('GET /share-links/tok123', [
          FakeReply(200, {
            'horse': horseJson(id: 'h3', name: 'Sombra Negra'),
            'accessType': level,
            'sharedBy': {'firstName': 'Luis', 'lastName': 'E.'},
            'expiresAt': '2026-12-11T15:00:00.000Z',
            'expired': false,
            'myAccess': mine,
            'outcome': outcome,
          }),
        ]);
        phone.api.on('POST /share-links/tok123/accept', [
          FakeReply(200, {
            'outcome': outcome,
            'horse': horseJson(id: 'h3', name: 'Sombra Negra'),
            'access': accessJson(id: 'a3', accessType: level),
          }),
        ]);
      },
    );
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go('/h/tok123');
    await tester.pumpAndSettle();
    return phone;
  }

  testWidgets('recibir un enlace que sube: dice de qué nivel a cuál, y al aceptar confirma el nuevo', (tester) async {
    final phone = await receive(tester, level: 'Trainer', mine: 'Guest', outcome: 'upgrade');
    expect(find.text(l10n.shareUpgradeNotice('Sombra Negra', l10n.accessGuest, l10n.accessTrainer)), findsOneWidget);
    final notice = find.byType(AppMessage);
    expect(find.descendant(of: notice, matching: find.byType(AccessBadge)), findsNWidgets(2));
    expect(find.text(l10n.shareViewHorse), findsNothing);
    await tester.tap(find.text(l10n.shareReceiveAccept));
    await tester.pumpAndSettle();
    expect(phone.api.calls('POST /share-links/tok123/accept'), hasLength(1));
    expect(find.text(l10n.shareUpgraded(l10n.accessTrainer, 'Sombra Negra')), findsOneWidget);
    expect(location(tester).path, '/horses/h3');
  });

  testWidgets('recibir un enlace que no cambia nada: dice mi nivel y «Ver caballo» abre la ficha sin aceptar', (tester) async {
    final phone = await receive(tester, level: 'Guest', mine: 'Trainer', outcome: 'same');
    expect(find.text(l10n.shareSameNotice('Sombra Negra', l10n.accessTrainer)), findsOneWidget);
    expect(find.byType(AccessBadge), findsNothing);
    expect(find.text(l10n.shareReceiveAccept), findsNothing);
    await tester.tap(find.text(l10n.shareViewHorse));
    await tester.pumpAndSettle();
    expect(phone.api.calls('POST /share-links/tok123/accept'), isEmpty);
    expect(location(tester).path, '/horses/h3');
  });

  testWidgets('«Ver caballo» con el caballo aún sin llegar al teléfono: lo trae del servidor y abre su ficha', (tester) async {
    final phone = await receive(tester, level: 'Guest', mine: 'Trainer', outcome: 'same', horses: const []);
    await tester.tap(find.text(l10n.shareViewHorse));
    await tester.pumpAndSettle();
    expect(phone.api.calls('POST /share-links/tok123/accept'), hasLength(1));
    expect(location(tester).path, '/horses/h3');
    expect(find.text(l10n.horseGone), findsNothing);
  });

  testWidgets('buscar en local y filtrar por favoritos; la X solo limpia el texto', (tester) async {
    await openHorses(tester);
    await tester.enterText(find.byType(TextField).first, 'gran viento');
    await tester.pumpAndSettle();
    // Los tres que se ven tienen el mismo padre en las pruebas; del bloqueado solo llega el nombre.
    expect(find.byType(HorseCard), findsNWidgets(3));
    await tester.enterText(find.byType(TextField).first, 'rayo');
    await tester.pumpAndSettle();
    expect(find.byType(HorseCard), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(HorseCard), findsAtLeastNWidgets(3));
    await tester.tap(find.text(l10n.horsesFilterFavorites(1)));
    await tester.pumpAndSettle();
    expect(find.byType(HorseCard), findsOneWidget);
  });
}
