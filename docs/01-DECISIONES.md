# Decisiones de eWorkout 2.5

## Tomadas

| Fecha | Decisión | Motivo |
|---|---|---|
| 7-Dic-2026 | Crear eWorkout **2.5.0, build 250**, en `MobileApps/eworkout/v2.5/eworkout`, más un **API 2.0** nuevo | Pedido de Luis. El build 250 es mayor que el 152 de la 2.3.1 publicada (el 151 se quemó en Play) |
| 7-Dic-2026 | **El punto de partida funcional es la 2.3.1** (`eworkout/v2.0/eworkout`), solo para leer | Luis corrigió el dictado inicial, que decía 1.8.6 |
| 7-Dic-2026 | **Todo se trabaja como eAuction 2.0:** reglas, filosofía, convenios, diseño, maquetado, manera de programar y 360. Ante una duda de método, manda su precedente | Luis: «las reglas hay que tenerlas siempre presentes» |
| 7-Dic-2026 | **El API de referencia es `api_echronometer`**, y su fuente de verdad es el droplet | La copia de la Mac difiere: rutas de verificación de correo y de tipo de acceso, el módulo de contacto, recaptcha y push (`lectura_231/lote_12_droplet.md`) |
| 7-Dic-2026 | **Local primero:** siempre se guarda en el teléfono y la app sincroniza sola. No hay opción «solo local» | Luis: donde se trabajan los caballos muchas veces no hay señal; la nube es el respaldo |
| 7-Dic-2026 | **Al cambiar de teléfono**, el usuario entra y descarga su data desde la nube | Luis |
| 7-Dic-2026 | **Un trabajo sin lapsos solo existe si se programa a futuro** (calendario). Todo trabajo ejecutado lleva al menos un lapso | Luis. Coincide con eAuction 2.0 (31-Oct-2026). La 2.3.1 llegó a tener 74 trabajos ejecutados sin lapsos, borrados el 13-Oct-2025 |
| 7-Dic-2026 | **Una cuenta, un teléfono.** Ranuras como eAuction 2.0: máximo 1 por defecto y 409 `DEVICE_LIMIT` con hoja para liberar | Luis |
| 7-Dic-2026 | **Excepción multi-equipo** para los dueños y testers (Luis, Iván y Karelis): varias sesiones en varios equipos, con la data sincronizada entre ellos. Por excepción por usuario, como `user_device_limit` de eAuction | Luis |
| 7-Dic-2026 | **Al entrar otro usuario en un teléfono con data**, la del anterior primero se sincroniza completa y después se borra. Un teléfono guarda la data de una sola cuenta | Luis. En la 2.3.1, workouts ajenos guardados en el SQLite de otro teléfono originaron el ciclo de 365 rechazos |
| 7-Dic-2026 | **Base local: drift** | Luis. Tipada y con migraciones que se prueban; la propuso el doc 03 de eAuction. Hay que migrar desde el SQLite v13 de la 2.3.1 sin perder data |
| 7-Dic-2026 | **El API 2.0 va en `api.echronometer.gelfensteinfarm.com/v2/`**, con su propio proceso PM2, conviviendo con `api_echronometer` | Luis: «tal cual como lo manejamos para eAuction 2.0» (su doc 16) |
| 7-Dic-2026 | **El API 2.0 corrige de raíz lo que tenemos**, sin copiar: cargas, sincronía y errores de programación que vienen desde la primera versión. Se diseña sobre el inventario del API vivo y de la base con cifras | Luis: «mejorarla al 100 % en relación a lo que ya tenemos» |
| 7-Dic-2026 | **Lectura del droplet autorizada** (eWorkout y eAuction). Escribir sigue exigiendo el sí de Luis | Luis |
| 7-Dic-2026 | **No se siguen parchando huecos del API 1** (`api_echronometer`): el esfuerzo va al API 2.0 y la 2.5. Lo único aplicado fue cerrar `/api/migration/*` y `/api/test/fcm-by-user` (17:13) | Luis: «si nos ponemos a cerrar huecos y huecos, nunca vamos a avanzar a lo nuevo» |
| 7-Dic-2026 | **Meta: API 2.0 y eWorkout 2.5 listos en la primera semana de enero de 2027** (las 3 semanas de diciembre más la primera de enero) | Luis |
| 7-Dic-2026 | **Se construye por tramos verticales, desde cero:** cada tramo trae su maqueta (con el sí de Luis), sus endpoints del API 2.0 y sus pantallas, y se ajusta sobre la marcha. Nada de terminar todos los documentos antes de construir | Luis: «ir haciendo API 2.0 y pantallas a medida que vayamos avanzando, para ir ajustando» |
| 7-Dic-2026 | **La base `echronometer` solo crece:** no se borran ni se renombran tablas ni columnas, y no cambia el significado de las existentes. Lo nuevo es aditivo y transparente para la 2.3.1 y el API 1 | Luis. Coincide con el «cambios aditivos» de `inventario_backend/02` § 7.1 |
| 7-Dic-2026 | **Color de la 2.5: el dorado (opción B)**, con la paleta real de la 2.3.1: el esquema de Material 3 que genera la semilla `#DAA520` (primario `#78590C`, marrón `#6C5C3F`, crema `#FFDEA0`, marfil `#FFF8F2`). Falta que Luis confirme que es la que ve en su teléfono | Luis: «me gusta el dorado… dorados, marroncitos, gold oscuro» |
| 7-Dic-2026 | **Los íconos de Karelis no se negocian:** caballo, cronómetro y tendencias. Los demás, en su estilo | Luis: los hizo la sobrina de Iván y a él le gustan |
| 7-Dic-2026 | **La barra inferior tiene 5 pestañas, como la 2.3.1,** con Tendencias incluida | Luis |
| 7-Dic-2026 | **El cronómetro es el de la pista con el caballo corriendo,** como la maqueta de eAuction (12-Nov) y el `ClockPainter` de la 2.3.1 | Luis |
| 7-Dic-2026 | **La maqueta de la entrega 2 queda como base** y se ajusta sobre la marcha. **Componentes reutilizables en todos lados:** cada pieza de la maqueta es un `App*` y ninguna pantalla dibuja la suya | Luis: «esta maqueta está mejor… componentes reutilizables en todos lados» |
| 7-Dic-2026 | **Acceso igual a eAuction 2.0:**<br>- iniciar sesión con `AppBackdrop`;<br>- olvidé mi clave y crear cuenta con `AppFormPage`: volver encerrado, logo de cabecera de 38, sin foto.<br>**La foto va solo en el login** y cambia al azar cada vez que se abre. Son los 10 fondos aprobados en eAuction (los mismos archivos de la 2.3.1) | Luis. 360 y maqueta 4: `sesiones/360_ACCESO_20261207.md` |
| 7-Dic-2026 | **El logo del login se ve entero, nunca recortado.** El nombre de la app es «Equitime Cronómetro» / «Equitime Chronometer». **El lema es «Bienvenido a Equitime Cronómetro» / «Welcome to Equitime Chronometer»** | Luis. En las tiendas no hay subtítulo (búsqueda en el App Store) |
| 7-Dic-2026 | **La ayuda está en todas las pantallas:**<br>- un botón «?» de 38;<br>- en el login va arriba a la izquierda;<br>- en las páginas de formulario, antes del logo;<br>- abre el video de esa pantalla (tabla `help`, 16 videos). | Luis: «siempre la ayuda tiene que ir», para enseñar al usuario. eAuction había quitado su botón vacío; eWorkout sí tiene contenido |
| 7-Dic-2026 | **El correo se verifica de una vez, sin plazo de gracia,** para acabar con los usuarios fantasma. La forma (código en la app o enlace) queda en propuesta | Luis. eAuction 2.0 no verifica el correo. La 2.3.1 da 7 días de gracia y tiene 559 cuentas vencidas sin verificar |
| 7-Dic-2026 | **El correo se verifica con un código de 6 cifras** que se escribe en la app.<br>- Vence en 15 minutos y admite 5 intentos.<br>- Se puede reenviar y cambiar el correo.<br>- Sin verificar no hay sesión: si no mete el código, no entra. | Luis aprueba la propuesta del `360_ACCESO_20261207.md` |
| 7-Dic-2026 | **Las 471 cuentas fantasma se quedan como están, sin desactivar ni borrar.** Si alguna es real, al entrar en la 2.5 le pedirá el código | Luis |
| 7-Dic-2026 | **La app es bilingüe, en inglés y español, y elige el idioma como eAuction:**<br>1. el idioma que eligió el usuario, que se guarda y manda siempre;<br>2. al actualizar desde la 2.3.1, el que tenía allí (`wa_language`, en el almacenamiento seguro);<br>3. en el primer arranque, el del teléfono: español si está en español, inglés en cualquier otro caso.<br>El selector ES · EN del login lo cambia | Luis cambió el «inglés por defecto» al conocer el precedente (`eauction/lib/core/storage/preferences.dart:161-176`) |
| 7-Dic-2026 | **Maqueta 4 del acceso aprobada:** login, olvidé mi clave, clave enviada, crear cuenta, verificar el correo y login sin señal | Luis: «la veo bien» |
| 7-Dic-2026 | **API 2.0, tramo 1 (acceso), aprobado**, con sus 4 puntos abiertos resueltos:<br>1. **copiar una vez los 8 usuarios** que solo están en la base v1, solo la fila de `user` y sin verificar;<br>2. **la copia oculta de las altas se conserva**, con la lista en la configuración del servidor;<br>3. **las ranuras bloquean desde el primer día** (`enforce`);<br>4. **la base de desarrollo es `echronometer_test`**, copia de producción, con su usuario MySQL propio. | Luis: «Sí a todo, copia los 8 y usa echronometer_test». Documento: `api_v2/01-ACCESO.md`. Script: `scripts/droplet/echronometer_test_y_usuarios_v1.sh` |
| 7-Dic-2026 | **Maqueta 5 aprobada: el arranque, el ícono y la bienvenida, como eAuction 2.0:**<br>- el arranque es blanco con el logo completo, igual en iOS, Android y Flutter, y dura 2 s mientras restaura la sesión;<br>- el ícono es el cronómetro de la 2.3.1, recortado nítido del logo de 2048 px;<br>- la bienvenida usa los 7 videos de la 2.3.1 en ES y EN, sale en cada arranque mientras esté encendida, «Saltar» la cierra y se reactiva al cerrar sesión a propósito;<br>- los videos se cambian por unos de la 2.5 antes de publicar, y hay que mudarlos al apagar el API 1;<br>- quien la apagó en la 2.3.1 (`wa_isonboarding`) empieza con ella apagada;<br>- ni el arranque ni la bienvenida llevan «?» | Luis: «Sí a todo» |
| 7-Dic-2026 | **Repositorios privados:** `lescalona1976/eworkout-v2.5` (app) y `lescalona1976/echronometer-api-v2` (API), rama `main`, sin el historial de la 2.3.1 | Luis creó los dos |
| 7-Dic-2026 | **Conectividad igual a eAuction 2.0, adaptada solo donde eWorkout lo necesite:**<br>- el mismo controlador con 4 estados, `/health` al arrancar y cada 10 s mientras siga caído, y la sesión que se queda;<br>- la franja de arriba con sus mismos textos («Sin conexión a internet», «No hay comunicación con el servidor. Reintentando…», «Conexión restablecida»);<br>- los mismos mensajes de error, y `AppAsyncView` y `load_state` para las pantallas de datos;<br>- la extensión: con red y el API sin contestar, el mensaje de la pantalla es el de servidor de eAuction y no «Revisa tu internet»; el login solo dice «hace falta señal» sin red de verdad;<br>- lo propio del «local primero» (lo pendiente de subir) va con el tramo de sincronización, no en la franja | Luis: «lo más parecido a eAuction, extrapolándolo a lo que necesitemos» |
| 8-Dic-2026 | **Tramo 2, «Más», maqueta entrega 1 aprobada con las recomendaciones del 360** (`sesiones/360_MAS_20261208.md`):<br>1. la Galería de Arte se retira;<br>2. el interruptor de Novedades se retira;<br>3. las preferencias del cronómetro se guardan también en la cuenta y se importan de la 2.3.1;<br>4. borrar la cuenta borra todo lo suyo, como eAuction (sus trabajos y sus caballos que nadie más usa);<br>5. Soporte pide red;<br>6. las unidades del clima van con el tramo del cronómetro.<br>**El correo es de solo lectura en Perfil:** no se cambia, porque es la identidad con la que se entra. Si hace falta, se pide por Soporte. Se conserva corregirlo al registrarse, antes de verificar | Luis: «vamos con tus recomendaciones»; «correo de solo lectura» |
| 8-Dic-2026 | **«Más», los cinco abiertos de `api_v2/02-MAS.md` §9, con la recomendación de Claude:**<br>1. las fotos van al mismo bucket del API 1, con el prefijo `app/` (falta comprobar cómo arma la URL la 2.3.1; hasta entonces `uploads` responde 503);<br>2. los trabajos compartidos de quien borra su cuenta se quedan para los otros usuarios que los tienen;<br>3. las listas `idUserShared` se limpian al borrar la cuenta (pendiente de implementar y certificar en `DELETE /me`);<br>4. las tablas `user_backup_*` se vacían más adelante con un script auditado y el sí de Luis;<br>5. las páginas legales pasan al API 2.0 al retirar el API 1 | Luis: «apruebo las cinco, adelante con las pantallas de Más» |
| 8-Dic-2026 | **El almacenamiento de archivos se hace una sola vez, con los archivos de los trabajos** (fotos, audio, video y su cola sin red), como eAuction en su fase 4; el avatar sale de ahí. Hasta entonces `/files/uploads` responde 503 y las fotos existentes se ven. **El tramo siguiente es Caballos, con la base de la sincronización local primero** | Luis: «adelante con la investigación de Caballos» |
| 8-Dic-2026 | **Caballos: permisos por nivel** (cierran los abiertos 1 y 2 de `sesiones/360_CABALLOS_20261208.md`):<br>- **Owner:** todo; el único que comparte, maneja usuarios y borra para todos.<br>- **Trainer:** entrena y edita los datos; no comparte ni toca usuarios.<br>- **Guest:** ve la ficha y los trabajos desde que se le compartió el caballo, hacia adelante, nunca hacia atrás.<br>**Las acciones del caballo quedan a la vista** en la tarjeta y en la ficha, con ícono y texto según el nivel (maqueta entrega 2); en «⋯» va lo poco frecuente. Se quita «Ver ficha» de la hoja. Los demás puntos del 360 se aprueban como se recomendaron | Luis: «me gusta todo lo que propone»; permisos dictados por Luis |
| 8-Dic-2026 | **Caballos, los tres abiertos de la entrega 2:**<br>1. el Trainer no ve la lista de usuarios; solo el Owner la ve y la maneja;<br>2. el Guest ve tendencias, calculadas solo con los trabajos que puede ver (desde su fecha de acceso);<br>3. el bloqueado no ve la ficha ni los trabajos, solo «Bloqueado desde…» y quitarlo de su lista.<br>**Maqueta entrega 2 aprobada.** La fecha del primer acceso se guarda aparte en el API 2.0, porque el API 1 pisa `userhorse.registerDate` | Luis: «de acuerdo con las tres, adelante con los endpoints» |
| 8-Dic-2026 | **El botón del cronómetro («Entrenar») se comporta como en la 2.3.1** (`horselist_page.dart`, `_handleHorseTap` y `_handleHorseDoubleTap`): un toque lleva a los trabajos del caballo si tiene, y si no, directo a entrenar; el doble toque lleva siempre a entrenar. El doble toque va solo en ese botón; tocar el resto de la tarjeta abre la ficha. Reemplaza «se quita el doble toque» del abierto 6 del 360 de Caballos | Luis, al revisar las pantallas |

