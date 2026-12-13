# Cambios a la política de privacidad y a los términos de EquiTime Chronometer

**Para:** quien haga la revisión legal, y Luis.
**Fecha:** 8 de diciembre de 2026.
**Estado:** vigente desde el 13 de diciembre de 2026, por decisión de Luis. La revisión legal no consta.

## Por qué se cambian

El API 1 sirve hoy en `api.echronometer.gelfensteinfarm.com` la misma plantilla genérica de enero de 2023 (PolicyMaker.io) que tenía
EquiTime Auction. Esa plantilla:

- nombra a «Gelfenstein Farm and Stellis Solutions & Services Corp.»;
- promete cookies de publicidad, remarketing, herramientas de CI/CD, concursos y sorteos;
- no dice qué ley aplica.

La portada dice «Professional horse **auction** platform», y la página de borrar cuenta promete borrar «auction history, favorites».

Luis pidió hacerlo **tal cual como en eAuction** (8-Dic-2026). Por eso el punto de partida son los textos de EquiTime Auction **vigentes
desde el 7 de diciembre de 2026**. Esos textos ya están corregidos contra el código: rige la ley de Florida, prevalece el inglés, solo
aparece Gelfenstein Farm y el contacto es `support@gelfensteinfarm.com`. Ver su lista de cambios en eAuction,
`docs/legal/CAMBIOS_TEXTOS_LEGALES_20261109.md`.

Aquí se cambia **solo lo que eWorkout hace distinto**. Cada cambio se apoya en:

- el código de la 2.3.1;
- el API 1 del droplet;
- el API 2.0;
- las decisiones de la 2.5.

Nada se inventó.

## Dónde están

- **Los textos:** `api_echronometer_v2/assets/legal/{privacy,terms}.{en,es}.json`, con la misma forma que los de eAuction.
- **Las páginas:** la maqueta está en `docs/sesiones/maqueta_paginas_legales_entrega1_20261208.html`. Se publicarán en `/v2/privacypolicy`,
  `/v2/termsandconditions`, `/v2/deleteaccount` y `/v2/` cuando Luis apruebe.
- **El texto vigente** del API 1 sigue sin cambios en `/privacypolicy` y `/termsandconditions`.

## En todo el texto

| Antes (eAuction) | Ahora |
|---|---|
| EquiTime Auction | EquiTime Chronometer (en la cabecera de las páginas, EQUITIME CHRONOMETER) |
| api.eauction.gelfensteinfarm.com | api.echronometer.gelfensteinfarm.com |

## Política de privacidad: qué cambia respecto de eAuction

| Sección | Cambio | Por qué |
|---|---|---|
| 4. Datos personales | Se agrega la zona horaria y el idioma de la app | Se guardan en `user` al registrarse (API 1, `user.controller.js:61-79`) |
| 4. Dispositivo | «El límite de dispositivos de tu plan» pasa a «el límite de dispositivos en los que puede usarse tu cuenta» | eWorkout no tiene planes: una cuenta, un teléfono, con excepciones por usuario |
| 4. Dispositivo | Se agrega que en la app se ven también los dispositivos | «Mis aparatos y accesos» (`GET /me/devices` y `/me/logins`) |
| 4. Ubicación | Se nombran las condiciones que se guardan, y se dice «no guardamos tu ubicación» | La latitud y la longitud solo van a OpenWeatherMap; ningún modelo las guarda (`mdl_weatherdata.dart:39-46`) |
| 4. Voz | **Se quita** la sección de grabaciones de voz y Deepgram | eWorkout no transcribe: no hay ningún servicio de transcripción |
| 4. Biometría | Se agrega «la app no guarda tu clave para eso» | En la 2.5, la biometría solo confirma al dueño del teléfono (`lib/core/session/biometrics.dart`). La 2.3.1 sí la guardaba |
| 4. Contenido | Caballos, trabajos agendados y hechos con sus lapsos y su clima, trabajos en vivo, archivos, favoritos y a quién das acceso. Fuera notas, valoraciones, etiquetas, HIPs, listas y dossiers | Es lo que guarda eWorkout |
| 4. Caballos compartidos con tu equipo (nueva) | Quien tiene acceso a un caballo ve sus trabajos según su papel; el invitado solo desde el día del acceso; lo privado solo lo ve el dueño | Es cómo funcionan dueño, entrenador e invitado (03-CABALLOS) |
| 4. Copia en tu teléfono (nueva) | La app guarda primero en el teléfono y sincroniza; la nube permite pasar a un teléfono nuevo; al borrar la cuenta se borra también la copia del teléfono | Local primero, decisión de la 2.5 |
| 6. Conservación | Lo que se borra según `DELETE /v2/me` (02-MAS §3.8). Se agrega: los caballos y trabajos que otros también tienen se quedan para ellos | Así lo decidió Luis el 8-Dic (recomendaciones 2 y 4 de «Más») |
| 13. Proveedores | Fuera Deepgram. El correo, «como el código de verificación y la recuperación de la clave» | Es lo que envía el API 2.0 |
| 15. Enlaces | «Enlaces compartidos y dossiers» pasa a «Trabajos y caballos compartidos»: qué muestra y qué nunca muestra la página del trabajo, y que el enlace del caballo solo se abre en la app y vale 72 horas | Es el API 2.0 certificado (04 §4.7; 03 §4.10) |
| 16. Notificaciones | Avisos al agendar o hacer un trabajo, con lo que llevan. Los recordatorios de los agendados los crea el teléfono y no pasan por el servidor | Aviso 4.2 del 04 y los recordatorios locales de la 2.3.1 |

