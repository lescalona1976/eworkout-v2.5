# 360 · Los botones de volumen del cronómetro, fase 3 (10-Dic-2026)

## Lo pedido y lo decidido

**Maqueta:** `maqueta_volumen_entrega1_20261210.html`, corregida, con los dibujos y los textos alineados. **Commit:** `7af01c1`.

**Luis, 10-Dic:**
- la franja dice el botón (propuesta B);
- con la cámara abierta, los botones no escuchan;
- los botones solo sirven en el cronómetro; en el resto de la app vuelven a su función normal;
- con una hoja abierta, que la pulsación no haga nada es indiferente.

**Cómo funciona:**
- **Subir el volumen** es tocar: arranca el trabajo o marca el lapso.
- **Bajar el volumen** es deslizar:
  - corriendo, marca el último lapso y detiene, o guarda con «Guardar al detener»;
  - detenido, guarda.
- **Escuchan** con la preferencia encendida, el trabajo sin terminar, la cámara cerrada, la pestaña a la vista y la app en primer plano.
- **El primer segundo de cada escucha no cuenta.**

## Qué se leyó

**Completo:**
- `packages/volume_keys` (Dart y Swift);
- `_syncVolumeKeys` y `_act` del cronómetro de eAuction 2.0;
- `chronometer_screen.dart` en las partes que se tocan: `initState`, `didChangeDependencies`, `_onVisibility`, `_replaceChrono`, `_act`, `_openCamera`, `_closeCamera` y `dispose`;
- `tap()`, `swipeUp()` y `volumeDown()` del controlador;
- `gesture_strip.dart`;
- el controlador de las preferencias.

**Solo buscado:**
- la lectura de la 2.3.1 (lotes 01, 05, 08 y 10);
- las bitácoras de eAuction del 13 y el 14-Nov;
- `TickerMode` en go_router 18;
- `app_sheet.dart`: las hojas van en el navegador raíz.

## Las tres fuentes

| Fuente | Qué hace |
|---|---|
| **La 2.3.1** | `volume_listener` y `flutter_volume_controller`: fija el volumen al 50 % y no lo restaura, y los botones mueren a los 5-10 minutos y después de grabar. En Android hizo falta `onKeyDown` en la `MainActivity`. Bajar pedía dos pulsaciones sin autoguardado. Encendidos de entrada. |
| **eAuction 2.0** | El plugin propio `volume_keys` (13-Nov): en Android, por `HardwareKeyboard`, sin código nativo; en iOS, observa el volumen y lo devuelve. El primer segundo no cuenta (14-Nov). Apagados con la cámara. Apagados de entrada. **Luis los probó en eAuction en sus teléfonos físicos, Samsung A34 (Android) e iPhone 16e: «funciona perfecto»** (lo informó el 10-Dic; las bitácoras de eAuction no lo registraban). |
| **El droplet / API** | No interviene: es un gesto local. La preferencia `useVolumeButtons` ya sube a la cuenta con las demás. |

## Aguas arriba

- **Las pulsaciones:**
  - `volumePressesProvider` crea el flujo con `VolumeKeys.presses()`;
  - en Android, un manejador de `HardwareKeyboard` las da por atendidas, así que el sistema no cambia el volumen;
  - en iOS llegan por el `EventChannel` `volume_keys/events`.
- **La preferencia:** viene de `chronometerPreferencesProvider.useVolumeButtons`. Puede llegar de la cuenta después de abrir la app (teléfono nuevo) o cambiar en Más. La pantalla la escucha (`_volumePrefHold`) y se ajusta al instante. **A diferencia del color del trazado**, que se lee una sola vez, aquí no hay un valor viejo.
- **Las condiciones:**
  - la pestaña a la vista sale de `TickerMode`: go_router apaga las ramas ocultas, y el `Overlay` apaga las pantallas tapadas;
  - el primer plano sale de `AppLifecycleListener.onStateChange`;
  - la cámara sale de `_cameraOpen`;
  - la fase sale del controlador.

## Aguas abajo

- **Una pulsación llama a `_act`**, lo mismo que un toque o un deslizamiento: el sonido, el reloj, el borrador para retomar, cerrar la cámara, guardar y la pregunta de la distancia si faltan lapsos.
- **No hay camino nuevo hacia la base, la cola ni el API.**
- **La franja:** con la preferencia, cada gesto lleva un segundo renglón con su bocina.
- **Pruebas que lo vigilan:**
  - `test/features/chronometer/chronometer_volume_test.dart`, 10 casos;
  - `test/core/volume_keys_test.dart`, 4 casos del plugin, copiados de eAuction: las teclas de Android por `HardwareKeyboard` y el canal de iOS.

