# 360 · El audio del video de la cámara del cronómetro (9-Dic-2026)

## El pedido

Luis probó el 9-Dic en su iPhone 16e:

- **Con el micrófono del video apagado** (lo de entrada), el video sale **sin ningún sonido**: ni el paddock, ni el galope, ni los pitidos.
- **Con el micrófono encendido** suenan, porque el micrófono oye el parlante. Además graba su voz.

Lo que pide (Luis, 9-Dic):

- **El micrófono es solo para la voz.** Con el micrófono encendido todo está bien y no se toca.
- **Con el micrófono apagado, el video lleva el sonido interno de la app.** Nada sale por el parlante hacia el micrófono, así que no hay ecos ni mezclas.
- **Funciona en Android y en iOS.**

## Qué se leyó

**Completo:**

- el grabador de iOS: `packages/ed_screen_recorder/ios/.../EdScreenRecorderPlugin.swift`;
- `lib/features/chronometer/camera/screen_recorder.dart`;
- el `start` del canal en `ed_screen_recorder_plugin.dart`.

**Solo buscado:**

- Android, `ScreenRecordService.java` y `EdScreenRecorderPlugin.java`. Usa `MediaRecorder`, con el audio `DEFAULT` (el micrófono);
- la sesión de audio de `camera_avfoundation` 0.11.1, `audioplayers_darwin` 6.5.0, `record_ios` y `video_player_avfoundation`;
- el grabador de la 2.3.1 y el de eAuction 2.0.

## Las tres fuentes

| Fuente | Qué hace con el audio del video |
|---|---|
| **La 2.3.1** (`../../v2.0/eworkout/packages/ed_screen_recorder/ios/Classes/SwiftEdScreenRecorderPlugin.swift:216`) | Solo `.audioMic`, si `isAudioEnabled`; `.audioApp` cae en `default: break`. Sin micrófono, el video sale mudo. **El problema viene desde la 2.3.1.** |
| **eAuction 2.0** (`packages/ed_screen_recorder/.../EdScreenRecorderPlugin.swift:190`) | Igual: solo `.audioMic`. Su «se oye el galope» (2-Dic) fue en Android con el audio encendido. **Tiene la misma falla.** |
| **eWorkout 2.5** (copia de eAuction, `packages/ed_screen_recorder`) | Igual. |
| **El droplet / API** | No interviene: el video sube como archivo y el API no mira su audio. |

## La causa, verificada en el código

- **iOS:** ReplayKit entrega tres flujos: `.video`, `.audioApp` (lo que suena en la app) y `.audioMic`. El grabador solo escribe `.audioMic`, y solo si `audioenable` es verdadero. `.audioApp` se descarta siempre.
- **Android:** `MediaRecorder` solo graba de una fuente de micrófono (`setAudioSource`). No sabe capturar el audio interno. Para eso, Android 10 (API 29) o más nuevo ofrece `AudioPlaybackCaptureConfiguration` sobre la misma `MediaProjection`, con `AudioRecord`.
- **El silencio en bucle (`544d87f`) partía de una causa equivocada:** se suponía que la sesión de audio se apagaba. Los sonidos sí sonaban en el teléfono; lo que faltaba era el audio en el video. Se retira.

## El cambio

### iOS (primero; Luis lo prueba en su 16e)

- Sin micrófono (`audioenable` falso): se crea la pista de audio y se escriben los `.audioApp`, en AAC estéreo a 44,1 kHz y 128 kbps. El escritor convierte el formato de ReplayKit.
- Con micrófono: como hoy, solo `.audioMic`. No se toca.
- El aviso del sistema sigue igual: sin micrófono, ReplayKit pide solo la pantalla.

### Android (después, con su propia prueba)

- **Android 10 o más nuevo, sin micrófono:**
  - `MediaRecorder` graba solo la imagen;
  - en paralelo, `AudioRecord` con `AudioPlaybackCaptureConfiguration` captura el audio de la app (los usos `MEDIA`, `GAME` y `UNKNOWN`) y `MediaCodec` lo codifica en AAC;
  - al detener, `MediaExtractor` y `MediaMuxer` unen la imagen y el audio en el MP4, sin volver a codificar.
