import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import 'push_service.dart';

// La bandeja (tramo 3c; 360_BANDEJA_20261211; contrato en docs/api_v2/08-AVISOS.md), la de eAuction 2.0
// (`notifications_api.dart`): solo en línea, de 50 en 50, leer, leer todas, archivar y recuperar. El usuario sale del token.

/// Los tipos que devuelve el API: los de trabajos, como el push, y `general` para lo del panel y lo desconocido.
abstract final class NotificationType {
  static const executed = PushType.executed;
  static const scheduled = PushType.scheduled;
  static const general = 'general';
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.photoUrl,
    required this.data,
    required this.sentAt,
    required this.read,
    required this.archived,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
    id: '${json['id'] ?? ''}',
    type: '${json['type'] ?? NotificationType.general}',
    title: '${json['title'] ?? ''}',
    body: '${json['body'] ?? ''}',
    photoUrl: json['photoUrl'] is String ? json['photoUrl'] as String : null,
    data: json['data'] is Map ? Map<String, Object?>.from(json['data'] as Map) : const {},
    sentAt: DateTime.tryParse('${json['sentAt'] ?? ''}'),
    read: json['read'] == true,
    archived: json['archived'] == true,
  );

  final String id;
  final String type;
  // El título y el texto guardados por el API (en inglés). En los de trabajos se usa el texto armado en el idioma de la app.
  final String title;
  final String body;
  final String? photoUrl;
  // El payload guardado: las mismas llaves que el `data` del push (medido en `echronometer_test`, 360 de la app).
  final Map<String, Object?> data;
  final DateTime? sentAt;
  final bool read;
  final bool archived;

  /// El aviso como lo lee el push: el mismo texto y lo mismo que abrir.
  PushMessage get message => PushMessage.fromData(data, title: title, body: body);

  AppNotification asRead() => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    photoUrl: photoUrl,
    data: data,
    sentAt: sentAt,
    read: true,
    archived: archived,
  );
}

class NotificationPage {
  const NotificationPage({required this.items, required this.total, required this.unread, required this.pageSize});

  final List<AppNotification> items;
  final int total;
  final int unread;
  final int pageSize;
}

class NotificationsApi {
  NotificationsApi(this._client);

  final ApiClient _client;

  Future<NotificationPage> list({required bool archived, int page = 1}) async {
    final json = await _client.get('/notifications', query: {'page': '$page', 'archived': '$archived'});
    int number(String key) => json[key] is num ? (json[key] as num).toInt() : 0;
    return NotificationPage(
      items: [
        for (final item in json['data'] as List? ?? const [])
          if (item is Map) AppNotification.fromJson(Map<String, dynamic>.from(item)),
      ],
      total: number('total'),
      unread: number('unread'),
      pageSize: number('pageSize'),
    );
  }

  Future<int?> unreadCount() async {
    final unread = (await _client.get('/notifications/unread-count'))['unread'];
    return unread is num ? unread.toInt() : null;
  }

  Future<void> markRead(String id) => _client.post('/notifications/${Uri.encodeComponent(id)}/read');

  Future<void> markAllRead() => _client.post('/notifications/read-all');

  // Archivar no borra: se deshace con [restore].
  Future<void> archive(String id) => _client.delete('/notifications/${Uri.encodeComponent(id)}');

  Future<void> restore(String id) => _client.post('/notifications/${Uri.encodeComponent(id)}/restore');
}

final notificationsApiProvider = Provider<NotificationsApi>((ref) => NotificationsApi(ref.watch(apiClientProvider)));
