# 360 del despliegue del API 2.0 en producción (13-Dic-2026)

Pedido de Luis: «Sí, empieza con el 360 del despliegue». El análisis (§ 1 a 10) fue solo de lectura. **Lo que se ejecutó después, con el sí de Luis, está en § 11.**

## 1. En pocas palabras

- **Se puede desplegar sin parar la 2.3.1.** El API 1, el panel y los teléfonos de hoy siguen igual.
- **Va en dos fases,** como eAuction: primero el servidor contra la base de copia; después, la base de producción.
- **La base es pequeña** (29 MB, 18.293 lapsos en la tabla más grande). Las migraciones son aditivas y se ensayan en una copia el mismo día.
- **Los scripts están escritos** y probados hasta donde se puede sin escribir en el droplet (§ 8).
- **Cuatro preguntas para Luis** en § 10.

## 2. Qué se leyó

| Completo | Solo buscado |
|---|---|
| Las 10 migraciones del API 2.0; `config.ts`, `index.ts`, `db.ts`, `push.ts` y la parte de `auth.service.ts` hasta el cambio de correo | Las sentencias que escriben, en el API 1 y en el panel PHP |
| El plan 16 de eAuction y sus scripts `v2-phase1`, `v2-phase2` y `v2-update` | El importador inicial de la 2.3.1 (qué columnas lee) |
| El sitio de nginx de eWorkout | El resto de los documentos `api_v2/`, por «despliegue» y «producción» |
| La estructura de `echronometer`: columnas, índices, llaves, triggers y el procedimiento que escribe | |

## 3. La base

Producción: MySQL 8.0.42, 854 usuarios, 499 caballos, 559 accesos, 3.599 trabajos, 18.293 lapsos.

| Migración | Qué hace | Toca filas existentes |
|---|---|---|
| 001 | 8 tablas de acceso, `accesslog.deviceId` | No |
| 002 | Columnas e índices en `horse`, `userhorse` y `sharehorse`; una sola fila por usuario y caballo; `sync_tombstone` | Llena `firstAccessAt` y `accessChangedAt`, que son nuevas |
| 003 | Columnas e índices en `workout`, `userhorseworkout` y `shareworkout`; `workoutcomment` | No |
| 002c/003c | `updatedAt` sale de la última fecha real de cada fila | Solo esa columna nueva |
| 002b, 003b | 10 triggers, con root | No |
| 004 | `workout.utcOffset` | No |
| 005 | `notification.archivedAt` y 2 índices | No |
| 005b | Los 269 avisos viejos quedan leídos | **Sí:** `status` de 0 a 1 (aprobado el 11-Dic) |
| 006 | 4 tablas del en vivo | No |

**Comprobado en producción, en lectura:**
- No hay nada de la 2.0 ya aplicado.
- No hay accesos repetidos, así que la regla única de `userhorse` entra.
- No hay transacciones abiertas.

**El riesgo real es un bloqueo, no el tamaño.** El servidor espera una tabla ocupada hasta un año. Un `ALTER` que espere deja haciendo cola detrás a toda la 2.3.1. El script espera 10 segundos como mucho, se aparta 5 y repite, hasta 6 veces. Cada sentencia entra entera o no entra.

## 4. Convivencia

| Quién | Qué pasa |
|---|---|
| **API 1** | Sus INSERT llevan la lista de columnas: las nuevas no le estorban. Ninguna de sus sentencias choca con un trigger. Sus mismas sentencias, sobre una base migrada: 7 comprobaciones de 7 |
| **Panel PHP** | Escribe en `user`, `horse`, `workout`, `notification` y `accesslog`, con columnas con nombre. Los triggers suben la versión y anotan lo que borra |
| **2.3.1** | Recibe algunas columnas de más en el JSON. El importador inicial lee campo por campo y las ignora |
| **Compartir dos veces el mismo caballo** | Actualiza la fila en lugar de duplicarla |
| **Borrar la cuenta desde la 2.3.1** | Se lleva lo suyo de las tablas nuevas, por las llaves en cascada |
| **`/api/migration/clean` del API 1** | Apaga las llaves: dejaría filas sueltas en las tablas nuevas. Es el agujero ya anotado en el doc 04 |
| **Bajas dobles** | Una baja hecha por el 2.0 queda anotada dos veces (la suya y la del trigger). El teléfono lo tolera. Se corrige después, sin prisa |

**Avisos a gente real.** En producción, un trabajo creado con la 2.5 avisa de verdad a quien tenga el caballo, también con la 2.3.1. Las pruebas van con caballos que solo compartan Luis, Karelis e Iván.

## 5. Lo que cambia respecto a eAuction

1. **La fase 1 no puede salir a internet en modo prueba.**
   - En ese modo, «Reenviar código» devuelve el código de 6 cifras en la respuesta, y no pide la clave.
   - Cualquiera que sepa el correo de un cliente sin verificar (563 cuentas en producción) entraría a sus datos de la copia.
   - Por eso la fase 1 va en modo producción, contra la copia, con correo y push apagados. Comprobado: así el código no sale.
