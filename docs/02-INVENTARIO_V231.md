# Inventario de la 2.3.1

Qué hace la 2.3.1 (build 152, en tiendas): pantallas, funciones, reglas, datos locales, sincronización, deuda
y la lista de preguntas para Luis. Escrito el 7-Dic-2026 a partir de seis inventarios por área, leídos contra
el código de `../../v2.0/eworkout/lib` con `archivo:línea`. **Cuando un documento de la 2.3.1 contradice el código, manda
el código.** El backend tiene su propio inventario en [04-INVENTARIO_BACKEND.md](04-INVENTARIO_BACKEND.md).

## Partes

| Parte | Área | Líneas | Leído completo |
|---|---|---|---|
| [01_arranque_cuenta.md](inventario_231/01_arranque_cuenta.md) | Arranque, navegación, acceso, registro, perfil, configuración, introducción, novedades, galería de arte, ayuda y notificaciones | 852 | 31 de 34 archivos |
| [02_cronometro.md](inventario_231/02_cronometro.md) | Cronómetro: gestos, lapsos, tope, puntos de salida, video, transmisión, clima y guardado | 499 | Pantalla y servicios del área |
| [03_workouts_calendario_tendencias.md](inventario_231/03_workouts_calendario_tendencias.md) | Historial, carrusel, detalle, galería, compartir, calendario, recordatorios y tendencias | 793 | Pantallas y repositorios del área |
| [04_caballos_permisos_enlaces.md](inventario_231/04_caballos_permisos_enlaces.md) | Caballos, usuarios del caballo, niveles de acceso y enlaces de compartir | 476 | Pantallas y repositorios del área |
| [05_datos_sync_api_push.md](inventario_231/05_datos_sync_api_push.md) | SQLite v13, migraciones, cola, descargas, media, contrato con el API, sesión y push | 870 | 11 de 21; los otros 10, en sus caminos de escritura |
| [06_visual_glosario_nativo.md](inventario_231/06_visual_glosario_nativo.md) | Colores, tipografía, textos, glosario, assets, dependencias, Android e iOS | 843 | 27 de 31 archivos |

Cada parte trae su inventario por elemento (**Conservar / Mejorar / Retirar**), sus defectos con fuente,
sus discrepancias con [lectura_231/](lectura_231/) y sus preguntas. Retirar algo lo decide Luis.

## Comprobado por Claude contra el código y la base (7-Dic, 16:35)

| Hallazgo | Comprobación |
|---|---|
| Sin red, la app cierra la sesión al arrancar | `user_provider.dart:350-362`: si `_validateTokenWithBackend()` falla, también por excepción de red, borra `wa_token` y `wa_refreshToken` |
| El interceptor de 401/403 no se dispara | `api_database_service.dart:100`: `validateStatus: status < 500`, repetido en las líneas 427, 536, 565 y 748 |
| Cada arranque cancela las notificaciones locales | `main.dart:155`: `flutterLocalNotificationsPlugin.cancelAll()` |
| `/api/migration/*` sin autenticación en producción | copia del droplet: `app.js:166` monta la ruta, y `migration.routes.js:24-58` no tiene middleware de sesión |
| Trabajos ejecutados sin lapsos en la nube | base: 27 de 3.434 ejecutados (`isCalendar = 0`) no tienen ningún lapso; 162 de los 163 programados, como corresponde |

## Lo que más pesa para la 2.5

### Se pierde o se pisa lo que hizo el usuario

- **Sin red, la app no abre:** borra la sesión y manda al acceso, que exige red (parte 01, D-1; parte 05).
- **La media que falla al subir queda en error para siempre** y se quita del trabajo
  (`upload_media_file_service.dart:202-212`, `sync_service.dart:645-649`).
- **Las descargas pisan los cambios pendientes:** caballos, permisos y trabajos.
  `_syncPermissionsInBackground` borra todos los permisos y reinserta 20 (`api_database_service.dart:744-795`).
- **Borrar un trabajo del historial lo borra solo en el servidor,** y vuelve a aparecer (parte 03).
- **Una sesión de varios caballos y la transmisión en vivo guardan un solo trabajo** (parte 02, D2; parte 03).
- **Al ejecutar un programado, se fuerzan el tipo «Breezing» y la pista «good»** (parte 02, D5).
- **Un toque después de detener reanuda el cronómetro** y borra los lapsos de la pantalla, con el guardado automático apagado
  (parte 02, D1).
- **Cada arranque borra los recordatorios del calendario,** que además no se cancelan ni se reprograman al
  editar (partes 01, 03 y 05).

### La cola y la sesión

- La cola reintenta para siempre, decide por el texto «404» del error, nunca purga, sobrevive al cierre de sesión
  y sale con el token de la siguiente cuenta. Abrir un trabajo compartido encola un CREATE ajeno (`main.dart:1149`).
