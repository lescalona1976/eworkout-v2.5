import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/profile_photo.dart';
import 'horse_models.dart';

// El API 2.0 de Caballos (`api_v2/03-CABALLOS.md`). Lo que sube la cola (`PUT /horses/:id`, `/me`) lo llama la sincronía; lo
// demás pide red y nunca va a la cola: usuarios, enlaces y borrar para todos (360, § 5).

// Un usuario del caballo (4.7). Sin correo.
class HorseUser {
  const HorseUser({
    required this.idUser,
    required this.firstName,
    required this.lastName,
    required this.photoUrl,
    required this.level,
    required this.firstAccessAt,
    required this.isYou,
  });

  factory HorseUser.fromJson(Map<String, dynamic> json) => HorseUser(
    idUser: '${json['idUser'] ?? ''}',
    firstName: '${json['firstName'] ?? ''}'.trim(),
    lastName: '${json['lastName'] ?? ''}'.trim(),
    photoUrl: profilePhotoUrl(json['profileMedia']),
    level: AccessLevel.parse(json['accessType'] as String?),
    firstAccessAt: DateTime.tryParse('${json['firstAccessAt'] ?? ''}'),
    isYou: json['isYou'] == true,
  );

  final String idUser;
  final String firstName;
  final String lastName;
  final String photoUrl;
  final AccessLevel level;
  final DateTime? firstAccessAt;
  final bool isYou;

  HorseUser withLevel(AccessLevel next) => HorseUser(
    idUser: idUser,
    firstName: firstName,
    lastName: lastName,
    photoUrl: photoUrl,
    level: next,
    firstAccessAt: firstAccessAt,
    isYou: isYou,
  );
}

// El enlace recién generado (4.10).
class ShareLink {
  const ShareLink({required this.url, required this.level, required this.expiresAt});

  final String url;
  final AccessLevel level;
  final DateTime? expiresAt;
}

// Lo que se ve antes de «Aceptar» (4.11 y 4.12).
class SharePreview {
  const SharePreview({
    required this.horse,
    required this.level,
    required this.sharedBy,
    required this.expiresAt,
    required this.outcome,
    this.myAccess,
  });

  factory SharePreview.fromJson(Map<String, dynamic> json) {
    final by = json['sharedBy'] is Map ? Map<String, dynamic>.from(json['sharedBy'] as Map) : const <String, dynamic>{};
    return SharePreview(
      horse: json['horse'] is Map ? Map<String, dynamic>.from(json['horse'] as Map) : const {},
      level: AccessLevel.parse(json['accessType'] as String?),
      sharedBy: '${by['firstName'] ?? ''} ${by['lastName'] ?? ''}'.trim(),
      expiresAt: DateTime.tryParse('${json['expiresAt'] ?? ''}'),
      outcome: '${json['outcome'] ?? 'new'}',
      myAccess: json['myAccess'] is String ? AccessLevel.parse(json['myAccess'] as String) : null,
    );
  }

  final Map<String, dynamic> horse;
  final AccessLevel level;
  final String sharedBy;
  final DateTime? expiresAt;
  // new, upgrade, same, blocked o expired.
  final String outcome;
  // Mi nivel de hoy en el caballo, o null si no lo tengo: para decir de cuál a cuál subo (maqueta del 14-Dic).
  final AccessLevel? myAccess;

  String get horseName => '${horse['name'] ?? ''}';
}

class HorsesApi {
  HorsesApi(this._api);

  final ApiClient _api;

  // La sincronía.
  Future<Map<String, dynamic>> saveHorse(String id, Map<String, Object?> body) => _api.put('/horses/$id', body: body);

  Future<Map<String, dynamic>> saveMine(String id, Map<String, Object?> body) => _api.put('/horses/$id/me', body: body);

  Future<Map<String, dynamic>> removeMine(String id) => _api.delete('/horses/$id/me');

  // En línea.
  Future<({int users, int workouts})> impact(String id) async {
    final json = await _api.get('/horses/$id/impact');
    return (users: (json['users'] as num?)?.toInt() ?? 0, workouts: (json['workouts'] as num?)?.toInt() ?? 0);
  }

  Future<void> deleteForAll(String id) => _api.delete('/horses/$id');

  Future<List<HorseUser>> users(String id) async {
    final json = await _api.get('/horses/$id/users');
    return (json['users'] as List? ?? const [])
        .whereType<Map>()
        .map((user) => HorseUser.fromJson(Map<String, dynamic>.from(user)))
        .toList();
  }

  Future<HorseUser> setUserAccess(String id, String idUser, AccessLevel level) async {
    final json = await _api.put('/horses/$id/users/$idUser', body: {'accessType': level.code});
    return HorseUser.fromJson(json['user'] is Map ? Map<String, dynamic>.from(json['user'] as Map) : json);
  }

  Future<void> removeUser(String id, String idUser) => _api.delete('/horses/$id/users/$idUser');

  Future<ShareLink> createShareLink(String id, AccessLevel level) async {
    final json = await _api.post('/horses/$id/share-links', body: {'accessType': level.code});
    return ShareLink(
      url: '${json['url'] ?? ''}',
      level: AccessLevel.parse(json['accessType'] as String?),
      expiresAt: DateTime.tryParse('${json['expiresAt'] ?? ''}'),
    );
  }

  // Los enlaces nuevos (`/h/<código>`) y los viejos de la 2.3.1 (`?ref=`).
  static String _sharePath(ShareToken token) =>
      token.legacy ? '/share-links/legacy/${token.value}' : '/share-links/${token.value}';

  Future<SharePreview> previewShare(ShareToken token) async => SharePreview.fromJson(await _api.get(_sharePath(token)));

  // Devuelve `{outcome, horse, access}`.
  Future<Map<String, dynamic>> acceptShare(ShareToken token) => _api.post('${_sharePath(token)}/accept');
}

// El código de un enlace recibido.
class ShareToken {
  const ShareToken(this.value, {this.legacy = false});

  final String value;
  final bool legacy;

  @override
  bool operator ==(Object other) => other is ShareToken && other.value == value && other.legacy == legacy;

  @override
  int get hashCode => Object.hash(value, legacy);
}

final horsesApiProvider = Provider<HorsesApi>((ref) => HorsesApi(ref.watch(apiClientProvider)));
