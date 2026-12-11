# 360 — Recordatorios del trabajo agendado (fase 6, tramo 3)

10-Dic-2026. **Maqueta aprobada con los 3 puntos e implementado el mismo día (329/329); falta la prueba de Luis en el teléfono.** Luis decidió (doc 01): **para todos los que pueden cronometrar el caballo, 5 minutos antes y a la hora.** Con 360 empírico y maqueta antes de implementar.

## Qué se leyó

- **Documentación:**
  - `lectura_231/` (lotes 01, 02, 03, 04, 06 y 09);
  - `02-INVENTARIO_V231.md` (recordatorios);
  - doc 01 (pendiente 4);
  - `api_v2/04-TRABAJOS.md` (el aviso).
- **La 2.3.1:**
  - **completos:** `local_notification_service.dart` (410 líneas) y `push_notification_service.dart` (537);
  - **por tramos:** `calendar_addevent.dart` 240-640, `main.dart` 30-780 y 1210-1260, `app_utilities.dart`, `AppDelegate.swift` y `cmp_permission.dart`;
  - **solo buscados:** manifiesto, `Info.plist`, `pubspec`, `project.pbxproj` y arb.
- **eAuction 2.0:**
  - **completos:** `push_service.dart`, `push_host.dart`, `open_notification.dart`, `notifications_api.dart`, `AppDelegate.swift` y `pushTokens.ts`;
  - **solo buscados:** la decisión 46 del doc 01, el manifiesto, `Info.plist` y los arb.
- **API 2.0** (`api_echronometer_v2`): `workouts.notices.ts` y `shared/push.ts` completos; `noticeContent` y `noticeRecipients`.
- **Producción** (solo lectura, `prod-read.sh`):
  - hay 163 agendados en total, del 8-feb-2023 al 13-jun-2026;
  - **ninguno a futuro** y ninguno en los últimos 90 días;
  - de 2025-07 a 2026-06, entre 1 y 6 por mes.
- **La 2.5:**
  - `pubspec`, manifiesto, `Info.plist`, `permissions_screen.dart` y la cola del agendado (`calendarProvider`, `CalendarEntry`, `chrono_request.dart`);
  - **no tiene nada de avisos:** ni Firebase, ni avisos locales, ni el sonido.
- **Ensayo en seco:** `dart pub add flutter_local_notifications timezone --dry-run` resuelve `flutter_local_notifications 23.0.4` y `timezone 0.11.2` con Flutter 3.47.9.

## Cómo lo hacía la 2.3.1 (y por qué no se copia)

- **Programaba 2 avisos locales al agendar, solo en el teléfono de quien agendaba** (`calendar_addevent.dart:329-447`):
  - «⏰ Entrenamiento Comenzando Pronto» 5 minutos antes;
  - «Recordatorio de Entrenamiento» a la hora.
- **Borraba todos los avisos en cada arranque** (`main.dart:155`, `cancelAll()` «Clear badge»), y nada los volvía a programar. El comentario «se reprograman al abrir» (`calendar_addevent.dart:436`) es falso.
- **Nunca cancelaba uno:**
  - los ids eran `Random().nextInt(1000)` y no se guardaban;
  - borrar o ejecutar el trabajo dejaba su aviso vivo;
  - dos caballos podían chocar en el mismo id y uno reemplazaba al otro.
- **Lo de Samsung:**
  - usa `zonedSchedule` con `AndroidScheduleMode.inexact` para todos (`local_notification_service.dart:323-339`), «probado en el A34»;
  - aun así exigía el permiso de alarmas exactas y abría los ajustes generales sin explicar nada; el aviso se saltaba, pero el agendado se creaba;
  - **no hay `Future.delayed`**: el comentario y el lote 06 están viejos.
- **Pedía todos los permisos al arrancar**, sin hoja previa y repetidos: AppDelegate, FCM, dos inicios del plugin.
- **Dos banners por push en iOS** con la app abierta: el del sistema y la copia local.
- **Declaraba `USE_EXACT_ALARM`.** Google Play solo lo admite en apps de alarma o calendario: es un riesgo de rechazo.
- **Al tocar:**
  - si el trabajo ya estaba hecho, iba al carrusel; si no, al cronómetro con el trabajo; si no estaba, al Calendario;
  - con el push solo leía `workoutId`.
- **Canal Android:** `eworkout_chronometer_id`, con el sonido `first_call`. El push del servidor usa otro, `equitime_chronometer_id`.

## eAuction 2.0 (precedente de forma)

- **Solo push (FCM), sin `flutter_local_notifications`:** la decisión 46 lo quitó a propósito.
- **Con la app abierta, el push se muestra como `showAppToast` con «Ver»**, sin banner del sistema, igual en Android e iOS.
- **El permiso:**
  - se pide una vez por teléfono (`ea2_pushAsked`), después de entrar;
  - va con una hoja previa: campana, «¿Te avisamos?», «Ahora no» con contorno y «Permitir»;
  - después de eso, se cambia en los ajustes del teléfono.
