import 'dart:async';
import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/design/widgets/app_dialog.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/design/widgets/app_sheet.dart';
import 'package:eworkout/features/auth/auth_models.dart';
import 'package:eworkout/features/auth/screens/device_limit_sheet.dart';
import 'package:eworkout/features/calendar/schedule_sheet.dart';
import 'package:eworkout/features/chronometer/widgets/chrono_note_sheets.dart';
import 'package:eworkout/features/chronometer/widgets/chrono_sheets.dart';
import 'package:eworkout/features/help/help_viewer.dart';
import 'package:eworkout/features/horses/horse_actions.dart';
import 'package:eworkout/features/horses/horses_providers.dart';
import 'package:eworkout/features/live/live_widgets.dart';
import 'package:eworkout/features/more/more_actions.dart';
import 'package:eworkout/features/photos/photo_actions.dart';
import 'package:eworkout/features/trends/trends_widgets.dart';
import 'package:eworkout/features/workouts/widgets/workout_sheets.dart';
import 'package:eworkout/features/workouts/workout_files.dart';
import 'package:eworkout/features/workouts/workouts_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/app_harness.dart';
import '../support/fake_video.dart';
import '../support/fakes.dart';
import '../support/horses_fixtures.dart';
import '../support/text_problems.dart';
import '../support/workouts_fixtures.dart';