- **Android 7 a 9:** el sistema no lo permite. Sin micrófono, el video sigue mudo, como hoy.
- **Con micrófono:** como hoy.

### La app

- Los textos del botón pasan de «Video con sonido» y «Video sin sonido» a **«Con tu voz» y «Sin tu voz»** (y «With your voice» y «Without your voice»).
- Se retira `ChronoSounds.hold` y `assets/chronometer/silence.wav`.
- El registro de la consola se queda hasta que Luis confirme.

## Aguas arriba

- **Quién elige el micrófono:**
  - el botón del micrófono de la cámara (`camera_view.dart`, `_Buttons` y `onToggleAudio`) cambia `_recordAudio` en la pantalla;
  - de ahí va a `_startRecording`, luego a `ScreenRecorder.start(audio:)`, luego a `startRecordScreen(audioEnable:)`, y al canal con la clave `audioenable`.
- **Valor de entrada:** apagado, como la 2.3.1 y eAuction. No cambia.
- **De dónde vienen los sonidos:** `AudioChronoSounds` (audioplayers), con la sesión `playback` y `mixWithOthers`. ReplayKit los entrega en `.audioApp`.

## Aguas abajo

- **El archivo MP4:**
  1. queda en `Documents/cronometro/`;
  2. se copia una vez a las fotos del teléfono (`gal`);
  3. se sube con la cola (`queueChronoMedia`, público);
  4. se ve en el visor (`app_video_player.dart`) y su miniatura (`app_video_thumb.dart`).

  Ninguno depende de que haya pista de audio, y todos ya leen videos con audio, los grabados con el micrófono encendido.
- **El tamaño:** el audio a 128 kbps suma alrededor de 1 MB por minuto, sobre unos 30 MB del video. La regla de 25 MB casi no cambia.
- **Pruebas:** las de Dart usan `FakeScreenRecorder` y no cambian. Cambian las que miran el texto del botón y la de `hold`. Lo nativo solo se valida en el teléfono.

## Daños colaterales

- **Sin sonido en la app:** si no suena nada (los sonidos apagados en Preferencias), ReplayKit puede no entregar `.audioApp`. El escritor cierra igual, con una pista vacía o sin pista: se revisa en la prueba.
- **El orden de las muestras:** el audio solo se escribe con la sesión del escritor abierta (el primer cuadro de video), como hoy con el micrófono.
- **La sesión de audio de iOS:** no se toca. Quitar el silencio en bucle devuelve el comportamiento de la fase 1, que Luis probó bien.
- **eAuction:** tiene su propia copia del grabador y no se toca. Se le pasa el arreglo cuando quede probado aquí (con el sí de Luis).
- **Android:** este paso no lo toca. Se hace después, con su 360 de detalle si hace falta.

## Permisos y perfil

- Igual para Owner, Trainer y Guest. Sin sesión no se llega al cronómetro.
- **iOS:** sin micrófono no se pide el micrófono, porque `.audioApp` no lo necesita.
- **Android (después):** capturar el audio interno exige `RECORD_AUDIO`, que ya está declarado. Si no se dio para las notas, se pide al grabar.

## Sin red

No interviene: grabar es local. La subida sigue la cola de siempre: espera a que el trabajo exista en la nube y aplica la regla de los 25 MB y la preferencia de datos.

## Resuelto por precedente

- **El micrófono apagado de entrada:** la 2.3.1 y eAuction.
- **El aviso del sistema para grabar:** ReplayKit y MediaProjection, sin cambios.
- **El grabador propio en `packages/`:** como eAuction, decisión del 13-Nov.

## Decidido por Luis (9-Dic)

- El micrófono es solo para la voz. Sin micrófono, el sonido interno de la app.
- Android y iOS, en ese orden: primero el iPhone.
- Android 7 a 9 sin audio interno, como hoy.
- Los textos «Sin tu voz» y «Con tu voz».
- Pasarlo a eAuction cuando quede probado; antes de tocar eAuction se confirma con Luis.
