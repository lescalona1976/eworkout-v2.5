import 'dart:convert';

import 'package:eworkout/app/config.dart';
import 'package:eworkout/core/session/profile_photo.dart';
import 'package:flutter_test/flutter_test.dart';

// La dirección de la foto, como la arma la 2.3.1 (`mdl_media.dart`), con las formas que hay en la base (02-MAS, sección 6).
void main() {
  const file = 'profile_1831866a-d0a8-4100-b0fe-c15962da7c93_1759715353805.jpg';
  const base = AppConfig.mediaBaseUrl;
  Map<String, Object?> item(String filename) => {
    'type': 'image/jpeg',
    'filename': filename,
    'visibility': 'public',
    'description': 'Profile picture',
  };

  test('la lista JSON con el nombre del archivo', () {
    expect(profilePhotoUrl([item(file)]), '$base/$file');
  });

  test('el texto con la lista dentro, y el texto dentro de otro texto (como lo guarda el API 1)', () {
    final text = jsonEncode([item(file)]);
    expect(profilePhotoUrl(text), '$base/$file');
    expect(profilePhotoUrl(jsonEncode(text)), '$base/$file');
  });

  test('las formas con dominio que corrige la 2.3.1', () {
    expect(profilePhotoUrl([item('https://otro.example/x.jpg')]), 'https://otro.example/x.jpg');
    expect(profilePhotoUrl([item('eworkoutspace.sfo3.digitaloceanspaces.com/$file')]), '$base/$file');
    expect(profilePhotoUrl([item('sfo3.digitaloceanspaces.com/eworkoutspace/$file')]), '$base/$file');
    expect(profilePhotoUrl([item(' "$file", ')]), '$base/$file');
  });

  test('sin foto o sin entenderla: vacía, y el avatar muestra las iniciales', () {
    for (final media in <Object?>[
      null,
      '',
      'null',
      '[]',
      [],
      'no es json',
      [<String, Object?>{}],
      [item('  ,; ')],
    ]) {
      expect(profilePhotoUrl(media), '', reason: '$media');
    }
  });

  test('la lista dentro de `{"media": [...]}` y las rutas del teléfono que guardó la 2.3.1 (P11)', () {
    expect(
      profilePhotoUrl({
        'media': [item(file)],
      }),
      '$base/$file',
    );
    expect(
      profilePhotoUrl(
        jsonEncode({
          'media': [item(file)],
        }),
      ),
      '$base/$file',
    );
    // Una ruta del teléfono nunca es la foto: se salta y manda la siguiente.
    expect(profilePhotoUrl([item('/var/mobile/Containers/Data/x.jpg'), item(file)]), '$base/$file');
    expect(profilePhotoUrl([item('file:///data/user/0/x.jpg')]), '');
    expect(isLocalPath('content://media/external/images/1'), isTrue);
    expect(isLocalPath(file), isFalse);
  });

  test('varios nombres separados por comas: la primera que se puede abrir', () {
    expect(profilePhotoUrl([item('/var/mobile/x.jpg,$file,otra.jpg')]), '$base/$file');
  });
}
