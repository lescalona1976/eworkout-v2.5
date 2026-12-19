# 360 — El clima en el A34 sin esperar 15 s (16-Dic-2026)

Origen: el log de Luis en el A34 (desarrollo), 16-Dic: `ChronoLocation.current => TimeoutException after 0:00:15.000000: Future not completed; última conocida de hace 13 min`. Luis: «para la obtención del clima el set dura. Con iOS es rapidito, pero con Android el dura».

## Qué se leyó

- **Completo:** `lib/features/chronometer/chrono_weather.dart` y `test/features/chronometer/chrono_location_test.dart`.
- **Lo previo:** `360_UBICACION_CLIMA_20261211.md` y `TRABAJO_20261212.md`. El 12-Dic, Luis vio que en el A34 el clima «tarda unos segundos».
- **El plugin:** en `geolocator_android 5.3.0`, `FusedLocationClient.buildLocationRequest` asigna la prioridad según la precisión. Con el permiso aproximado, la precisión media no usa GPS.
- **Las tres fuentes:**
  - **eAuction 2.0:** el mismo `chrono_weather.dart` (traspaso del 11-Dic, sin aplicar).
  - **La 2.3.1:** precisión media, 10 s, sin respaldo de la última conocida.
  - **El droplet:** no aplica, porque `GET /v2/weather` solo recibe el punto.
- **Solo se buscó:** quién más llama a `current()`. Solo lo llama `ChronoWeather._load`.

## Causa

- **La regla del 11-Dic:** la última conocida se usaba al instante solo si tenía 10 minutos o menos. Si era más vieja, se esperaba la ubicación de ahora hasta 15 s, y solo si se cortaba se usaba la conocida de hasta 2 horas.
- **En el A34, la ubicación de ahora casi nunca llega en 15 s** con el permiso aproximado. El usuario esperaba 15 s para terminar con el mismo punto de 13 minutos.
- **En el iPhone,** la última conocida casi siempre tiene menos de 10 minutos. Por eso allí es rápido.

## Cambio (Luis: «Sí, haz el 360 y impleméntalo»)

| Última conocida | Antes | Ahora |
|---|---|---|
| 10 min o menos | Al instante | Igual |
| De 10 min a 2 h | Espera la de ahora, hasta 15 s; si se corta, usa la conocida | **Al instante, con la conocida**; la de ahora se busca por detrás para la próxima vez |
| Más de 2 h, o ninguna | Espera la de ahora, hasta 15 s; si se corta, sin clima | Igual |

- **Una sola búsqueda a la vez:** la de detrás y la que se espera comparten la misma.
- **La que llega por detrás se recuerda en la app** (`_found`). En Android, la última conocida del sistema no siempre se pone al día con ella. La próxima vez se usa la más nueva de las dos.
- **El log** dice «se usó la última conocida de hace N min» o «sin respaldo».

## Escenarios

- **Con la app en segundo plano:** no se busca (regla del 11-Dic, `_weatherTick`). La búsqueda de detrás solo nace con la app a la vista.
- **Sin red:** la ubicación no usa la red de la app. El reintento del clima sigue con el punto ya sabido.
- **Sin permiso o con la ubicación apagada:** no se llega a `current()`. No cambia nada.
- **El gasto de batería:** como mucho una búsqueda de 15 s cada 10 minutos, porque `ChronoWeather` guarda el punto 10 minutos. Es lo mismo que antes, pero sin hacer esperar a nadie.
- **Perfiles:** el clima no depende del perfil.
- **iOS:** igual en la práctica.

## Resuelto por precedente

- **El límite de 2 horas y el redondeo de ~1,1 km:** salen del 360 del 11-Dic, aprobado por Luis.
- **Los 15 s y la precisión media:** no cambian.

## Abierto

- **Nada.** eAuction tiene el mismo código: queda un apéndice en su traspaso del 11-Dic, para que Luis decida allá.

## Implementado

- **El código:** `chrono_weather.dart` (`_searchNow`, `_found` y `_newest`).
- **Las pruebas:** `chrono_location_test.dart` gana 2 pruebas y ajusta 2. Una conocida de 13 minutos se usa al instante, y la que llega por detrás sirve la próxima vez. Mientras va una búsqueda no se enciende otra.
- **Respaldos:** `backups/*.backup_20261216_ubicacion_al_instante`.
- **Resultado:** analyze limpio y 566 de 566.
- **Prueba de Luis en el A34:** el clima debe salir apenas se abre el cronómetro, aunque la última ubicación tenga más de 10 minutos.

## Arreglo del 18-Dic: la búsqueda trabada (traspaso de eAuction)

- **El aviso:** `docs/HANDOFF_BUSQUEDA_TRABADA_CLIMA_20261218.md`, de la sesión de eAuction al aplicar el apéndice del 16-Dic.
- **El defecto:** si `getCurrentPosition` fallaba en el acto, el `finally` limpiaba `_search` antes de que `??=` guardara la búsqueda. La búsqueda fallida quedaba guardada, y no se volvía a buscar mientras la app siguiera abierta.
- **El riesgo real:** con `geolocator_android 5.3.0` no pasa hoy, porque su `getCurrentPosition` es `async` y nunca falla en el acto. Aun así, el código era frágil.
- **El arreglo** (Luis: «Sí, aplica el arreglo de la búsqueda trabada»), igual al de eAuction: `_searchNow() => _search ??= _locateNow().whenComplete(() => _search = null)`.
- **La prueba nueva:** una falla en el acto y luego un punto. Falla con el código anterior y pasa con el nuevo.
- **Resultado:** analyze limpio y 567 de 567. Respaldos en `backups/*.backup_20261218_busqueda_trabada`.