// La letra grande del teléfono en las hojas, el acceso, la ayuda y el menú ☰ (Luis, 13-Dic): en un teléfono chico (360 × 640), con la
// letra normal, al 130 % y al doble, nada se desborda, se corta ni se parte, y con la grande ningún botón achica su texto.
void main() {
  const scales = [1.0, 1.3, 2.0];

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 3)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void smallPhone(WidgetTester tester, double scale) {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
  }

  for (final language in ['es', 'en']) {
    for (final scale in scales) {
      final name = 'en $language, letra × $scale';

      void check(WidgetTester tester, Finder within, String where) {
        expect(tester.takeException(), isNull, reason: where);
        expect(
          textProblems(tester, within, shrunk: scale > 1, allowed: (text) => text.contains('@')),
          isEmpty,
          reason: where,
        );
      }

      testWidgets('el acceso y la ayuda, $name', (tester) async {
        final video = FakeVideoPlatform();
        VideoPlayerPlatform.instance = video;
        const base = 'https://videos.example.invalid/help';
        Map<String, Object?> help(int id, int position, String es, String en) => {
          'id': id,
          'position': position,
          'titleEs': es,
          'titleEn': en,
          'descriptionEs': '',
          'descriptionEn': '',
          'fileEs': '$id.mp4',
          'fileEn': '$id.mp4',
        };
        final phone = TestPhone();
        phone.api.on('GET /help', [
          FakeReply(200, {
            'videoBaseUrl': base,
            'help': [
              help(0, 0, 'Inicia sesion', 'Sign in'),
              help(7, 1, 'Menús del Carrusel de Trabajo', 'Workout Carousel Menus'),
              help(4, 2, 'Funciones del Cronómetro', 'Chronometer Functions'),
            ],
          }),
        ]);
        await phone.pump(tester, initialLocation: AppRoutes.login, preferenceValues: {'ew2_language': language});
        await settle(tester);
        smallPhone(tester, scale);
        final app = find.byType(MaterialApp).first;
        final screen = find.byType(Scaffold);
        for (final (route, extra) in [
          (AppRoutes.login, null),
          (AppRoutes.register, null),
          (AppRoutes.forgotPassword, null),
          (AppRoutes.verifyEmail, const PendingVerification(email: 'entrenador.principal@cuadra-ejemplo.com')),
          (AppRoutes.welcome, null),
        ]) {
          GoRouter.of(tester.element(screen.last)).go(route, extra: extra);
          await settle(tester);
          check(tester, app, route);
          // Los avisos de los campos vacíos.
          if (route == AppRoutes.login || route == AppRoutes.register) {
            final button = find.byType(AppButton).last;
            await tester.ensureVisible(button);
            await tester.tap(button);
            await settle(tester);
            check(tester, app, '$route, con sus avisos');
          }
        }

        GoRouter.of(tester.element(screen.last)).go(AppRoutes.login);
        await settle(tester);
        await tester.tap(find.byIcon(Icons.help_outline_rounded));
        await settle(tester);
        expect(find.byType(HelpViewer), findsOneWidget);
        check(tester, app, 'la ayuda');
        video.complete('$base/0.mp4');
        await settle(tester);
        check(tester, app, 'la ayuda, al terminar');
        await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await settle(tester);
        check(tester, app, 'el índice de la ayuda');
        await tester.tap(find.byIcon(Icons.movie_outlined).first);
        await settle(tester);
        check(tester, app, 'la ayuda, con un título largo');
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('las hojas y el menú ☰, $name', (tester) async {
        final phone = TestPhone(
          secure: {
            SecureStore.refreshTokenKey: 'refresh-token-0123456789',
            SecureStore.userKey: jsonEncode(authResultJson()['user']),
          },
        );
        phone.api
          ..on('POST /auth/refresh', [FakeReply(200, authResultJson())])
          ..on('GET /sync/changes', [
            FakeReply(
              200,
              changesPage([
                horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Owner'),
                horseChange(id: 'h2', name: 'Emperador Constantino', accessType: 'Owner'),
                workoutChange(id: 'w1', idHorse: 'h1'),
                workoutChange(id: 'w2', idHorse: 'h2'),
              ]),
            ),
          ]);
        await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, 'ew2_language': language});
        await tester.pump(AppDuration.splashMinimum);
        await settle(tester);
        GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.horses);
        await settle(tester);
        smallPhone(tester, scale);
        await settle(tester);

        final context = tester.element(find.byType(Scaffold).last);
        final container = ProviderScope.containerOf(context);
        final ref = find.byWidgetPredicate((widget) => widget is ConsumerStatefulWidget).evaluate().first as WidgetRef;
        final keep = container.listen(workoutsProvider, (_, _) {});
        await settle(tester);
        final horse = container.read(horsesProvider).value!.first;
        final workouts = container.read(workoutsProvider).value!;
        final workout = workouts.first;

        final sheets = <String, Future<Object?> Function()>{
          'agendar': () => showScheduleSheet(context, horses: const ['h1', 'h2']),
          'filtrar': () => showWorkoutFilterSheet(context),
          'compartir el trabajo': () => showWorkoutShareSheet(context, workout),
          'cambiar caballo': () => showAssignHorseSheet(context, workout),
          'sesión': () => showSessionSheet(context, workout, workouts),
          'color': () => showWorkoutColorSheet(context, current: null),
          'comentario': () => showCommentSheet(context, ref, workout, null),
          'eliminar trabajo': () => showDeleteWorkoutSheet(context, ref, workout),
          'agregar a la galería': () => showAddToGallerySheet(
            context,
            subtitle: 'Luna Tormenta',
            onVoiceNote: (_, _, {required reachedLimit}) {},
          ),
          'cambiar clave': () => showChangePasswordSheet(context),
          'borrar la cuenta': () => showDeleteAccountSheet(context),
          'más del caballo': () => showHorseMoreSheet(context, ref, horse),
          'quitar de la lista': () => confirmRemoveFromList(context, ref, horse),
          'borrar para todos': () => showDeleteForAllSheet(context, ref, horse),
          'compartir el caballo': () => showShareSheet(context, horse),
          'caballos del trabajo': () => showChronoHorsesSheet(context, selected: const ['h1']),
          'distancia': () => showChronoDistanceSheet(context, laps: 3, expected: 5),
          'comentario del cronómetro': () => showChronoCommentSheet(context, subtitle: 'Luna Tormenta'),
          'qué cuenta': () => showTrendWhy(context),
          'foto': () => showPhotoSheet(context, title: 'Luna Tormenta', message: '', hasPhoto: true),
          'nadie más la ve': () => showLiveNoAudience(context, shareable: horse),
          'transmitir sin caballo': () => showLiveNoHorse(context),
          'límite de teléfonos': () => showDeviceLimitSheet(
            context,
            limit: const DeviceLimit(
              devices: [
                SessionDevice(
                  deviceId: 'd1',
                  platform: 'android',
                  deviceBrand: 'Samsung',
                  deviceModel: 'Galaxy S24 Ultra',
                  city: 'San José',
                  country: 'Costa Rica',
                  lastSeenAt: '2026-12-12 18:40:00',
                ),
              ],
            ),
            email: 'a@example.invalid',
            password: '-',
          ),
          'diálogo': () => showAppDialog(
            context: context,
            title: 'Luna Tormenta',
            message: List.filled(30, 'Luna Tormenta').join(' '),
            primaryLabel: 'Luna',
            primaryIcon: Icons.check_rounded,
            secondaryLabel: 'Tormenta',
          ),
        };
        for (final MapEntry(key: where, value: open) in sheets.entries) {
          unawaited(open());
          await settle(tester);
          final sheet = where == 'diálogo' ? find.byType(Dialog) : find.byType(AppSheetBody);
          expect(sheet, findsOneWidget, reason: where);
          check(tester, sheet, where);
          // La hoja «¿Cuándo?», desde «Agendar».
          if (where == 'agendar') {
            await tester.ensureVisible(find.byIcon(Icons.schedule_rounded).first);
            await settle(tester);
            await tester.tap(find.byIcon(Icons.schedule_rounded).first);
            await settle(tester);
            check(tester, find.byType(AppSheetBody).last, '¿cuándo?');
            Navigator.of(tester.element(find.byType(AppSheetBody).last)).pop();
            await settle(tester);
          }
          Navigator.of(tester.element(sheet)).pop();
          await settle(tester);
          expect(sheet, findsNothing, reason: where);
        }

        GoRouter.of(context).go(AppRoutes.home);
        await settle(tester);
        await tester.tap(find.byType(AppMenuButton).first);
        await settle(tester);
        check(tester, find.byType(Drawer), 'el menú ☰');
        keep.close();
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
