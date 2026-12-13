import 'dart:convert';

import 'package:eworkout/features/workouts/workout_files.dart';
import 'package:eworkout/features/workouts/workout_models.dart';
import 'package:flutter_test/flutter_test.dart';

// Los archivos del trabajo (360_ARCHIVOS, P11): se leen en cualquiera de sus formas y el tipo sale de la extensión; al agregar,
// el tipo sale del contenido del archivo, no de su nombre.
void main() {
  List<int> bytes(List<Object> parts) => [
    for (final part in parts) ...(part is String ? part.codeUnits : part as List<int>),
  ];

  test('el tipo por el contenido: JPEG, PNG, WebP, MP4 y MOV; HEIC y lo desconocido se rechazan', () {
    expect(sniffMedia([0xFF, 0xD8, 0xFF, 0xE0])?.contentType, 'image/jpeg');
    expect(sniffMedia([0x89, 0x50, 0x4E, 0x47, 0x0D])?.extension, 'png');
    expect(
      sniffMedia(
        bytes([
          'RIFF',
          [0, 0, 0, 0],
          'WEBP',
        ]),
      )?.contentType,
      'image/webp',
    );
    expect(
      sniffMedia(
        bytes([
          [0, 0, 0, 0x20],
          'ftypisom',
        ]),
      )?.contentType,
      'video/mp4',
    );
    expect(
      sniffMedia(
        bytes([
          [0, 0, 0, 0x14],
          'ftypqt  ',
        ]),
      )?.extension,
      'mov',
    );
    expect(
      sniffMedia(
        bytes([
          [0, 0, 0, 0x18],
          'ftypheic',
        ]),
      ),
      isNull,
    );
    expect(sniffMedia(bytes(['%PDF-1.7'])), isNull);
    expect(sniffMedia(const [0xFF]), isNull);
  });

  test('la lectura tolerante: lista, texto, texto dentro de texto y `{"media": [...]}`, sin rutas del teléfono', () {
    final items = [
      {'type': 'image', 'filename': 'app/k/workout/a.jpg', 'audience': 'public', 'uploadedBy': 'u1'},
      {'type': 'video/mp4', 'filename': 'b.mov'},
      {'type': 'audio/mp3', 'filename': 'c.m4a', 'moment': 'during'},
      {'type': 'image', 'filename': '/var/mobile/Containers/Data/x.jpg'},
      {'type': 'image', 'filename': ''},
    ];
    for (final raw in [
      jsonEncode(items),
      jsonEncode(jsonEncode(items)),
      jsonEncode({'media': items}),
    ]) {
      final media = decodeMedia(raw);
      expect(media.map((file) => file.kind), [MediaKind.photo, MediaKind.video, MediaKind.audio], reason: raw);
      expect(media.first.ref, 'app/k/workout/a.jpg');
      expect(media.first.audience, MediaAudience.public);
      expect(media.last.during, isTrue);
    }
    expect(decodeMedia(null), isEmpty);
    expect(decodeMedia('no es json'), isEmpty);
  });

  test('el tipo por la extensión manda sobre el que dice la base; sin extensión, manda el tipo', () {
    expect(mediaKindOf('https://x/a.m4a', 'video/mp4'), MediaKind.audio);
    expect(mediaKindOf('https://x/a.mov?x=1', 'image'), MediaKind.video);
    expect(mediaKindOf('', 'video/quicktime'), MediaKind.video);
    // Las notas de voz viejas: tipo de audio y nombre de video.
    expect(mediaKindOf('https://x/a.mp4', 'audio/mp3'), MediaKind.audio);
    expect(mediaKindOf('https://x/a.mp4', 'video/mp4'), MediaKind.video);
    expect(mediaKindOf('https://x/a', 'application/pdf'), MediaKind.other);
  });
}
