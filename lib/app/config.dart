// Configuración fija de la app: a dónde habla y qué versión declara.
abstract final class AppConfig {
  // El API 2.0 en el droplet (doc 01, 7-Dic: `api.echronometer.gelfensteinfarm.com/v2/`, junto al API 1). Todavía no existe:
  // el 7-Dic `/v2/health` responde 404. Se puede cambiar al compilar con --dart-define=API_BASE_URL=..., por ejemplo para
  // apuntar al API local de la Mac.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.echronometer.gelfensteinfarm.com/v2',
  );

  // El API exige `nombre+build`, como en eAuction 2.0. El pubspec lleva la misma versión, para que `fvm flutter run` la respete;
  // `test/app/app_version_test.dart` vigila que sean iguales. El build 250 es mayor que el 152 de la 2.3.1 (doc 01).
  static const appVersion = '2.5.0+250';

  // Conectividad, como eAuction (360_CONECTIVIDAD_20261110.md): la consulta a `/health` es corta, y mientras no haya conexión
  // se vuelve a preguntar cada 10 s.
  static const healthTimeout = Duration(seconds: 5);
  static const networkRecheck = Duration(seconds: 10);
}