- **El token es el FID** (`register()`), y se guarda con `PUT /me/push-token`. Al salir, el API lo borra.
- **Para los recordatorios no hay precedente:** eAuction no agenda nada.

## API 2.0 y droplet

- **Al agendar y al ejecutar, el API avisa a los demás usuarios del caballo** (`noticeRecipients`: `userhorse`, usuarios activos, menos el que hizo la acción, con la ventana `VISIBLE`):
  - una fila en `notification` y el push con el canal `equitime_chronometer_id` y el sonido `first_call`;
  - ya manda al FID de la 2.5 (`isFid`).
- **Los textos van en inglés:** «Workout Scheduled» y «Workout Completed», con el `typeElement` `schedule_workout` o `new_workout`.
- **El push no es el recordatorio:** llega al agendar, no a la hora.

## Propuesta

**Tramo 3a (este): recordatorios locales.** Salen de los agendados que el teléfono ya tiene en drift, no del push.

1. **Qué se programa:**
   - por cada agendado (una tarjeta por sesión, `CalendarEntry`) con algún caballo que puedo cronometrar (`trainable`), y cuya hora no pasó:
     - «En 5 minutos», si faltan más de 5;
     - «Es la hora».
   - **Una sesión de 3 caballos da 2 avisos, no 6.**
   - **Cada teléfono los arma con lo suyo:** el Guest y el Blocked no reciben, ni el que perdió el acceso.
2. **Cuándo se vuelve a calcular (conciliar):**
   - cada vez que cambia `calendarProvider` (agendar, borrar, ejecutar, la sincronización, un cambio de acceso);
   - al abrir la app;
   - al cambiar de idioma;
   - **al salir de la cuenta, se cancelan todos**, y al entrar se reprograman con la cuenta nueva.
3. **Cómo concilia:**
   - compara lo que debería haber con lo que el sistema tiene pendiente (`pendingNotificationRequests`) y cancela solo lo que sobra;
   - **ids estables:** un número sacado de la llave del agendado y del tipo de aviso;
   - el contenido lleva una firma de la hora y los caballos: si cambian, el aviso se reemplaza;
   - **nunca `cancelAll` al arrancar.**
4. **Tope:** los próximos 30 agendados, o sea 60 avisos; iOS admite 64 pendientes por app. Hoy en producción no hay ninguno a futuro, así que el tope es solo un resguardo.
5. **La hora:** el agendado guarda la hora del lugar y su `utcOffset` (`workoutInstant`); se programa ese instante en UTC con `timezone`. **No hace falta `flutter_timezone`:** viajar o el cambio de horario no mueven el instante.
6. **El texto,** en el idioma de la app:
   - el título es el de la app, «EQUITIME CHRONOMETER» (CLAUDE.md);
   - «Trabajo en 5 minutos» o «Es hora del trabajo»;
   - el cuerpo: «Luna Tormenta y Bravo Real · 4 furlongs · 7:15 p. m.»;
   - **canal Android `equitime_chronometer_id`**, el mismo del push del API, con el sonido `first_call`: un solo canal y un solo sonido para todo lo de Equitime.
7. **Al tocarlo:**
   - abre el cronómetro con el agendado cargado y su franja (`ChronoRequest`, ya hecho);
   - si ya se hizo o se borró, abre el Calendario en ese día;
   - si el cronómetro está corriendo, el aviso de siempre: «Termina el trabajo en curso.»
8. **Con la app abierta:**
   - el aviso no sale como banner: va como aviso corto (`showAppToast`) con «Abrir», como eAuction;
   - **corriendo el cronómetro, no se interrumpe:** el aviso corto aparece, y el toque al reloj sigue contando lapsos (ver abierto 3).
9. **El permiso de avisos** (Android 13 o más nuevo, e iOS):
   - se pide una sola vez por teléfono (`ew2_notificationsAsked`), con la hoja previa de eAuction, cuando hace falta por primera vez:
     - al agendar;
     - o, en quien no agenda, la primera vez que su teléfono tiene un agendado por recordar y la app está a la vista (el cronómetro en reposo o el Calendario).
   - **Si se niega:** no se insiste; Más → Permisos dice «Negado» con «Abrir ajustes del teléfono».
   - **El mismo permiso servirá para el push** (tramo 3b).
10. **Más → Permisos:** las filas «Notificaciones» y «Alarmas», que hoy dicen «Se pide al usarlo», pasan a mostrar su estado real.

## Aguas arriba

- `calendarProvider` (drift) es la única fuente.
- Lo alimentan `schedule`, `delete`, `execute` y `mergeWorkout` (la sincronización), y los accesos `userhorse` vía `level.canTrain`.
- La sesión da la cuenta, y `localeProvider` da el idioma.