2. **Secretos nuevos al pasar a producción.** La copia y producción tienen los mismos ids de usuario. Un token de la fase 1 no debe valer en la fase 2.
3. **El usuario de MySQL lleva lo justo:** leer, agregar, cambiar y borrar filas. Las sentencias del API 1, triggers incluidos, funcionan con esos permisos.
4. **Los teléfonos de prueba se reinstalan.**
   - Guardan datos y la marca de sincronización de `echronometer_test`.
   - Si solo se cambia la dirección, esos datos de prueba pueden mezclarse con los de producción o subir a ella.
   - Antes de apuntar a producción: **borrar la 2.5 del teléfono e instalarla de nuevo.** Lo probado se queda en la copia.

## 6. El servidor

| | |
|---|---|
| Carpeta y proceso | `~/api_echronometer_v2`, PM2 `api_echronometer_v2`, con el Node 24.22.2 que ya usa eAuction 2.0 |
| Puerto | 4400, solo en 127.0.0.1. Está libre |
| Recursos | 3,9 GB de memoria disponible (eAuction 2.0 usa 140 MB) y 22 GB de disco |
| Dirección | `https://api.echronometer.gelfensteinfarm.com/v2/`. Es la que ya trae la app; hoy da 404. El certificado es el mismo |
| nginx | `scripts/droplet/nginx_v2_echronometer.sh`, **lo ejecuta Luis con sudo**. Agrega un bloque y no quita ninguna línea |

**Variables, sin valores:**

| Variables | De dónde salen |
|---|---|
| `JWT_SECRET`, `EMAIL_CODE_SECRET` | Nuevas en cada fase. Las de producción nacen en el droplet |
| `DB_USER`, `DB_PASSWORD` | Fase 1: el usuario de la copia. Fase 2: `eChronometerV2`, cuya clave nace en el droplet |
| `SPACES_KEY`, `SPACES_SECRET` | La llave propia del 2.0 (9-Dic). Carpeta `app/qa-v2/` en la fase 1 y `app/` en la fase 2. El borrado sigue apagado |
| `OPENWEATHER_API_KEY` | La de eAuction 2.0 (Luis, 9-Dic) |
| `IPGEOLOCATION_KEY` | La de eAuction 2.0, en el droplet |
| `SMTP_*`, `MAIL_FROM` | La cuenta del API 1. El nombre pasa a «EQUITIME CHRONOMETER» |
| `ADMIN_SIGNUP_BCC`, `SUPPORT_BCC` | Las mismas copias del API 1 |
| `FIREBASE_SERVICE_ACCOUNT_PATH` | El archivo que ya usa el API 1 |

Al rotar credenciales, la de Firebase es compartida y la del correo queda en dos sitios: se cambian a la vez en los dos API.

## 7. Los pasos

Cada uno tiene su ensayo en seco y lleva el sí de Luis antes de aplicarse.

**Fase 1: el servidor, contra la copia**
1. `scripts/deploy/v2-phase1.sh`: instala y enciende el 2.0 en el 4400.
2. Luis, con sudo: `nginx_v2_echronometer.sh`.
3. Comprobar desde fuera: `/v2/health`, las páginas legales y que el API 1 siga respondiendo.

**Fase 2: producción** (`scripts/deploy/v2-phase2.sh <paso>`)
1. `upload`: copia el script de las migraciones y compara el md5.
2. `backup`: respaldo completo de `echronometer`.
3. `rehearse`: las 10 migraciones en `echronometer_ensayo`, hecha con ese respaldo. Compara la estructura con la certificada y los datos viejos, uno por uno. Da también el tiempo real.
4. `migrate`: lo mismo en producción. No arranca sin el respaldo y el ensayo de hoy.
5. `limits`: Luis y Karelis, 2 aparatos; Iván, 3. Las tres cuentas existen y están activas en producción.
6. `dbuser`: el usuario de MySQL.
7. `env`: el 2.0 pasa a producción, con correo y push.
8. `rehearse-drop`: borra la copia del ensayo.

**Después:** Luis reinstala la 2.5 y prueba: entrar, sus caballos, un trabajo, una foto, un aviso y el en vivo sin señal. Al final, la importación en un teléfono con la 2.3.1 de la tienda.

**Cuándo:** el uso se concentra entre las 5 y las 8 de la mañana (hora de Costa Rica), sobre todo sábado y domingo. En 60 días no se guardó ningún trabajo entre las 8 de la noche y las 2 de la madrugada.

## 8. Qué está probado y qué no

**Probado,** en un MySQL temporal de la Mac (9.2), con la estructura real de producción y datos inventados:
- las 10 migraciones en orden, con una estructura final igual a la de `echronometer_test`;
- los datos viejos, idénticos antes y después en las 9 tablas (salvo los avisos leídos);
- una tabla ocupada 18 segundos: espera, repite y termina;
- un archivo cambiado, sin respaldo, sin ensayo o ya aplicado: no arranca;
- quitar los triggers;
- el 2.0 en modo producción con el usuario de MySQL mínimo.

