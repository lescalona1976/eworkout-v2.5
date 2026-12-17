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

  // «2.5.0+250» se lee «2.5.0 (250)»: en Acerca de y al pie del menú lateral.
  static String get versionLabel {
    final parts = appVersion.split('+');
    return parts.length == 2 ? '${parts[0]} (${parts[1]})' : appVersion;
  }

  // Los 7 videos de la bienvenida de la 2.5, en español e inglés, sin audio (Luis, 16-Dic). Van en `videos_v25`, una carpeta
  // aparte: la 2.3.1 de las tiendas sigue con los suyos en `videos`. Hoy los sirve el API 1; al apagarlo hay que mudarlos. Son
  // verticales de 1080 × 1920.
  static const onboardingVideoBase = 'https://api.echronometer.gelfensteinfarm.com/assets/onboarding/videos_v25';
  static const onboardingVideoCount = 7;
  static const onboardingVideoAspectRatio = 9 / 16;

  static String onboardingVideoUrl(int index, String languageCode) =>
      '$onboardingVideoBase/${index}_onboarding_${languageCode == 'es' ? 'es' : 'en'}.mp4';

  // El bucket público de los archivos de la 2.3.1 (fotos de perfil, de caballos y de trabajos), en DigitalOcean Spaces. La 2.3.1
  // arma la dirección así (`mdl_media.dart`, `_buildMediaUrl`); la 2.5 lee las mismas fotos (02-MAS, decisión 1, Luis 8-Dic).
  static const mediaBaseUrl = 'https://eworkoutspace.sfo3.digitaloceanspaces.com';

  // Los términos y la privacidad nuevos, los que sirve el API 2.0 (doc 01, 8-Dic; api_v2/05-PAGINAS.md): los del mismo API con
  // el que habla la app. En producción, `…/v2/termsandconditions`; contra el API de la Mac, los de la Mac. Antes abría los de la
  // 2.3.1 en el API 1, y Luis veía los viejos (9-Dic, en el iPhone).
  static const termsUrl = '$apiBaseUrl/termsandconditions';
  static const privacyUrl = '$apiBaseUrl/privacypolicy';

  // Las fichas de las tiendas, para la actualización obligatoria (las canónicas de la 2.3.1, confirmadas con Apple el 7-Dic).
  static const appStoreUrl = 'https://apps.apple.com/app/id6444242846';
  static const playStoreUrl = 'https://play.google.com/store/apps/details?id=com.stelliscorp.eworkout';

  // Conectividad, como eAuction (360_CONECTIVIDAD_20261110.md): la consulta a `/health` es corta, y mientras no haya conexión
  // se vuelve a preguntar cada 10 s.
  static const healthTimeout = Duration(seconds: 5);
  static const networkRecheck = Duration(seconds: 10);

  // El dominio de los enlaces que abre la app (360_ENLACE_CABALLO_20261214): el de los que genera el API 2.0 en producción y el
  // de los viejos de la 2.3.1. Fijo: un enlace que llega de afuera nunca es el de la Mac.
  static const linkHost = 'api.echronometer.gelfensteinfarm.com';
  // Cuánto espera un enlace recibido sin sesión: lo que dura un enlace de caballo (03-CABALLOS, 4.10), como eAuction.
  static const pendingLinkTtl = Duration(hours: 72);
}