## Aguas abajo

- **El sistema operativo** programa y muestra los avisos.
- **El toque** pasa por `chronoRequestProvider` y la pestaña del cronómetro, o va al Calendario en el día.
- **Más → Permisos** lee el estado del permiso.
- **Pruebas que lo vigilan:**
  - las nuevas del planificador (función pura: los agendados más la hora actual dan los avisos);
  - las de la conciliación con un programador falso;
  - la hoja previa;
  - las del cronómetro con el pedido, que ya existen.

## Daños colaterales

- **Paquete nativo nuevo** (`flutter_local_notifications` y `timezone`). Es una extensión sobre eAuction y queda documentada.
- **Android:**
  - `coreLibraryDesugaring` en Gradle (lo exige el paquete);
  - en el manifiesto: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` y los receptores del paquete, para reprogramar al reiniciar el teléfono;
  - **sin `USE_EXACT_ALARM`.**
- **iOS:** el delegado de avisos en `AppDelegate`, para el toque y para no mostrar banners con la app abierta.
- **El sonido `first_call`** (`.mp3` en `res/raw` y `.caf` en el bundle) se toma de la 2.3.1. Es un archivo de sonido de la marca, no código.
- **Arranque:** iniciar el plugin no pide nada. Hoy la app no pide permisos al arrancar, y eso no cambia.
- **Nada cambia en el API ni en la base.**

## Escenarios

- **Sin red:** todo es local.
  - Lo agendado sin señal se recuerda igual.
  - Si otro teléfono ejecutó o borró el agendado y el mío no se ha enterado, el aviso suena. Al tocarlo, el cronómetro abre el agendado; al guardar, la regla de los dos teléfonos ya protege los lapsos (paso 1).
- **Sin sesión:** no hay avisos.
- **Cambio de cuenta en el teléfono:** se cancelan los de la cuenta anterior.
- **Perfiles:**
  - **Owner y Trainer** reciben los avisos de los caballos que cronometran.
  - **Guest y Blocked** no los reciben.
  - **El agendado sin caballo** solo lo recibe quien lo creó.
- **El teléfono apagado a la hora:**
  - **Android** reprograma al reiniciar, con el receptor del paquete. Falta comprobar en el A34 si el aviso que ya pasó sale atrasado o no sale.
  - **iOS** no muestra después un aviso que se perdió.
- **Matar la app:** los avisos son del sistema y siguen programados.
- **Samsung A34:** es la prueba de fuego de la 2.3.1, y queda en la lista de prueba de Luis.

## Resuelto por precedente

- **Quién recibe, y cuándo** (5 minutos antes y a la hora): Luis, 10-Dic, doc 01.
- **La hoja previa una vez por teléfono, y el aviso corto con la app abierta, sin banner:** eAuction 2.0, decisión 46.
- **El canal `equitime_chronometer_id` y el sonido `first_call`:** el push del API 1 y del API 2.0.
- **Pedir cada permiso cuando hace falta, nunca al arrancar:** `permissions_screen.dart`, como eAuction.
- **Tocar abre el agendado en el cronómetro, o el carrusel si ya se hizo:** la 2.3.1 (`main.dart:657-715`).
- **Nada de `cancelAll` al arrancar, ids estables y cancelar al borrar o ejecutar:** «nunca se pierde» (`02-INVENTARIO_V231.md:98`).

## Abierto (para Luis)

1. **La hora exacta en Android 12 o más nuevo.**
   - Sin el permiso «Alarmas y recordatorios», Android puede atrasar el aviso unos minutos. Así lo hacía la 2.3.1 (modo `inexact`), y el aviso de 5 minutos antes podía caer casi con el de la hora.
   - **Recomiendo pedirlo** con su hoja previa justo después del permiso de avisos, solo en Android 12 o más nuevo. Si se niega, sigue en modo aproximado, sin insistir.
   - `USE_EXACT_ALARM` no, por la regla de Google Play.
2. **El aviso de quien no agenda:** que se pida cuando su teléfono tenga por primera vez un agendado por recordar, con la app a la vista. **Recomiendo** así; la otra opción es pedirlo al entrar, como eAuction.
3. **Con el cronómetro corriendo:** **recomiendo** que el aviso corto no tape el reloj. Va arriba, y tocar la pantalla sigue marcando lapsos.

## Tramo 3b, después: el push en la 2.5

- **Qué incluye:**
  - Firebase como eAuction: FID, `PUT /me/push-token` y el aviso corto con la app abierta;
  - los textos traducidos por `typeElement`;
  - al tocar, el agendado o el carrusel.
- **El API ya está listo.** Los archivos de configuración de Firebase los copia Luis: son de la misma app de la 2.3.1.
- **Lleva su propio 360 y su maqueta.**
