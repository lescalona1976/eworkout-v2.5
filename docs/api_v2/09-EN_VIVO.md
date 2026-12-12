# API 2.0: la transmisión en vivo (`/v2/live`)

Fase 7. El 360 está en `sesiones/360_EN_VIVO_20261212.md` y la maqueta aprobada en `sesiones/maqueta_en_vivo_entrega1_20261212.html`. Decisiones: doc 01, 12-Dic.

**En una línea:** el teléfono que cronometra manda siempre la foto completa del cronómetro, y quien mira la pide cada 2 segundos. La transmisión **nunca crea ni cambia un trabajo**: el trabajo lo guarda el teléfono, como siempre.

## 1. Fuentes leídas

- **El droplet:** `workout_stream.controller.js`, completo, y las cifras de producción (en el 360). Las rutas del API 1 (§ 5) salen de `workout.routes.js` en la copia de la Mac.
- **La 2.3.1:** `chronometer_stream_provider.dart` (líneas 120 a 560) y el inventario `inventario_231/02_cronometro.md`.
- **eAuction 2.0:** no tiene un cronómetro en vivo. Se copia su mecanismo de subidas, que ya usa la 2.5.
- **La 2.5, app:** completos `chronometer_controller.dart` y `file_uploads.dart` (hasta la línea 420); por partes `chronometer_screen.dart` (el borrador y el guardado). De ahí sale qué sabe el teléfono mientras corre.

## 2. El contrato

Todo con sesión: la identidad sale del token. Los esquemas son estrictos: una clave de más da 400.

| Ruta | Quién | Qué hace |
|---|---|---|
| `PUT /live/:id` | quien cronometra | Crea (201) o actualiza (200) con la foto completa. Al crearla, avisa |
| `POST /live/:id/end` | quien la creó | La cierra y deja los ids de los trabajos |
| `GET /live` | todos | Las que puedo ver ahora, también la mía |
| `GET /live/:id` | quien ve algún caballo | Lo que pide el visor cada 2 s. También anota que sigo mirando |
| `POST /files/uploads` y `/complete`, con `purpose: "live"` e `idLive` | quien la creó | Sube una foto o una nota de voz |
| `POST /workouts/:id/files/from-live` | quien edita el trabajo y creó la transmisión | Pasa al trabajo un archivo que ya subió en vivo |

### 2.1 `PUT /live/:id`

El `id` lo genera el teléfono.

```json
{ "seq": 7, "phase": "running", "distance": "05 Furlongs", "surface": "Dirt", "customColor": "4292518432",
  "elapsedMs": 24600, "laps": [12.4, 24.5],
  "horses": [{ "idHorse": "…", "idScheduled": "…" }],
  "weatherData": { "temperature": 22 }, "comments": "Va suelta", "isVisibleComments": 1 }
```

- **La foto es completa:** lo que no viene queda vacío. Un envío perdido lo repone el siguiente.
- **`seq` siempre crece.** Una foto vieja o repetida responde 200 con `applied: false` y no cambia nada. El teléfono tiene que guardar el último número para seguir desde ahí si el sistema cierra la app.
- **`phase`:** `ready`, `running` o `stopped`.
- **`distance`** es la salida, con los valores del trabajo. **`laps`,** los acumulados en segundos, como en `PUT /workouts/:id`, hasta 30.
- **`horses`:** de 1 a 20, en el orden del cronómetro. `idScheduled` es el agendado que se está ejecutando, si lo hay.
- **Cuándo mandarla:** en cada cambio y cada 10 segundos.

**Responde:** `{ id, seq, applied, notified, audience, viewers }`.
- `notified`: a cuántos se avisó con este envío («Avisamos a 4 personas»).
- `audience`: cuántas personas pueden verla.
- `viewers`: cuántas la están mirando (el número del botón).

| Error | Cuándo |
|---|---|
| 409 `LIVE_NO_AUDIENCE` | Al encender, nadie más tiene acceso a esos caballos. No se crea nada; la app ofrece compartir el caballo |
| 403 `FORBIDDEN`, 403 `ACCESS_BLOCKED`, 404 `HORSE_NOT_FOUND` | Soy Guest, estoy bloqueado o el caballo no es mío |
| 409 `LIVE_ENDED` | Ya se cerró. Para volver a transmitir, otro `id` |
| 404 `LIVE_NOT_FOUND` | Ese `id` es de otra persona |