Las demás secciones quedan como en eAuction: 1, 2, 3, 5, 7, 8, 9, 10, 11, 12, 14, 17, 18, 19 y 20.

## Términos y condiciones: qué cambia respecto de eAuction

| Sección | Cambio | Por qué |
|---|---|---|
| 3. Análisis e información | Pasa a **«Cronometraje e información»**. Los tiempos los toma el usuario con su teléfono y el clima viene de un tercero, así que pueden tener errores. No son un cronometraje oficial ni están certificados por una autoridad hípica. Las decisiones de entrenamiento, compra o venta son del usuario | Es el equivalente, en un cronómetro, del «no es consejo de compra» de eAuction |
| 4. Contenido | «Tus notas son privadas» pasa a «lo privado no se muestra a otros; tus caballos y trabajos solo los ven quienes tienen acceso». Fuera «datos y análisis» y «dossiers» | eWorkout no tiene notas ni análisis propios |
| 8. Cuentas | «Según el plan» pasa a «en un número limitado de dispositivos a la vez» | No hay planes |
| 16. Terminación | «Ajustes → Borrar cuenta» pasa a «Más → Borrar cuenta» | Es la pantalla de la 2.5 |

Las demás secciones quedan como en eAuction.

## Compromisos que la 2.5 tiene que cumplir para que el texto sea verdad

1. **Ubicación aproximada** (abierto 2 de la maqueta). La 2.3.1 pide la precisa en Android, aunque usa precisión media.
2. **Borrar la copia del teléfono al borrar la cuenta.**
3. **Borrar los archivos** de los trabajos, los caballos y la foto que se borran con la cuenta (abierto 1). Hoy el API 2.0 no guarda
   archivos y no borra nada del bucket.
4. **Grabar la pantalla del cronómetro** (abierto 3). Si la 2.5 no lo conserva, se quita del texto.
5. **Quitar los permisos sin uso:**
   - de Info.plist: contactos, reconocimiento de voz, música y red local;
   - del Manifest de Android: `AD_ID` y `ACTIVITY_RECOGNITION`.

   Declararlos contradice «no usamos publicidad», y las tiendas los preguntan.

## Antes de publicar en las tiendas

Las fichas de **App Store** («Privacidad de la app») y de **Google Play** («Seguridad de los datos») tienen que declarar lo mismo que este
texto. Eso incluye:

- la ubicación aproximada;
- la ubicación por IP;
- el identificador del dispositivo;
- el contenido del usuario.

Además, hay que cambiar en las consolas los enlaces de privacidad y de borrado a `…/v2/privacypolicy` y `…/v2/deleteaccount`.

## Encontrado en el API 1, fuera de los textos

No cambia los textos de la 2.0, pero conviene saberlo:

- **El enlace público de un trabajo o de un caballo entrega el correo de quien comparte.** Basta pedirlo con `Accept: application/json`
  (`workout.controller.js:2050-2075`, `horse.controller.js:1146`). El API 2.0 no lo entrega.
- **`setuseraccesslog` manda la IP a `ip-api.com` sin cifrar.** La 2.3.1 no lo llama.
- **La 2.3.1 guarda el correo y la clave en el almacenamiento seguro para la biometría**, y quedan ahí al cerrar sesión. La 2.5 no lo
  hace.

## Queda por decidir

- El nombre legal completo y el país de Gelfenstein Farm. Sigue abierto, igual que en eAuction.
