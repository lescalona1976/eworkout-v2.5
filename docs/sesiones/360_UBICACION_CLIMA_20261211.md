# 360 — Los cortes de tiempo de la ubicación del clima (11-Dic-2026)

Origen: el log del A34 del 11-Dic (release, `--dart-define` a la Mac) trae `ChronoLocation.current => TimeoutException after 0:00:15` doce veces seguidas con la app a la vista, y una más después de `volumen: deja de escuchar` (la app ya en segundo plano o en otra pestaña).

## Qué se leyó

- **Completo:** `lib/features/chronometer/chrono_weather.dart`; en `chronometer_screen.dart`, todo lo del clima (líneas 160–300 y 395–520: el reloj de 30 s, `_weatherTick`, `_askLocationOnce`, `_weatherChanged` y el arranque); `FakeChronoLocation`; la lista de pruebas de `chronometer_weather_test.dart`; el log de Luis, en orden.
- **El plugin:** `geolocator_android 5.3.0`, `FusedLocationClient.java` (la precisión pasa a prioridad) y `getLastKnownPosition`.
- **Las tres fuentes:**
  - **eAuction 2.0:** `chrono_weather.dart` tiene **el mismo código**: `LocationAccuracy.low` y 15 s. El defecto, si lo es, está también allá.
  - **La 2.3.1:** `weather_service.dart` usaba `LocationAccuracy.medium`, 10 s, y pedía `ACCESS_FINE_LOCATION`. La 2.5 y eAuction piden solo la aproximada (`ACCESS_COARSE_LOCATION`, decisión del 9-Dic).
  - **El droplet:** no aplica. El API solo recibe el punto (`GET /v2/weather`).
- **Solo se buscó:** las bitácoras, sin ninguna nota de que el clima se haya visto en el A34. Que salga en el iPhone se da por hecho, sin comprobar.

## Hallazgos

1. **El A34 no consigue la ubicación con la precisión «baja».**
   - En Android, `LocationAccuracy.low` es `PRIORITY_LOW_POWER` del proveedor combinado de Google: solo Wi-Fi y antenas, nunca GPS.
   - Si el Samsung tiene apagada la «Precisión de la ubicación de Google» (Ajustes → Ubicación → Servicios de ubicación), ese modo puede no contestar nunca.
   - La 2.3.1 usaba `medium` (`PRIORITY_BALANCED_POWER_ACCURACY`). Con solo el permiso aproximado tampoco usa GPS, pero contesta en más casos.
   - **No está comprobado:** falta saber qué tiene encendido el A34 y si alguna vez mostró el clima.
2. **El reintento no para nunca.**
   - Con el cronómetro listo y la pestaña a la vista, `_weatherTick` pide la ubicación cada 30 s mientras no haya clima. Cada intento enciende la ubicación 15 s, así que media vida del cronómetro la pasa buscando: gasta batería.
3. **Sigue buscando con la app en segundo plano.**
   - `_weatherTick` mira si la pestaña está a la vista (`TickerMode`), pero no si la app está en primer plano. `_foreground` ya existe, pero solo lo usan los botones de volumen.
   - En Android el reloj sigue corriendo con la app minimizada. Con el permiso «mientras se usa», el sistema no entrega la ubicación y el intento siempre termina en corte. Es el último corte del log.
   - En iOS la app se suspende y no pasa.
4. **No hay respaldo con la última ubicación conocida.**
   - Para el clima basta un punto de hace un rato: el caballo no se mueve de la finca, y el API igual redondea a 2 decimales, unos 1,1 km.
   - `getLastKnownPosition` contesta al instante y no enciende nada. Puede ser null si el teléfono nunca tuvo ubicación.
5. **Lo que ve el usuario:** «Clima no disponible por ahora», sin forma de arreglarlo tocando el renglón (`unavailable` no se arregla tocando). El trabajo se guarda sin clima, que es lo previsto.

## Escenarios

| Escenario | Hoy | Con la propuesta |
|---|---|---|
| A34, cronómetro listo, sin fijar la ubicación | Corte cada 30 s, sin fin | Al primer corte, la última conocida; si no la hay, reintenta cada 5 min o al volver a la pestaña |
| App en segundo plano, cronómetro listo | Sigue buscando | No busca; al volver, busca una vez |
| Trabajo corriendo, app en segundo plano (Android) | Busca cada 30 s y falla | No busca; al volver, busca hasta guardar |
| Trabajo corriendo, a la vista, sin clima | Cada 30 s | Igual, pero la ubicación con el mismo freno de 5 min tras un corte; el reintento por red sigue cada 30 s con el punto ya sabido |
| Sin red | «Sin red», reintenta con el mismo punto | Igual |
| Sin permiso, negado o ubicación apagada | Lo dice; tocar arregla | Igual |
| iPhone | Contesta | Igual; la última conocida también existe en iOS |
| Sin sesión, Owner, Trainer o Guest | El clima no depende del perfil | Igual |