- El token no se renueva nunca. Cerrar sesión no limpia SQLite, la cola ni el token de FCM.
- Borrar cuenta dice «eliminada» aunque falle (`settings_page.dart:138-150`).
- La biometría guarda la contraseña en claro; el cambio de contraseña no pide la actual y la deja en claro en
  `sync_queue`; el correo se edita en el Perfil sin verificación.

### Permisos

- Un Guest o un bloqueado pueden compartir el caballo con nivel Owner. Un Trainer puede subirse a Owner,
  bloquear a un Owner y borrar el caballo. El bloqueo se aplica distinto en cada pantalla.
- En el calendario, cualquiera ve «Eliminar». En el carrusel, el bloqueado sigue editando trabajos viejos.
- La lista de caballos baja en una página de 100; en cuentas más grandes los permisos se rompen.

### Reglas del cronómetro que la 2.5 debe respetar (el código manda sobre los documentos)

- **El tope de lapsos es `8 − startIn`** con punto de salida positivo (de 7 a 3), no «máximo 8». Al llegar al tope
  se guarda siempre, aunque el guardado automático esté apagado.
- **Gate A y Gate B son puntos de salida vigentes** (−2 y −3).
- Un lapso se guarda como `"01"` y se muestra «Lap nº 01». El tiempo es `HH:MM:SS.CC`; la velocidad, ≈ 447,387 / t (mph).
- Un programado se ejecuta con su mismo id (`isCalendar` 1 → 0). Máximo 6 caballos por sesión.

### Tendencias, marca y textos

- Tendencias ordena por `CAST(texto AS REAL)`, que da 0: el mejor tiempo sale al azar. «Agendados» siempre en 0.
  El 10F cae en el grupo de 1-2F.
- **El azul del logo es `#273382`, el índigo de eAuction 2.0;** la app es dorada (`#DAA520`). Hay más de 800
  colores sueltos, 143 tamaños de letra literales y no hay modo oscuro.
- El tipo de trabajo, el acceso, el pelaje y la distancia se ven en inglés crudo; la condición de pista no se ve en
  ninguna pantalla; hay tres listas de distancias, y 7-10F no tienen punto de salida.
- **La 2.3.1 usa sqflite (esquema v13), no drift.** La 2.5 tiene que importar esa base y su cola.

## Preguntas consolidadas

Las seis partes y los dos inventarios del backend juntaban **más de 80 preguntas**. Aquí quedan sin repetir y separadas
en tres grupos: lo que resuelve un precedente, lo que propongo por defecto y lo que de verdad está abierto.

### Resuelto por precedente (se aplica salvo que Luis diga otra cosa)

| Tema | Se aplica | Fuente |
|---|---|---|
| Arranque sin red | Abre con la sesión guardada. Un 401 solo pide entrar después de fallar la renovación, y nunca borra data | Decisión «local primero» (7-Dic) y refresh rotativo de eAuction 2.0 |
| Cerrar sesión a propósito | Sube lo pendiente y deja el teléfono como recién instalado | Decisión del 7-Dic (cambio de usuario) y eAuction doc 01, 10-Nov |
| Biometría | Se conserva, sin guardar la clave: desbloquea la sesión guardada. La 2.5 borra la clave en claro de la 2.3.1 | eAuction doc 01, 10-Nov |
| Olvidé mi contraseña | Clave temporal con vigencia y tope de intentos, sin revelar si el correo tiene cuenta | `api_eauction_v2`, `auth.service.ts` |
| Bajas entre aparatos | El API 2.0 entrega lápidas (`deletedAt`) y la descarga las aplica | Principios de sincronización (7-Dic); la base no tiene `updatedAt` ni borrado lógico |
| Token de push | Pertenece a un aparato y a una cuenta; se da de baja al cerrar sesión | eAuction doc 01, 1-Nov |
| Recordatorios | Se reprograman al abrir la app y al reiniciar el teléfono, nunca se cancelan todos | Regla «nunca se pierde» |
| Base de la 2.3.1 | Se importa al esquema drift con su cola. Lo que el servidor rechace siempre se guarda en un registro y no se borra; la media en error se reintenta | Regla «nunca se pierde» |
| Modo oscuro | Entra, como en eAuction 2.0 | `eauction/lib/app/app.dart` |
| Enlaces de compartir | Los nuevos van por `/v2`; los viejos siguen vivos mientras exista la 2.3.1 | Convivencia de eAuction doc 16 |
| Lista de caballos | Sin tope de 100: la descarga trae todo lo que el usuario ve (máximo de hoy: 991 trabajos, 1,1 MB) | Cifras de la base, inventario backend 02 |

### Propuesto por defecto (dime si no)

