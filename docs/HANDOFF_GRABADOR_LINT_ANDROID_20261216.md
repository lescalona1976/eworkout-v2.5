# Handoff: dos llamadas del audio del grabador sin protección de versión (Android)

**De:** la sesión de eAuction 2.0, 16-Dic-2026, en la revisión antes de compilar su 512.
**Para:** la sesión de eWorkout 2.5. Aplicarlo sigue las reglas de siempre: 360, respaldo y el sí de Luis.

## Qué es

En `packages/ed_screen_recorder/android/.../ScreenRecordService.java`, `finishAppAudio()` llama a `capture.stop()` y a
`capture.hasAudio()` sin comprobar la versión. `AppAudioCapture` está anotada `@RequiresApi(29)` y el paquete tiene `minSdk 24`.

- **En el teléfono no falla:** en Android 7 a 9, `appAudio` nunca se crea (`startAppAudio` sale con `SDK_INT < Q`), así que `capture` es nulo.
- **El riesgo es al compilar para la tienda:** el lint del release (`NewApi`, de severidad fatal) puede marcarlo como error o dejar una
  advertencia. Las pruebas de Luis fueron en depuración, que no pasa por ese lint.

## El arreglo en eAuction (mismo código que eWorkout)

```java
if (capture != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) capture.stop();
new Thread(() -> {
    boolean muxed = capture != null
            && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q
            && capture.hasAudio()
            && VideoAudioMuxer.mux(video, audio, output);
    ...
```

La condición va escrita en cada llamada (no en una variable) para que el lint la reconozca. No cambia el comportamiento. El resto
del código nuevo (`VideoAudioMuxer`, `FileObserver`) no tiene ese riesgo.
