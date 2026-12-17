import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/features/help/help_models.dart';
import 'package:eworkout/features/help/help_viewer.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../support/app_harness.dart';
import '../../support/fake_video.dart';
import '../../support/fakes.dart';

// La ayuda «?» (api_v2/06-AYUDA; maqueta de la ayuda, entrega 1, aprobada el 9-Dic): cada pantalla abre su video por `id`,
// el video arranca solo, al terminar ofrece el siguiente, el índice «Todas», y la lista guardada para abrirla sin red.
void main() {
  final l10n = AppLocalizationsEs();
  const base = 'https://videos.example.invalid/help';
  late FakeVideoPlatform video;

  setUp(() => video = FakeVideoPlatform()..let((it) => VideoPlayerPlatform.instance = it));

  Map<String, Object?> row(int id, int position, String file, String titleEs) => {
    'id': id,
    'position': position,
    'titleEs': titleEs,
    'titleEn': titleEs,
    'descriptionEs': '',
    'descriptionEn': '',
    'fileEs': '${file}_es.mp4',
    'fileEn': '${file}_en.mp4',
  };

  // Las de producción, en su orden (con la fila 12 ya fuera, como la manda el API), con la 16 y la 17 del 16-Dic.
  final help = {
    'videoBaseUrl': base,
    'help': [
      row(2, 0, '2_singup', 'Regístrate / Crea una cuenta'),
      row(0, 1, '0_singin', 'Inicia sesion'),
      row(1, 2, '1_resetpassword', 'Recuperar la contraseña'),
      row(3, 3, '3_chronometer_menu', 'Menús del Cronómetro'),
      row(4, 4, '4_chronometer_functions', 'Funciones del Cronómetro'),
      row(5, 5, '5_chronometer_live', 'Transmisión en Vivo del Cronómetro'),
      row(6, 6, '6_workout_list', 'Listado de Trabajo'),
      row(7, 7, '7_workout_carrousel_menu', 'Menús del Carrusel de Trabajo'),
      row(8, 8, '8_workout_carrousel_functions', 'Funciones del Carrusel de Trabajo'),
      row(9, 9, '9_workout_carrousel_others', 'Compartir Trabajos del Carrusel'),
      row(10, 10, '10_horse_list', 'Administrador de Caballos'),
      row(11, 11, '11_horse_function', 'Funciones para Caballos'),
      row(13, 13, '13_calendar', 'Calendario'),
      row(14, 14, '14_profile', 'Perfil'),
      row(15, 15, '15_settings', 'Ajustes'),
      row(16, 16, '16_trends', 'Tendencias'),
      row(17, 17, '17_horse_share', 'Compartir y Recibir Caballos'),
    ],
  };

  Future<TestPhone> openLoginHelp(WidgetTester tester, {List<FakeReply>? replies, String? saved}) async {
    final phone = TestPhone();
    phone.api.on('GET /help', replies ?? [FakeReply(200, help)]);
    await phone.pump(tester, initialLocation: AppRoutes.login, preferenceValues: {'ew2_help': ?saved});
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.help_outline_rounded));
    await tester.pumpAndSettle();
    return phone;
  }

  test('cada pantalla tiene su video en la lista de producción', () {
    final list = HelpList.fromJson(help)!;
    for (final topic in HelpTopic.values) {
      expect(list.items[list.indexOf(topic)].id, topic.idHelp, reason: topic.name);
    }
    // Los trabajos abren el carrusel (7); el en vivo, el suyo (5), y Tendencias, el 16 (Luis, 16-Dic).
    expect(HelpTopic.workouts.idHelp, 7);
    expect(HelpTopic.live.idHelp, 5);
    expect(HelpTopic.trends.idHelp, 16);
    expect(list.videoUrl(list.items[1], 'es'), '$base/0_singin_es.mp4');
    expect(list.videoUrl(list.items[1], 'en'), '$base/0_singin_en.mp4');
  });

  testWidgets('el «?» del login abre «Inicia sesión», no el siguiente, y arranca solo', (tester) async {
    final phone = await openLoginHelp(tester);
    expect(find.byType(HelpViewer), findsOneWidget);
    expect(find.text('Inicia sesion'), findsOneWidget);
    expect(find.text(l10n.helpCount(2, 17)), findsOneWidget);
    expect(video.calls, contains('create $base/0_singin_es.mp4'));
    expect(video.calls.where((call) => call.startsWith('play')), hasLength(1));
    // Se guardó para abrirla sin red.
    expect(jsonDecode(phone.preferences.helpJson!)['help'], hasLength(17));
    expect(tester.takeException(), isNull);
  });

  testWidgets('al terminar ofrece el siguiente; «Siguiente» lo abre y arranca', (tester) async {
    await openLoginHelp(tester);
    video.complete('$base/0_singin_es.mp4');
    await tester.pumpAndSettle();
    expect(find.text(l10n.helpReplay), findsOneWidget);
    expect(find.text('Recuperar la contraseña'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, l10n.helpNext).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.helpCount(3, 17)), findsOneWidget);
    expect(find.text(l10n.helpReplay), findsNothing);
    expect(video.calls, contains('create $base/1_resetpassword_es.mp4'));
    expect(video.calls.where((call) => call.startsWith('play')), hasLength(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('«Todas» abre el índice con la que estás viendo y salta a otra', (tester) async {
    await openLoginHelp(tester);
    await tester.tap(find.widgetWithText(AppButton, l10n.helpAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.helpIndexTitle), findsOneWidget);
    expect(find.text(l10n.helpWatching), findsOneWidget);
    await tester.tap(find.text('Calendario'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.helpCount(13, 17)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin señal, con la lista guardada, se abre igual', (tester) async {
    await openLoginHelp(tester, replies: const [], saved: jsonEncode(help));
    expect(find.text('Inicia sesion'), findsOneWidget);
    expect(find.text(l10n.helpListFailed), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la primera vez sin señal: el aviso y «Reintentar», que la trae', (tester) async {
    final phone = await openLoginHelp(tester, replies: const []);
    expect(find.text(l10n.helpListFailed), findsOneWidget);
    phone.api.on('GET /help', [FakeReply(200, help)]);
    await tester.tap(find.widgetWithText(AppButton, l10n.retry));
    await tester.pumpAndSettle();
    expect(find.text('Inicia sesion'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el video que no carga pide internet', (tester) async {
    video.failing.add('$base/0_singin_es.mp4');
    await openLoginHelp(tester);
    expect(find.text(l10n.helpNeedsInternet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

extension<T> on T {
  T let(void Function(T it) action) {
    action(this);
    return this;
  }
}