## Resuelto por precedente

- **La precisión media en Android**, como la 2.3.1 (`medium`). Se queda el permiso aproximado (decisión del 9-Dic): con él, `medium` no enciende el GPS.
- **No buscar con la app en segundo plano:** es la misma regla que los botones de volumen de eAuction (`_foreground`). Al volver ya se busca (`onResume`).
- **Guardar sin clima si no lo hay:** ya decidido el 9-Dic. No cambia.

## Propuesta (para el sí de Luis)

1. **`current()`:**
   - primero, la última ubicación conocida si tiene 10 minutos o menos, al instante;
   - si no, la de ahora con precisión media y 15 s;
   - si se corta, la última conocida aunque tenga hasta 2 horas.

   Se registra una sola línea en el log, no una por intento.
2. **Freno tras un corte de ubicación:**
   - el reloj de 30 s no vuelve a pedir la ubicación por 5 minutos;
   - la pestaña al verse, la vuelta a la app y el arranque del trabajo sí lo intentan al momento;
   - el freno no toca el reintento por falta de red, que usa el punto ya sabido.
3. **Nada con la app en segundo plano:** `_weatherTick` sale si `_foreground` es falso.
4. **Pruebas nuevas:**
   - un corte usa la última conocida;
   - tras un corte, el reloj no vuelve a pedir la ubicación antes de 5 min;
   - en segundo plano no se busca;
   - al volver, sí.

   `FakeChronoLocation` gana `lastKnown` y un contador de intentos.
5. **eAuction tiene el mismo código.** Se deja una nota de traspaso en `eauction/docs`, como el del audio, para que Luis decida allá.

## Abierto (lo decide Luis)

1. **¿El A34 alguna vez mostró el clima?** Y en Ajustes → Ubicación → Servicios de ubicación, ¿está encendida la «Precisión de la ubicación de Google»? Si está apagada, el hallazgo 1 queda confirmado. Si está encendida y aun así no contesta, `medium` se vuelve más importante.
2. **Los tiempos:** 2 horas para la última conocida y 5 minutos de freno. Se proponen esos dos.
3. **¿Se pasa a eAuction?** Se recomienda la nota de traspaso y que se aplique allá con su propia prueba.

## Daños colaterales

- **Los volúmenes de prueba:** las 12 pruebas del clima usan `FakeChronoLocation.point` y no cambian. Las nuevas usan relojes falsos (`fakeAsync`), como las de 30 s.
- **El punto guardado** (`_point`, 10 min) sigue igual: la última conocida solo entra cuando falta.
- **Ninguna pantalla ni texto nuevo.** Ningún cambio en el API ni en la base.

## Implementado (11-Dic, con el sí de Luis)

- **`chrono_weather.dart`:**
  - `DeviceChronoLocation.current()` sigue el orden aprobado: la última conocida de 10 min o menos; si no, `LocationAccuracy.medium` con 15 s; si se corta, la última conocida de hasta 2 h. Escribe una línea de log por intento, con lo que hizo.
  - `ChronoWeather.refresh({force})` aplica el freno de 5 min (`locationRetry`) solo a la ubicación. Un punto que sí llegó se sigue usando 10 min.
- **`chronometer_screen.dart`:**
  - `_weatherTick({force})` sale si la app está en segundo plano.
  - Al volver a la app, el primer plano se marca en `onResume` (llega antes que `onStateChange`).
  - El reloj de 30 s y la vuelta de la red van sin `force`. Verse, volver a la app, arrancar el trabajo, la primera vez y la hoja previa van con `force`.
- **Pruebas:**
  - `chrono_location_test.dart`, 8 pruebas nuevas: 5 del orden de búsqueda con un `GeolocatorPlatform` falso y 3 del freno con reloj falso.
  - `chronometer_weather_test.dart`, 2 más: el freno en pantalla y el segundo plano.
  - `FakeChronoLocation.currentCalls`.
  - Resultado: 350/350, analyze limpio.
- **Para la prueba de Luis en el A34:**
  - el renglón del clima debería llenarse, con la última conocida o con la precisión media;
  - si aún no llega, el log muestra un corte cada 5 min, no cada 30 s;
  - con la app minimizada, ninguno.
- **eAuction:** nota de traspaso en `eauction/v2.0/eauction/docs/HANDOFF_UBICACION_DEL_CLIMA_20261211.md`; allá no se tocó nada.
