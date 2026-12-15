import 'package:eworkout/features/links/app_link.dart';
import 'package:flutter_test/flutter_test.dart';

// Qué hace la app con cada enlace del dominio (360_ENLACE_CABALLO_20261214).
void main() {
  const host = 'https://api.echronometer.gelfensteinfarm.com';
  const token = 'hEI4-ONRpCrxEdOySY4ANg';
  const ref = '3f2b8c1e-8a4b-4c1e-9d2f-0a1b2c3d4e5f';

  AppLink? parse(String url) => AppLink.parse(Uri.parse(url));

  test('compartir un caballo: el enlace de la 2.5 va a «Aceptar» con su código', () {
    final link = parse('$host/v2/h/$token');
    expect(link, isA<HorseShareLink>());
    expect((link! as HorseShareLink).route, '/h/$token');
  });

  test('el enlace de caballo de la 2.3.1 va a la misma pantalla, con su id', () {
    final link = parse('$host/api/horse/share?ref=$ref');
    expect(link, isA<LegacyHorseShareLink>());
    expect((link! as LegacyHorseShareLink).route, '/api/horse/share?ref=$ref');
  });

  test('un trabajo de la 2.5 va a «Te compartieron un trabajo», con su ruta (4.7b)', () {
    final link = parse('$host/v2/w/$token');
    expect(link, isA<WorkoutShareLink>());
    expect((link! as WorkoutShareLink).route, '/w/$token');
    expect(parse('$host/v2/w/corto'), isA<WebLink>());
  });

  test('el trabajo de la 2.3.1, otra página o un código mal formado van al navegador de la app', () {
    expect(parse('$host/api/workout/share?ref=$ref'), isA<WebLink>());
    expect(parse('$host/v2/privacypolicy'), isA<WebLink>());
    expect(parse('$host/v2/h/corto'), isA<WebLink>());
    expect(parse("$host/api/horse/share?ref=x'OR'1"), isA<WebLink>());
  });

  test('lo que no es del dominio, o no es https, no se reconoce', () {
    expect(parse('https://otro.example/v2/h/$token'), isNull);
    expect(parse('http://api.echronometer.gelfensteinfarm.com/v2/h/$token'), isNull);
    expect(parse('https://eworkoutspace.sfo3.digitaloceanspaces.com/horses/a.jpg'), isNull);
  });
}
