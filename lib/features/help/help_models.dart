// La ayuda «?» (api_v2/06-AYUDA; maqueta de la ayuda, entrega 1, aprobada el 9-Dic): la lista de `GET /help` y qué video
// abre cada pantalla.

/// Qué video abre cada pantalla, por el `id` de la tabla `help`, nunca por la posición (360_AYUDA: la 2.3.1 abría corrido).
/// Lo aprobó Luis el 9-Dic. Desde el 16-Dic, el en vivo abre el 5 y Tendencias el 16.
enum HelpTopic {
  login(0),
  register(2),
  forgot(1),
  chronometer(3),
  // El visor del en vivo: su video, «Transmisión en vivo» (Luis, 16-Dic).
  live(5),
  // Los trabajos abren el carrusel (7); el 6, buscar y filtrar, queda al lado en la lista (videos de la 2.5, 16-Dic).
  workouts(7),
  horses(10),
  horse(11),
  // Usuarios del caballo y recibir un caballo por enlace: el video 17, nuevo en la 2.5 (Luis, 16-Dic).
  horseShare(17),
  calendar(13),
  profile(14),
  settings(15),
  // Tendencias: el video 16, nuevo en la 2.5 (Luis, 16-Dic). Sin `id` (null), el visor abre el índice para escoger.
  trends(16);

  const HelpTopic(this.idHelp);

  final int? idHelp;
}

class HelpItem {
  const HelpItem({
    required this.id,
    required this.position,
    required this.titleEs,
    required this.titleEn,
    required this.fileEs,
    required this.fileEn,
  });

  final int id;
  final int position;
  final String titleEs;
  final String titleEn;
  final String fileEs;
  final String fileEn;

  static String _text(Object? value) => value is String ? value.trim() : '';

  static HelpItem? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! num) return null;
    final item = HelpItem(
      id: id.toInt(),
      position: (json['position'] as num?)?.toInt() ?? 0,
      titleEs: _text(json['titleEs']),
      titleEn: _text(json['titleEn']),
      fileEs: _text(json['fileEs']),
      fileEn: _text(json['fileEn']),
    );
    return item.fileEs.isEmpty && item.fileEn.isEmpty ? null : item;
  }

  Map<String, Object> toJson() => {
    'id': id,
    'position': position,
    'titleEs': titleEs,
    'titleEn': titleEn,
    'fileEs': fileEs,
    'fileEn': fileEn,
  };

  // En el idioma de la app, como la 2.3.1; si falta, el otro.
  String title(String languageCode) {
    final es = languageCode == 'es';
    final title = es ? titleEs : titleEn;
    return title.isNotEmpty ? title : (es ? titleEn : titleEs);
  }

  String file(String languageCode) {
    final es = languageCode == 'es';
    final file = es ? fileEs : fileEn;
    return file.isNotEmpty ? file : (es ? fileEn : fileEs);
  }
}

class HelpList {
  const HelpList({required this.videoBaseUrl, required this.items});

  final String videoBaseUrl;
  final List<HelpItem> items;

  static HelpList? fromJson(Object? json) {
    if (json is! Map) return null;
    final base = json['videoBaseUrl'];
    final help = json['help'];
    if (base is! String || base.isEmpty || help is! List) return null;
    return HelpList(
      videoBaseUrl: base.replaceAll(RegExp(r'/+$'), ''),
      items: [for (final item in help) ?HelpItem.fromJson(item)]..sort((a, b) => a.position.compareTo(b.position)),
    );
  }

  Map<String, Object> toJson() => {
    'videoBaseUrl': videoBaseUrl,
    'help': [for (final item in items) item.toJson()],
  };

  String videoUrl(HelpItem item, String languageCode) =>
      '$videoBaseUrl/${Uri.encodeComponent(item.file(languageCode))}';

  /// Dónde abre una pantalla: su video, o el primero si no tiene (Tendencias) o si ya no está en la lista.
  int indexOf(HelpTopic topic) {
    final index = items.indexWhere((item) => item.id == topic.idHelp);
    return index < 0 ? 0 : index;
  }
}