- **Correo:** solo se cambia con «Cambiar correo», con contraseña y verificación. Fuera del Perfil.
- **Eliminar cuenta:** necesita red; sin señal se avisa y no se encola.
- **Tendencias:** se calculan en el teléfono, sobre la base local, ordenando por milisegundos.
- **El panel PHP:** primero respeta `updatedAt` y `deletedAt`; que escriba por el API 2.0 viene después.
- **El badge de push por usuario:** se rescata de la copia de la Mac, que nunca se desplegó.
- **Los defectos técnicos:** los certifico yo, sin preguntarte:
  - D-08 (`idHorse` vacío);
  - D-27 (CREATE ajeno), contando duplicados y 403 en el log;
  - `POST /api/horse/search`;
  - `[STUCK-FOREIGN-LAPS]`;
  - el PUT que ignora lapsos.

### Abierto: lo decide Luis

**Urgente, en el API actual.** ¿Cierro ya `/api/migration/clean`, `/api/test/fcm-by-user` y protejo `/api/migration/migrate`?
La 2.3.1 usa `/migrate` para bajar caballos, así que ese se protege con sesión; no se apaga. Es escritura en producción: va
con script revisado y tu sí.

**A. Permisos (la central)**
1. ¿Qué puede hacer un Trainer? Hoy edita, borra el caballo, gestiona usuarios, se sube a Owner y comparte como Owner.
2. ¿Quién comparte y con qué nivel? ¿Un Guest puede compartir, y solo como Guest? ¿El bloqueado ve el botón?
3. ¿Borrar un caballo lo borra para todos o solo «me lo quita»? ¿Quién puede?
4. El bloqueado, ¿ve sus trabajos anteriores en solo lectura?
5. Comentarios: ¿quién ve los no visibles, y son privados por defecto?
6. ¿El Guest ve Tendencias en solo lectura?
7. ¿Se reactiva «Agregar usuario por correo», o se comparte solo por enlace? ¿El enlace caduca o es de un solo uso?
8. ¿Se retiran «Viewer», «Administrator» y el color propio por caballo (`customColor`)?

**B. Cronómetro**
1. Con el guardado automático apagado, un toque después de detener: ¿no hace nada o pide confirmar?
2. Gestos en pantalla completa: ¿ARRIBA también detiene el video? (Pendiente 3 de doc 01.)
3. Varios caballos con transmisión: ¿un trabajo por caballo, o no se deja transmitir con varios?
4. Tipo de trabajo: ¿selector en el cronómetro, heredado del programado, o «Breezing» fijo?
5. Distancia por lapso: ¿200 m (hoy) o el furlong real de 201,168 m? Cambia las velocidades históricas.
6. Distancias: ¿de 1 a 10F, más Gate A/B y «02 Plus»? ¿Cuál es la meta real de Gate A/B? (Pendiente 7.)
7. ¿Se conserva la grabación de pantalla con los lapsos encima?
8. Clima: ¿°F o °C, mph o km/h?
9. Color del trabajo: ¿preferencia del usuario o propio de cada trabajo? ¿Y las preferencias del cronómetro viajan en la nube?

**C. Programados y calendario**
1. Al ejecutar un programado, ¿queda su fecha programada o la real?
2. Una sesión programada de varios caballos: ¿se ejecutan todos a la vez, un trabajo por caballo?
3. ¿Se retira el agrupado automático de los agendados de hoy?
4. ¿Se permite agendar sin caballo?
5. Recordatorios: ¿también para los usuarios compartidos? (Pendiente 4.) ¿Alarma exacta con permiso para que Samsung no las mate?

**D. Datos**
1. Los lapsos de menos de 5 s (54 % de la base): ¿pruebas, toques dobles o uso libre? ¿Se sigue mostrando la velocidad?
2. «Sin caballo»: ¿vacío, o un caballo «Sin asignar» por usuario? Hoy hay dos formas: el UUID de ceros y `''`.
3. ¿Se conserva el rescate de usuarios de la v1 al entrar, o una migración final y se apaga la base `eWorkout`?
4. Archivos: ¿públicos permanentes o con URL firmada?
5. Rating de trabajos: ¿se diseña o se retira? ¿El favorito también en el carrusel y como filtro?

**E. Cuenta y pantallas**
1. Gate de correo (pendiente 1): 559 bloqueados, 46 activos en 90 días.
2. ¿La introducción vuelve a salir tras cerrar sesión? ¿Las novedades se abren solas al estrenar versión?
3. Galería de arte: si se conserva (pendiente 2), ¿tocar una obra vota o hay botón «Votar»?
4. ¿El cronómetro entra como pestaña de la barra inferior? Se fija con la maqueta.

**F. Marca y textos**
1. Color: ¿índigo `#273382` (el del logo), dorado, o índigo con acentos dorados?
2. ¿Los íconos de Karelis (caballo, cronómetro, tendencias) son identidad que se conserva?
3. ¿Cuántos de los 58 fondos se conservan? En eAuction se eligieron 10.
4. Vocabulario: ¿«trabajo» o «entrenamiento»? ¿«lapso» o «parcial»? ¿Los tipos (Breezing, Handily…) quedan en inglés?
5. ¿La condición de pista se muestra y se edita?