## Daños colaterales revisados

1. **La pestaña vive siempre:** sin las condiciones, subir el volumen en Caballos arrancaría un trabajo. Por eso solo escucha a la vista. Hay prueba.
2. **Las hojas van en el navegador raíz:** `ModalRoute` de la pestaña sigue «actual» con una hoja encima. `_onTop` sube por los navegadores. Con una hoja abierta, la pulsación no cuenta y tampoco cambia el volumen (Luis: indiferente). Hay prueba.
3. **ReplayKit en iOS:** devolver el volumen mientras se graba corta la grabación (2.3.1, 6-Feb-2026). Con la cámara abierta no se escucha, y al cerrarla primero se detiene la grabación y después se vuelve a escuchar (`_closeCamera` espera a `_stopRecording`). Hay prueba.
4. **El arranque solo:** el primer segundo no cuenta. Vale al abrir, al volver de otra pestaña o del segundo plano y al quedar limpio después de guardar. Hay prueba.
5. **Guardar dos veces:** terminado, deja de escuchar, así que un segundo «bajar» no hace nada. Hay prueba.
6. **El volumen del teléfono en iOS:**
   - mientras escucha, el plugin deja el volumen entre 1/16 y 15/16, porque en los topes el botón no da señal;
   - **con el teléfono en volumen 0, al abrir el cronómetro sube a 1/16**, y los sonidos se oyen muy bajo;
   - al salir, vuelve a donde estaba;
   - el cronómetro es la primera pestaña: pasa al abrir la app;
   - es del plugin de eAuction y está a la vista en la prueba.
7. **La sesión de audio de iOS:** el plugin solo cambia la categoría si es la de fábrica (`soloAmbient`), y la pone en `playback` con `mixWithOthers`, la misma de los sonidos del cronómetro. No apaga la música de otras apps.
8. **La nota de voz corriendo** (`record` cambia la sesión a grabar): los botones siguen escuchando. No hay prueba posible fuera del teléfono: va en la lista de Luis.
9. **El aviso de volumen del sistema:** en iOS lo oculta el `MPVolumeView` del plugin; en Android, la tecla atendida no lo muestra.

## Por perfil y sin red

- **Owner, Trainer, Guest y sin sesión:** el botón hace lo mismo que el toque, que ya respeta lo que cada uno puede hacer. No hay permiso nuevo.
- **Sin red:** no usa la red. El trabajo se guarda en el teléfono como siempre. La preferencia cambiada sin red queda por subir y se sube al volver la señal (local primero).

## Android e iOS

- **Android:** no lleva código nativo; la `MainActivity` sigue siendo `FlutterFragmentActivity`. **Probado por Luis en eAuction, en el Samsung A34.**
- **iOS:** usa el plugin nativo con Swift Package Manager (`Package.swift`). **Probado por Luis en eAuction, en el iPhone 16e.** En el simulador no hay botones.

## Resuelto por precedente

- El plugin, el primer segundo y apagados con la cámara: eAuction 2.0.
- Encendidos de entrada y las funciones de subir y bajar: la 2.3.1.
- Una sola pulsación para guardar: el 360 del cronómetro del 9-Dic.

## Lo empírico

- **Hecho aquí:** 304 de 304 pruebas, con 14 nuevas, y analyze limpio.
- **El plugin ya está probado en los dos teléfonos (eAuction).** Lo que falta es lo propio de eWorkout (la pestaña que vive siempre, encendidos de entrada, la nota de voz corriendo).
- **Falta, y solo se puede en el teléfono:** la prueba de Luis en el iPhone y en el Samsung A34:
  1. un trabajo completo solo con los botones: subir arranca, subir marca, bajar detiene, bajar guarda;
  2. con «Guardar al detener»: bajar guarda de una vez;
  3. en Caballos, Trabajos o Más, los botones suben y bajan el volumen normal;
  4. con la cámara abierta, también el volumen normal, y el video graba completo;
  5. al salir del cronómetro, el volumen queda donde estaba; en iOS, revisar con el teléfono en 0;
  6. con la nota de voz grabando y el reloj corriendo, subir marca el lapso;
  7. dejar el cronómetro abierto 10 minutos con la pantalla encendida y probar los botones: en la 2.3.1 morían;
  8. llevar la app a segundo plano y volver: los botones siguen funcionando.