**Si a la mitad pierdo un caballo,** ese se suelta y los demás siguen. Sin ninguno, el error de arriba.

### 2.2 `POST /live/:id/end`

`{ "reason": "saved" | "stopped" | "discarded", "workouts": [{ "idHorse", "idWorkout" }] }`. Responde `{ ended }`: falso si ya estaba cerrada.

- **`saved`:** guardó. Es la única que lleva `workouts`. **Puede llegar antes que el trabajo.**
- **`stopped`:** dejó de transmitir y sigue cronometrando. Si después guarda, se manda `saved` y quienes miraban reciben el trabajo.
- **`discarded`:** borra las fotos y notas de la transmisión.

### 2.3 `GET /live` y `GET /live/:id`

`GET /live` responde `{ data: [live] }`. `GET /live/:id` responde `{ live, files, viewers }`.

```json
{ "live": { "id": "…", "mine": false, "createdBy": "…", "createdByName": "Iván Solís", "registerDate": "…Z",
    "status": "live", "endReason": null, "endedAt": null, "seq": 7, "phase": "running",
    "distance": "05 Furlongs", "surface": "Dirt", "customColor": "…",
    "elapsedMs": 26700, "signalAgeMs": 2100,
    "laps": [{ "lap": 1, "timeMs": 12400, "totalMs": 12400, "speedMph": 36.071 }],
    "weatherData": { }, "comments": "Va suelta", "isVisibleComments": 1,
    "horses": [{ "idHorse": "…", "name": "Luna Tormenta", "sire": "…", "dame": "…", "gender": "mare", "color": "…",
                 "media": [], "idScheduled": null, "idWorkout": null, "saved": false }] },
  "files": [{ "key": "app/…/live/….jpg", "type": "image/jpeg", "filename": "https://…", "uploadedAt": "…Z" }],
  "viewers": 3 }
```

- **El reloj:** `elapsedMs` ya viene adelantado a esta respuesta: el de quien cronometra más lo que pasó desde que llegó, medido por la base. Así arranca bien aunque se entre a la mitad.
- **Sin señal:** `signalAgeMs` es lo que pasó desde la última foto. Al minuto, el visor lo dice. A los 10 minutos responde `status: "ended"` con `endReason: "timeout"`, pero no se escribe en la base: si el teléfono vuelve, la transmisión sigue, sin avisar otra vez.
- **El final:** cada caballo trae su `idWorkout`. `saved` dice si ese trabajo ya está en la nube y se puede abrir.
- **Los mirones:** cuentan quienes preguntaron en los últimos 15 segundos, menos quien transmite.

**Qué ve cada uno.** El permiso se revisa en cada consulta:
- **miran** Owner, Trainer y Guest. El bloqueado, el suspendido y el ajeno reciben 404 `LIVE_NOT_FOUND`, igual que si no existiera;
- cada persona ve **solo los caballos a los que tiene acceso**. Los demás ni se mencionan;
- el comentario privado llega vacío, menos a quien lo escribió.

### 2.4 Las fotos y las notas de voz

1. **En vivo:** suben con `purpose: "live"`, cada una apenas se toma, por su propia cola y después de los lapsos. `complete` las deja en `files`.
   - Fotos jpg, png y webp, hasta 25 MB; notas m4a, hasta 50 MB; 60 por transmisión. **El video no va en vivo.**
2. **Al guardar:** por cada archivo y cada trabajo, la cola pide `POST /workouts/:id/files/from-live` con `{ idLive, key, audience, moment }`. El servidor **copia** el archivo y lo anota en el trabajo.
   - Es una copia por trabajo: si varios compartieran el archivo, borrarlo en uno lo borraría en los demás.
   - Repetirla no duplica.
   - 404 `WORKOUT_NOT_FOUND`: el trabajo todavía no subió; la cola espera, como hoy.
   - 404 `FILE_NOT_FOUND` o `LIVE_NOT_FOUND`, o 409 `LIVE_ENDED` si se descartó: se sube como siempre.

