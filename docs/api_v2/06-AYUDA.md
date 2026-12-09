# API 2.0: la ayuda «?» (`GET /v2/help`)

Decidido por Luis el 9-Dic-2026 (doc 01, «sí a todo, endpoint en el API y arregla el 12»). El 360 está en
[sesiones/360_AYUDA_20261209.md](../sesiones/360_AYUDA_20261209.md).

## 1. Fuentes leídas

- **API 1, en el droplet:** `help.routes.js` y `help.controller.js`, completos. El homólogo es `GET /api/help/fetchallhelp`.
- **Producción, solo lectura:**
  - la tabla `help`: 16 filas y 8 columnas;
  - los videos de `/home/lescalona/api_echronometer/assets/help/videos`: 28 archivos, 14 por idioma.
- **`echronometer_test`:** la misma tabla, con las mismas 16 filas.
- **La 2.3.1:** `help_provider.dart`, `mdl_help.dart` (`isValidHelp`) y `help_page.dart`.

## 2. El contrato

`GET /v2/help` es **público, sin sesión**, como el del API 1, porque el login y el registro tienen su «?». Tampoco pide la versión de la app.

Responde siempre **200**:

```json
{
  "videoBaseUrl": "https://api.echronometer.gelfensteinfarm.com/assets/help/videos",
  "help": [
    {
      "id": 2, "position": 0,
      "titleEs": "Regístrate / Crea una cuenta", "titleEn": "Sing up / Create an account",
      "descriptionEs": "", "descriptionEn": "",
      "fileEs": "2_singup_es.mp4", "fileEn": "2_singup_en.mp4"
    }
  ]
}
```

- **Los nombres son los de la columna:** `titleEs`, `fileEn`, etc. Los textos nulos salen como `""`.
- **`videoBaseUrl`:** los videos siguen donde los sirve el API 1. La app arma `videoBaseUrl/fileEs` o `videoBaseUrl/fileEn`.
  - Viene de `HELP_VIDEOS_BASE_URL`; sin esa variable, se usa la dirección de arriba.
  - Cuando se graben los videos nuevos, basta con cambiar el archivo o la fila. No hace falta otra versión de la app.
- **El orden:** por `position` y, a igual posición, por `id`.
- **Qué filas se descartan:**
  - las que no tienen archivo en ningún idioma;
  - las que repiten la misma pareja `fileEs`/`fileEn` de una fila anterior en ese orden. Es la fila 12, que repite la 11 (decisión del 9-Dic: la fila no se toca en producción mientras la 2.3.1 esté en las tiendas).
- **La fila `id 0` sí sale** (Inicia sesión). La 2.3.1 la perdía porque `isValidHelp` exige `id > 0`.
- **Sin filas, `help: []`,** no 404: la app guarda la última lista y no debe tomar una lista vacía como un error.
- **`Cache-Control: public, max-age=300`:** es contenido público que cambia muy poco.
- **Errores:** 500 `INTERNAL_ERROR`, con la forma de siempre (`{ error: { code, message } }`).

## 3. Equivalencia con el API 1

| | API 1 `GET /api/help/fetchallhelp` | API 2.0 `GET /v2/help` |
|---|---|---|
| Sesión | no | no |
| Consulta | `SELECT` de las 8 columnas `ORDER BY position` | la misma, con `ORDER BY position, id` |
| Filas | las 16 | 15: sin la fila 12, que está repetida |
| Tabla vacía | 404 `No help content available` | 200 `help: []` |
| Forma | `{ success, message, data, total }` | `{ videoBaseUrl, help }` |
| Dónde están los videos | lo sabe la app (`helpVideosUrl`) | lo dice el API |
| Error | 500 con `error.message` fuera de producción | 500 `INTERNAL_ERROR`, sin detalles |

**Cifras de producción** (9-Dic-2026, 5 llamadas desde la Mac al API 1): 200, 3.219 bytes, de 459 a 507 ms. Las del API 2.0 están en la certificación (§5). No son comparables mientras el 2.0 corra en la Mac; se repiten al desplegar.

## 4. Lo que hace la app con esto (tramo de la ayuda)

- Abre cada pantalla por **`id`**, nunca por la posición: Login 0, Regístrate 2 (también Verificar correo), Recuperar 1, Cronómetro 3, Lista de trabajos 7 (el 6 no existe), Carrusel 7, Caballos 10, Ficha y formulario 11, Calendario 13, Perfil 14, Más y Ajustes 15. Tendencias, sin video.
- **El video 6** (`6_workout_list_*.mp4`) **no existe en el droplet:** los dos idiomas dan 404. La fila sale en la lista igual; la app no la usa hasta que Luis grabe el video.

## 5. Certificación (`scripts/certify-help.mjs`, 9-Dic-2026): 12/12

Corre contra `echronometer_test` por el túnel desde la Mac, y compara con el API 1 en producción.

| Comprobación | Resultado |
|---|---|
| 200 sin sesión | 3.028 bytes, de 128 a 239 ms en 5 llamadas. Al API 1, 3.219 bytes y 459-544 ms |
| `Cache-Control` y `videoBaseUrl` | `public, max-age=300` y la dirección del API 1 |
| Filas | la tabla tiene 16; el API devuelve 15, sin la 12. La 11 y la `id 0` salen |
| Columnas | el orden por posición, las 8 columnas con su nombre y ningún `null` |
| Igual al API 1 | las mismas 15 filas, campo por campo, y cada archivo es el de su fila |
| Videos | 28 de 30 responden; faltan solo `6_workout_list_es.mp4` y `_en.mp4` (404) |
| `/help/<otra cosa>` | el 404 de siempre |

**Pruebas:** `tests/help.test.ts`, 4: descarta la 12 y las filas sin archivo, sale la `id 0`, el orden y la consulta, la lista vacía y el 500 sin detalles. `npm run check` limpio, con 188/188.

**Postman:** «0.1 La ayuda de cada pantalla, sin sesión (200)». De punta a punta, 68/69. La única que falla es la **29**, «Subir la foto: sin almacenamiento todavía (503)», y ya fallaba antes de este cambio: desde el tramo de archivos hay almacenamiento y la subida responde 201. Hay que actualizarla.

**Para desplegar:** nada nuevo en la base. `HELP_VIDEOS_BASE_URL` es opcional.
