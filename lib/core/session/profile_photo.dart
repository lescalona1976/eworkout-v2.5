import 'dart:convert';

import '../../app/config.dart';

// La dirección de la foto del perfil desde `user.profileMedia`, como la arma la 2.3.1 (`mdl_media.dart`: `_normalizeS3Url` y
// `_buildMediaUrl`). En la base, `profileMedia` es una lista JSON `[{type, filename, …}]`, a veces guardada como texto con la
// lista dentro (02-MAS, sección 6). El 8-Dic las 30 fotos de `echronometer_test` traían solo el nombre del archivo (22
// `<uuid>_<marca>.jpg` y 8 `profile_<uuid>_<marca>.jpg`); se aceptan también las formas con dominio que corrige la 2.3.1.
// Sin foto, o si no se entiende, '' (el avatar muestra las iniciales).
String profilePhotoUrl(Object? profileMedia) {
  for (final item in mediaItemsOf(profileMedia)) {
    final filename = item['filename'];
    if (filename is! String) continue;
    for (final name in mediaNames(filename)) {
      final url = mediaUrl(name);
      if (url.isNotEmpty) return url;
    }
  }
  return '';
}

// La lista de archivos de una columna `media`, en cualquiera de sus formas (360_ARCHIVOS, P11): la lista; el texto con la lista
// dentro, también dos veces; y el formato del panel, `{"media":[…]}`, que dejaba sin foto a esos usuarios. Lo que no se
// entiende, vacío.
List<Map<String, dynamic>> mediaItemsOf(Object? media) {
  var value = media;
  for (var i = 0; i < 2 && value is String; i++) {
    final text = value.trim();
    if (text.isEmpty || text == 'null') return const [];
    try {
      value = jsonDecode(text);
    } on FormatException {
      return const [];
    }
  }
  if (value is Map && value['media'] != null) return mediaItemsOf(value['media']);
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

// Los nombres de un `filename`: casi siempre uno, pero la base tiene 215 con varios separados por comas (medido el 13-Dic), que sin
// separar no abrían. Las claves del bucket no llevan comas. Sin las rutas del teléfono. El API 2.0 hace lo mismo (`mediaFiles.ts`).
List<String> mediaNames(String filename) => [
  for (final part in filename.split(','))
    if (part.trim().isNotEmpty && !isLocalPath(part)) part.trim(),
];

// Una ruta del teléfono que guardó la 2.3.1 por error (`/var/mobile/…`, `/data/user/…`, `file://…`): no está en el bucket y
// nunca abre. Las claves del bucket nunca empiezan con `/`.
bool isLocalPath(String filename) {
  final text = filename.trim();
  return text.startsWith('/') || text.startsWith('file:') || text.startsWith('content:');
}

// La dirección completa de un archivo de Spaces, como la arma la 2.3.1 (`mdl_media.dart`): si el nombre no empieza por
// `http`, se le antepone el bucket público. La usan la foto del perfil y los archivos de los trabajos, que en la base
// traen a veces solo `<uuid>_<marca>.mp4` (prueba de Luis, 8-Dic: el video no abría). Sin nombre, ''.
String mediaUrl(String filename) {
  final clean = _sanitize(filename);
  if (clean.isEmpty) return '';
  if (clean.startsWith('http://') || clean.startsWith('https://')) return clean;
  const host = 'eworkoutspace.sfo3.digitaloceanspaces.com';
  if (clean.startsWith(host)) return 'https://$clean';
  // La forma equivocada que a veces devolvía el API 1: `sfo3.digitaloceanspaces.com/eworkoutspace/<archivo>`.
  const wrong = 'sfo3.digitaloceanspaces.com/eworkoutspace/';
  if (clean.startsWith(wrong)) return '${AppConfig.mediaBaseUrl}/${clean.substring(wrong.length)}';
  return '${AppConfig.mediaBaseUrl}/$clean';
}

// Quita al principio y al final lo que no puede ir en una dirección (separadores, comillas, corchetes), como la 2.3.1.
String _sanitize(String filename) {
  const invalid = ',|;"\'[]{}<>';
  bool bad(String char) => invalid.contains(char) || char.trim().isEmpty;
  var start = 0;
  var end = filename.length;
  while (start < end && bad(filename[start])) {
    start++;
  }
  while (end > start && bad(filename[end - 1])) {
    end--;
  }
  return filename.substring(start, end);
}
