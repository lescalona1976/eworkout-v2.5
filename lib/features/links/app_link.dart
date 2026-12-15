import '../../app/config.dart';
import '../../app/router.dart';

// Un enlace del dominio de la app, ya reconocido (360_ENLACE_CABALLO_20261214; como eAuction 2.0, decisión 44). Lo que no es del
// dominio, o no es https, no llega por aquí.
sealed class AppLink {
  const AppLink(this.uri);

  final Uri uri;

  // `/v2/h/<código>` (compartir un caballo, 03-CABALLOS 4.10) y `/api/horse/share?ref=<id>` (el viejo de la 2.3.1, 4.12) van a
  // «Aceptar»; `/v2/w/<código>` (compartir un trabajo, 04-TRABAJOS 4.7b), a «Te compartieron un trabajo». Cualquier otra ruta
  // del dominio, al navegador de la app: el AASA de la 2.3.1 también entrega `/api/workout/share`, cuya página sigue en el API 1
  // (decisión 3 del 14-Dic).
  static AppLink? parse(Uri uri) {
    if (uri.scheme != 'https' || uri.host != AppConfig.linkHost) return null;
    final path = uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
    if (path.length == 3 && path[0] == 'v2' && path[1] == 'h' && _shareToken.hasMatch(path[2])) {
      return HorseShareLink(uri, path[2]);
    }
    if (path.length == 3 && path[0] == 'v2' && path[1] == 'w' && _shareToken.hasMatch(path[2])) {
      return WorkoutShareLink(uri, path[2]);
    }
    final ref = uri.queryParameters['ref'] ?? '';
    if (path.length == 3 && path[0] == 'api' && path[1] == 'horse' && path[2] == 'share' && _legacyRef.hasMatch(ref)) {
      return LegacyHorseShareLink(uri, ref);
    }
    return WebLink(uri);
  }

  // El código del API (`tokenParamsSchema`: 22 caracteres base64url) y el id de la 2.3.1 (`legacyParamsSchema`: un UUID).
  static final _shareToken = RegExp(r'^[A-Za-z0-9_-]{22}$');
  static final _legacyRef = RegExp(r'^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$');
}

// Compartir un caballo: la pantalla «Aceptar» (`ShareReceiveScreen`).
class HorseShareLink extends AppLink {
  const HorseShareLink(super.uri, this.token);

  final String token;

  String get route => '${AppRoutes.shareLinkPrefix}$token';
}

// Compartir un trabajo: «Te compartieron un trabajo» (`WorkoutReceiveScreen`), o el trabajo directo si ya lo veo.
class WorkoutShareLink extends AppLink {
  const WorkoutShareLink(super.uri, this.code);

  final String code;

  String get route => '${AppRoutes.workoutShareLinkPrefix}$code';
}

// El enlace de caballo de la 2.3.1: la misma pantalla, con las reglas de 4.12.
class LegacyHorseShareLink extends AppLink {
  const LegacyHorseShareLink(super.uri, this.ref);

  final String ref;

  String get route => Uri(path: AppRoutes.legacyShareLink, queryParameters: {'ref': ref}).toString();
}

// Otra página del dominio (la portada, las legales, un trabajo de la 2.3.1): en el navegador de la app.
class WebLink extends AppLink {
  const WebLink(super.uri);
}