**Cambio frente al 360:** ahí la copia la hacía el servidor al cerrar. La pide la cola del teléfono porque el cierre puede llegar antes que el trabajo. Para el usuario es lo mismo.

### 2.5 El aviso

- **Uno por persona en toda la transmisión,** aunque después se agregue otro caballo suyo. Si el caballo nuevo trae a alguien más, se le avisa solo a esa persona.
- **No** se avisa a quien ya entró a mirar, ni cuando el trabajo ya se detuvo.
- **Solo a la 2.5:** la 2.3.1 no puede abrirla.
- **No queda en la bandeja ni suma al número del ícono.**
- **Caduca a los 10 minutos:** a un teléfono apagado no le llega tarde.
- `data`: `{ typeElement: "live", idLive, idHorse, horseName, phase, startedBy, startedByName }`. Con `phase` la app elige «está por cronometrar» o «está cronometrando».

## 3. La migración 006 (`migrations/006_live.sql`)

Cuatro tablas nuevas, sin tocar ninguna que exista:

| Tabla | Qué guarda |
|---|---|
| `live` | La última foto completa |
| `livehorse` | Sus caballos, con su agendado y su trabajo |
| `liveviewer` | A quién se le avisó y quién mira |
| `livefile` | Las fotos y notas de voz |

**Borrar un caballo o una cuenta** se lleva sus filas por llaves foráneas en cascada. Funciona también cuando borra el API 1, que no conoce estas tablas. Por eso no hubo que tocar `horses.repository.ts` ni `me.repository.ts`.

## 4. Límites conocidos

- **Los archivos de la transmisión quedan en Spaces** después de guardar, junto a su copia en el trabajo. Mientras viva la 2.3.1 el borrado está apagado (`SPACES_DELETE_ENABLED`). `livefile` conserva la lista para limpiarlos el día que se encienda.
- **Dos teléfonos de la misma cuenta** pueden transmitir a la vez; son dos transmisiones.

## 5. Equivalencia con el API 1

| API 1 (`/api/workout/stream/…`) | API 2.0 | Qué cambia |
|---|---|---|
| `POST start` | `PUT /live/:id` | No crea un trabajo vacío; lleva todos los caballos, no solo el primero |
| `POST :id/lap`, `PUT :id/update` | `PUT /live/:id` | Va la foto completa: un lapso que no llegó se repone solo |
| `POST stop` | `POST /live/:id/end` | Se cierra sola a los 10 minutos sin señal; en producción quedaron 22 abiertas |
| `GET :id/status` | `GET /live/:id` | Revisa el permiso; no entrega el comentario privado |
| `POST :id/guest/join` y `leave` | `GET /live/:id` | Se sabe quién mira, no es un contador que se descuadra |

No hay comparación con cifras contra el API 1: ninguna ruta devuelve lo mismo.

## 6. Certificación

Todo el 12-Dic, contra `echronometer_test`:

| Prueba | Resultado |
|---|---|
| `scripts/check-006.mjs` | en seco 6/6, aplicada, verificación 8/8; la forma de las demás tablas no cambió |
| `npm run check` | 232/232, 20 de ellas nuevas |
| `scripts/certify-live.mjs`, con el almacén de archivos simulado | 80/80; limpieza completa y lo de los demás sin cambio |
| `scripts/certify-live.mjs --spaces`, contra el bucket real, solo en `app/qa-v2/` (con el sí de Luis) | 83/83: subir, abrir por su enlace, copiar al trabajo y abrir la copia; 4 archivos borrados, quedan 0 |
| `scripts/certify-workouts.mjs` (se movieron sus esquemas) | 219/219 |
| Postman, `scripts/postman-e2e.mjs` | 84/84, con las 7 nuevas (57.7 a 57.13); colección publicada |

**Tiempos por el túnel, mediana de 5:** `PUT` 1 479 ms y `GET` 861 ms. Cada ida a la base cruza el túnel; en el droplet la base está al lado.

En producción, al desplegar y con el sí de Luis: la 006, con la 005 y la 005b.
