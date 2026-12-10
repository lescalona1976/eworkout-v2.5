# API 2.0: el clima del cronómetro (`GET /v2/weather`)

Fase 2 del cronómetro. Maqueta aprobada: `sesiones/maqueta_clima_entrega1_20261209.html`; 360: `sesiones/360_CLIMA_20261209.md`;
decisiones: doc 01, 9-Dic («el clima, tal cual eAuction» y «El clima, fase 2»).

## 1. Fuentes leídas

- **eAuction 2.0, completos:** `src/modules/weather/*`, `src/shared/weather.ts` y `tests/weather.test.ts`. Se copiaron con sus nombres. Solo cambia quién puede pedirlo (§ 2).
- **La 2.3.1:** el inventario `inventario_231/02_cronometro.md`, que leyó completo `weather_service.dart`. El teléfono llama directo a OpenWeatherMap con la llave dentro de la app. Convierte el viento de m/s a km/h, el rumbo a 8 puntos y el código a 16 condiciones.
- **El droplet (solo lectura):** `api_echronometer` no tiene ruta de clima. La llave existe en el `.env` de `api_eauction_v2`; solo se contó, sin leer el valor.
- **La base:** `workout.weatherData`, JSON con 8 claves en 649 trabajos (`lectura_231/lote_12_droplet.md`). El API 2.0 ya lo recibe en `PUT /workouts/:id`, con el esquema estricto de eAuction (`workouts.schema.ts`).

## 2. El contrato

`GET /v2/weather?lat=<−90…90>&lon=<−180…180>`, con sesión (`Authorization: Bearer`).

- **Quién:** cualquier cuenta activa. eAuction pide el permiso de grupo `VIEWCHRONOMETER`; eWorkout no tiene grupos, y cualquiera puede cronometrar sin caballo.
- **La ubicación:**
  - El API la redondea a 2 decimales (unos 1,1 km) antes de preguntar. No la guarda y no la escribe en su registro.
  - La app ya la manda redondeada, para que tampoco quede exacta en el registro de nginx.
- **Caché:** 10 minutos por punto redondeado, en memoria (hasta 500 puntos). Varios cronómetros en la misma pista hacen una sola consulta.
- **Espera:** como máximo 10 s a OpenWeatherMap, como la 2.3.1.

Respuesta `200`:

```json
{
  "temperature": 24.2,
  "humidity": 70,
  "windSpeed": 9.36,
  "windDirection": "NE",
  "condition": "partlyCloudy",
  "visibility": 10,
  "pressure": 1013,
  "recordedAt": "2026-12-09T06:42:10.000"
}
```

Las 8 claves son las de la 2.3.1, en °C, %, km/h, rumbo de 8 puntos, km y hPa. `recordedAt` es la hora local del hipódromo, sin zona, porque la zona sale de OpenWeatherMap.

- `condition` es una de: `thunderstorm`, `drizzle`, `lightRain`, `sleet`, `rain`, `snow`, `mist`, `fog`, `windy`, `clear`, `partlyCloudy`, `cloudy`, `overcast` o `unknown`.
- La app **muestra °F y mph** (doc 01, 9-Dic). El API y la base siguen en °C y km/h.

**Errores:**

| Código | Cuándo |
|---|---|
| 400 `VALIDATION_FAILED` | `lat` o `lon` faltan, no son números, se salen del rango, o hay otro parámetro |
| 401 `UNAUTHORIZED`, `SESSION_KICKED`, `TOKEN_EXPIRED` | sin sesión, como toda ruta con sesión |
| 403 `ACCOUNT_DISABLED` | la cuenta se desactivó |
| 503 `WEATHER_UNAVAILABLE` | falta la llave, OpenWeatherMap rechaza o no responde, o responde incompleto. Mensaje: «The weather is not available right now.» |

**Configuración:**
- `OPENWEATHER_API_KEY` en el `.env`: la misma de eAuction 2.0 (Luis, 9-Dic), copiada sin mostrarla.
- Ya está en el `.env` de la Mac. En el droplet se pone al desplegar.
- Sin llave, el resto del API funciona.

## 3. Equivalencia con el API 1 y la 2.3.1

| | La 2.3.1 (el teléfono, directo) | API 2.0 `GET /v2/weather` |
|---|---|---|
| Dónde vive la llave | dentro de la app (`app_constants.dart`) | solo en el `.env` del servidor |
| Ubicación enviada | exacta, a OpenWeatherMap | redondeada a unos 1,1 km |
| Conversión | m/s × 3,6; 8 rumbos; 16 condiciones; visibilidad en km | la misma (certificada valor por valor, § 5) |
| Consultas | una por teléfono y por arranque | una cada 10 min por punto, para todos |
| Sin red o caído | 10 s y «Clima no capturado» | 10 s y `503`; la app reintenta hasta guardar |
| API 1 | no tiene ruta de clima | — |

## 4. Lo que hace la app con esto (fase 2)

- Pide la ubicación aproximada una vez, sola, con la hoja previa.
- Busca el clima con el cronómetro a la vista, y otra vez si el último tiene más de 10 minutos.
- Al arrancar, el trabajo se queda con el clima de ese momento. Si no lo había, reintenta hasta guardar.
- Lo guarda en `weatherData`, por la cola de siempre, y en el borrador de retomar.
- Lo muestra en °F y mph.

## 5. Certificación (`scripts/certify-weather.mjs`, 9-Dic-2026): 24/24

El módulo real (ruta, servicio y proveedor), con la llave real. Sin escribir nada en la base ni en el servidor.

| Comprobación | Resultado |
|---|---|
| Tres hipódromos (Keeneland, Gulfstream Park, Santa Anita) | 200 en 103-398 ms. Por ejemplo, Keeneland: 6,6 °C, `cloudy`, viento 5,544 km/h N, humedad 79 % |
| Forma | las 8 claves de la 2.3.1, en su orden, con números y textos donde van |
| `recordedAt` | la hora local de cada hipódromo, sin zona: Keeneland 19:43 y Santa Anita 16:43 (a las 18:43 de Costa Rica) |
| Caché | la segunda consulta sale en 1-3 ms, sin volver a OpenWeatherMap |
| Igual a la 2.3.1 | en el mismo momento, el mismo cálculo del teléfono da los mismos valores de temperatura, humedad, viento, rumbo, visibilidad y presión, y la condición del mismo código (803 → `cloudy`, 800 → `clear`) |
| Sin llave / llave mala | 503 `WEATHER_UNAVAILABLE` en los dos |
| Fuera de rango | 400 `VALIDATION_FAILED` |
| `echronometer_test` (solo lectura) | 649 trabajos con clima; los 50 más nuevos tienen las mismas 8 claves (una sola forma), y sus condiciones están en la tabla que traduce la app |

**Pruebas:** `tests/weather.test.ts`, 10:
- las 6 de eAuction (condiciones, rumbos, unidades, caché, fallos y parámetros);
- 4 de la ruta: 200 para cualquier cuenta activa, 401 y 403, 400, y 503 sin llave o con el servicio caído.

En total, 198/198.