**En el droplet, en seco y solo lectura:** la fase 1 completa; de la fase 2, `backup`, `limits`, `dbuser` y `env`. El cambio de nginx, sobre una copia del sitio.

**Sin probar hasta que Luis diga que sí:** `npm ci` y PM2 en el droplet, el tiempo real de las migraciones, `rehearse` y `migrate` con MySQL 8.0 y datos reales, un correo y un push de verdad.

## 9. Volver atrás

| Si falla | Qué se hace | Qué se pierde |
|---|---|---|
| El 2.0 | `stop-api`, o `rollback` al `.env` de la fase 1 | Nada: la 2.5 sigue guardando en el teléfono |
| El API 1, por un trigger | `undo-triggers` | Mientras falten, la 2.5 no se entera de lo que cambia la 2.3.1 |
| nginx | Restaurar su respaldo y recargar | Nada |
| La base entera | Restaurar el respaldo. **Último recurso** | Lo guardado desde el respaldo |

Las columnas y las tablas nuevas no se quitan: no estorban.

**Resuelto por precedente**

| Punto | Se aplica | Fuente |
|---|---|---|
| Dos fases, mismo Node, PM2 sin nodemon, usuario sin root, nginx por Luis | Igual | eAuction, plan 16 |
| Ranuras bloqueando desde el primer día | Igual | Doc 01, 7-Dic y 10-Dic |
| Copias ocultas de altas y soporte | Las mismas del API 1 | Doc 01, 7-Dic |
| Archivos en el mismo bucket, sin borrar | Igual | Doc 01, 8-Dic; 04-TRABAJOS, 4.5 |
| Página `/w/:código` y enlaces del sistema | Antes de publicar en tiendas, no antes de desplegar | Doc 12, 12-Dic |

## 10. Abierto, para Luis

1. **¿Las dos fases el mismo día?** Recomiendo que sí: la fase 1 solo comprueba el servidor, sin teléfonos. La fase 2, en la tarde o la noche.
2. **Los 8 usuarios que solo están en la base v1.** Se decidió copiarlos (7-Dic), pero en producción siguen faltando. Recomiendo hacerlo en la fase 2, con el script de ese día. Sin eso, no pueden entrar en la 2.5.
3. **La llave de ipgeolocation de eAuction.** Da la ciudad de cada entrada. Recomiendo compartirla, como la del clima.
4. **Permisos de archivos del API 1.** Su `.env`, sus copias, la cuenta de Firebase y dos llaves de Apple los puede leer cualquier usuario del servidor. Recomiendo cerrarlos (`chmod 600`): el API 1 corre con su mismo dueño. Además, su usuario de MySQL tiene permisos de administrador sobre todas las bases. Eso va con la rotación de credenciales.

## 11. Ejecutado (13-Dic, 12:38 a 12:40)

Luis aprobó las recomendaciones y pidió ir directo a producción. El 2.0 nació mirando a la copia unos minutos, cerrado a internet, y pasó a producción al terminar las migraciones.

| Paso | Resultado |
|---|---|
| Actividad antes de empezar | Nadie en la 2.3.1 desde el 11-Dic; ninguna transacción abierta |
| API 2.0 en el 4400 | Encendido; el API 1 respondió igual |
| Respaldo | `~/backups/echronometer_full.backup_20261213_antes_del_api2.sql.gz` (2,3 MB, 24 tablas) |
| Ensayo con datos reales | 10 migraciones en 1 s; estructura igual a la certificada; datos viejos idénticos; API 1, 7 de 7 |
| Migraciones en producción | 1 s; estructura igual a la certificada; datos viejos idénticos en las 9 tablas |
| Ranuras | 3 excepciones |
| Usuarios de la v1 | 8 copiados (854 → 862), con otro respaldo completo antes (`…_para_test`, ya migrado) |
| Usuario `eChronometerV2` | Leer, agregar, cambiar y borrar filas; nada más |
| Paso a producción | Base, correo y Firebase responden. No se envió ningún correo ni aviso |
| Permisos del API 1 | 9 archivos a 600, también `nodemailer.js` y su copia. El API 1 sigue respondiendo |
| Copia del ensayo | Borrada |

**Hallazgo al ejecutar:** para cargar la copia hay que abrir unos segundos `log_bin_trust_function_creators`, como el 7-Dic. Agregado al script; quedó otra vez en 0.

**nginx:** aplicado por Luis (respaldo `…backup_20261213_134604_v2`) y comprobado desde fuera a las 12:46. `/v2/health` y las páginas legales, 200; lo privado sin sesión, 401; una versión vieja, 426; los archivos ocultos, 403; el puerto 4400 no se alcanza desde internet. El API 1, sus enlaces y sus páginas, 200.

**Falta:** Un correo, un push y una sesión reales, con la prueba de Luis. `~/api_eauction/.env` también lo puede leer cualquier usuario del servidor: no se tocó, es de eAuction.