### Resuelto por precedente (eAuction 2.0), salvo que Luis diga otra cosa

| Tema | Se aplica | Fuente |
|---|---|---|
| SDK | Flutter 3.47.9 con FVM; la 2.3.1 sigue en el Flutter global | eAuction doc 01, 31-Oct |
| Estructura | `app/ core/ design/ l10n/ features/<x>/`, sin capa `domain` | eAuction doc 03 §3, 10-Nov |
| Estado, rutas y red | Riverpod 3 (`Notifier`/`AsyncNotifier`), go_router y dio en un solo `ApiClient` | eAuction doc 01 |
| Modelos | freezed y `json_serializable` | eAuction doc 01, 10-Nov |
| Versión | `pubspec` con `+build` (`2.5.0+250`), igual a `AppConfig.appVersion`; una prueba lo vigila | eAuction doc 01, 20-Nov |
| Idiomas | `gen_l10n`, con el español como plantilla, más inglés | eAuction |
| API 2.0 | Node 24 + TypeScript, Express 5, zod `.strict()`, mysql2 sin `multipleStatements`, error `{ error: { code, message } }`, JWT corto con refresh rotativo, política de versión (426), subida directa a Spaces con URL firmada | `api_eauction_v2` |
| Repositorio del API | `~/Development/APIs/api_echronometer_v2` | Mismo patrón que `api_eauction_v2` |

