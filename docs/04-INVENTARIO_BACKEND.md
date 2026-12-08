# Inventario del backend

Qué hay hoy del lado del servidor: `api_echronometer` **tal como corre en el droplet** (PM2, puerto 4200), la base
`echronometer`, la base vieja `eWorkout` de la v1 y el panel PHP `/var/www/apps/eworkout`. Leído el 7-Dic-2026,
solo en lectura: el código, desde una copia rsync sin credenciales; la base, por `scripts/prod-read.sh`. No se
escribió nada en producción.

## Partes

| Parte | Contenido | Líneas |
|---|---|---|
| [01_api_codigo.md](inventario_backend/01_api_codigo.md) | Los 37 `.js` del API vivo: arranque, 145 rutas con su llamador, sesión, sincronización, FCM, archivos, transmisión, tendencias, defectos, diferencias con la Mac y lo que el API 2.0 hace distinto | 677 |
| [02_base_y_panel.md](inventario_backend/02_base_y_panel.md) | Esquema exacto (24 tablas, 18 FK, 4 triggers), modelo, calidad de datos con cifras, la base v1, el panel PHP, cambios aditivos y plan de normalización en 20 pasos | 775 |

## En cifras

- **145 rutas.** La 2.3.1 llama 48, otras 2 las usan el correo de verificación y el sitio web, y **91 no tienen
  llamador**. Además, 6 quedan tapadas por otras definidas antes y 3 responden 410.
- **La base:** 3.597 trabajos, 18.283 lapsos, 854 usuarios y unos 28 MB.
  - Solo 242 usuarios ven algún trabajo.
  - El que más ve tiene 991 trabajos y 5.400 lapsos (≈ 1,1 MB): **la descarga completa al cambiar de teléfono es viable**.

## Seguridad: abierto hoy en producción

| Hueco | Fuente | Comprobado |
|---|---|---|
| `/api/migration/*` sin sesión: `clean/:email` borra la cuenta y los datos de cualquiera con las FK apagadas; `migrate` devuelve toda la data de cualquier `userId` | `app.js:166`, `migration.routes.js:24-58` | Sí, en la copia del droplet. El log de PM2 tiene 1.490 líneas de `/migrate` (lo usa la 2.3.1) |
| `POST /api/test/fcm-by-user` sin sesión: push a cualquier usuario | `01_api_codigo.md` § 10 | Por el agente |
| IDOR: con el `idUser` del cuerpo se lee lo de otro (caballos, trabajos, lapsos, notificaciones, 7 tendencias); `deleteAccount` toca tablas ajenas | `horse:226`, `workout:371`, `user:1068-1138, 1924, 2050`, `trend:223` | Por el agente |
| `forgotPassword` cambia la clave sin token, la manda en claro y revela qué correos existen | `user:624-755` | Por el agente |
| JWT de 60 días, renovable sin fin, sin revocación ni atadura al aparato | `middleware/checkauth.js` | Por el agente |
| Panel PHP: la sesión es una cookie que se puede fabricar | `02_base_y_panel.md` § 5.1 | Por el agente |
| 578 contraseñas en md5 y una cuenta bcrypt con clave vacía | base | Por el agente |

## Defectos de fondo que el API 2.0 corrige de raíz

- **No hay transacciones reales:** `START TRANSACTION` va sobre el pool y el ROLLBACK no deshace nada.
- **`PUT /api/workout/:id` ignora los lapsos,** y la cola de la 2.3.1 los manda justo ahí. En la base hay 27
  trabajos ejecutados sin lapsos; falta atribuirlos.
- **Todo borrado es físico y no deja rastro.** Los otros aparatos no se enteran, y borrar al último Owner o Trainer
  se lleva los trabajos de todos.
- **Ninguna tabla tiene un `updatedAt` fiable.** 2.775 trabajos tienen la fecha de la migración de octubre de 2025, y
  `workouttime` no tiene fechas. La sincronización por cambios necesita `updatedAt`, `deletedAt` y `version`.
- **`workout` no tiene llaves foráneas.** Hay 8 trabajos con un creador que ya no existe.
- **Archivos:** la clave es el nombre original y son públicos, así que uno pisa el de otro; el borrado es simulado.
- **El panel PHP escribe directo en 12 tablas,** con borrado físico, y pisa `lastAccessDate`.

## Datos dañados (para el plan de normalización)

- **El 59 % de los trabajos no tiene caballo:** 1.528 llevan el UUID de ceros y 581 van vacíos. En
  `userhorseworkout` hay 1.760 `idHorse` vacíos y 1.200 que no coinciden con su trabajo.
- **El 54 % de los lapsos marca 100 mph o más** (máximo 41.425). Esos lapsos duran 1,5 s de media, así que «un lapso = 200 m» no se cumple en los datos.
  `workout.speed` está vacío en todas las filas.
- **Los lapsos tienen dos formatos:** `Lap nº NN` (14.514) y `NN` (3.749), más 20 vacíos. Además hay 6 tiempos negativos y 512 lapsos duplicados.
- **Corrección a la documentación:** ya **no** quedan tiempos sin centésimas. La truncación de 2025 no aparece hoy.

El plan de 20 pasos, con las filas que toca cada uno, está en `02_base_y_panel.md` § 7.2. Nada se ejecutó.

## Droplet contra la Mac

Difieren 4 archivos y hay 3 que existen solo en el droplet: contacto y reCAPTCHA. La Mac tiene un
`push-notification.service.js` más nuevo, con el badge por usuario, que nunca se desplegó.

## Lo que se pregunta

Va consolidado con lo de la app en [02-INVENTARIO_V231.md](02-INVENTARIO_V231.md), sección «Preguntas consolidadas».
