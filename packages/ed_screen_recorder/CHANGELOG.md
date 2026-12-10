## 0.0.13+eworkout25 (9-Dic-2026)
* iOS: sin micrófono, el video lleva el sonido interno de la app (`.audioApp`); antes salía mudo. Con micrófono, como antes.
  Ver `docs/sesiones/360_AUDIO_DEL_VIDEO_20261209.md` de eWorkout 2.5.
* Android 10 o más nuevo: sin micrófono, el sonido de la app (`AppAudioCapture`, AudioPlaybackCapture) se une al video al
  detener (`VideoAudioMuxer`), sin volver a codificar. Android 7 a 9, como antes.
* Android: el aviso «terminado» solo lo da el archivo del video; antes, cualquier archivo cerrado en la carpeta.

## 0.0.13
* Null Errors Fix
* Permission Errors Fix.

## 0.0.12
* Android OS save to gallery problem solved.

## 0.0.11
* Android library updated.
* Android pause and resume record feature added.

## 0.0.10
* Format.

## 0.0.9
* Custom File Path-Directory.

## 0.0.8
* IOS operating system support.

## 0.0.13+eauction (13-Nov-2026)
* Copia local para eAuction 2.0, desde la de eWorkout 2.0.
* iOS: Swift Package Manager, la clase Swift registra el plugin y el audio solo se escribe con la sesión abierta.
* Android: Gradle al día con la app (SDK 36, Java 17) y sin los READ_MEDIA_* en el manifest.

## 0.0.13+eauction en eWorkout 2.5 (9-Dic-2026)
* La misma copia de eAuction 2.0, sin cambios, para la cámara del cronómetro (fase 5; doc 01, 9-Dic, maqueta 2, punto 6).