## Pendientes

1. **El gate de verificación de correo:** hoy bloquea a 558 usuarios. Propuesta: en la 2.5 se exige solo para sincronizar y recuperar en otro teléfono, no para usar el cronómetro en el teléfono.
2. **¿Se conservan estas tres funciones?**
   - la transmisión en vivo: frágil, y su push no llega a iOS;
   - la galería de arte;
   - la ayuda en video.
3. **Los gestos del cronómetro** con el guardado automático apagado y en pantalla completa: los documentos de la 2.3.1 se contradicen. Se fija con la maqueta.
4. **Los recordatorios del calendario:** ¿solo para quien programa, o también para los usuarios compartidos del caballo?
5. **Los datos dañados en la nube**, por la migración de octubre de 2025:
   - ~~15.189 lapsos sin centésimas~~: ya no quedan (base, 7-Dic);
   - velocidades imposibles: el 54 % de los lapsos marca 100 mph o más;
   - el 59 % de los trabajos sin caballo, en dos formas;
   - tres formatos de media;
   - dos formatos de lapso (`01` y `Lap nº 01`).

   Necesitan su plan de normalización antes de que la 2.5 los descargue.
6. **Una sola fuente de permisos.** Hoy chocan `createdBy`/`userhorse` para leer con `userhorseworkout` para escribir.
7. **Gate A/B:** 6F en Best Times frente a `[-2,2]`/`[-3,2]` en `getStartIn`.
8. **El repositorio git** de la app y del API, y su nombre. Precedente: `lescalona1976/eauction-v2` y `eauction-api-v2`.
9. **Las preguntas del inventario:** consolidadas en [02-INVENTARIO_V231.md](02-INVENTARIO_V231.md), sección «Abierto». La urgente: cerrar `/api/migration/*` y `/api/test/fcm-by-user` en el API actual.
10. **La rotación de credenciales expuestas** (Luis la pospuso el 7-Dic). Ver `sesiones/TRABAJO_20261207.md`.
