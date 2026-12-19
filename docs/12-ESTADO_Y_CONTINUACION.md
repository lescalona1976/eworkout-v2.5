# Estado y continuación de eWorkout 2.5

**Para retomar, empieza aquí.** Actualizado: 18-Dic-2026 (Costa Rica).

**16-Dic: cierre (20:46).** Todo con commit y push: `b252f82` (videos) y `6ff1f35` (cuatro arreglos), 563/563. Bitácora: `sesiones/TRABAJO_20261216.md`.
- **Videos nuevos de la bienvenida y la ayuda «?», con el look de la 2.5,** aprobados por Luis en 5 tandas.
  - Sin audio, con textos que van saliendo y fondo estilo C, cada uno con su ilustración.
  - Son 14 de bienvenida y 34 de ayuda (0–11 y 13–17).
  - Se hacen con `tool/video/`: capturas con la cuenta de demostración y armado a 30 fps.
  - Documento para eAuction en su repo (`docs/HANDOFF_VIDEOS_BIENVENIDA_Y_AYUDA_20261216.md`, ya con su commit).
- **Publicados en carpetas nuevas `videos_v25`** (`scripts/droplet/videos_v25.sh`, con el md5 de cada archivo). La 2.3.1 sigue con sus videos en `videos`.
  - El API 2.0 lleva `HELP_VIDEOS_BASE_URL` apuntando a `videos_v25`; se vuelve atrás con `--undo-env`.
  - La bienvenida de la app sale de `onboarding/videos_v25`.
- **Temas nuevos de la ayuda:** el 16, «Tendencias», y el 17, «Compartir y recibir caballos» (`scripts/droplet/help_16_17.sh`).
  - Sus videos están en las dos carpetas: la 2.3.1 los ve al final de su lista.
  - La fila 12 no se toca: la 2.3.1 la usa por posición para «Funciones del caballo».
- **Cada «?» abre su video:** Tendencias el 16, el visor del en vivo el 5, Perfil el 14, y Usuarios del caballo y Recibir un caballo el 17.
- **Arreglos:**
  - «Copiar» un enlace cierra la hoja de compartir, de un trabajo o de un caballo, y el aviso se ve;
  - en el Calendario, con letra grande, el conteo baja de línea en vez de partir «Wednesday»;
  - en el grabador de Android, las dos condiciones de versión para el lint del release (traspaso de eAuction).
- **Luis compiló: «las ayudas salen muy bien».**

**16-Dic, después del cierre (hasta las 22:20):** todo con commit y push; `main` igual que `origin/main`.
- **La regla del agendador, con la hora** (`c0f0769`, 564/564; `sesiones/360_AGENDADOR_HORA_20261216.md`): solo cronometra quien agendó, y los demás, desde la hora exacta. **Falta la prueba de Luis en los teléfonos.**
- **El clima en el A34, sin esperar 15 s** (`dda85aa`, 566/566; `sesiones/360_UBICACION_AL_INSTANTE_20261216.md`): la última ubicación conocida de hasta 2 horas se usa al instante, y la de ahora se busca por detrás. **Probado por Luis a las 21:49:** «el clima sale rapidito».
- **eAuction:** apéndice en `docs/HANDOFF_UBICACION_DEL_CLIMA_20261211.md` de su repo (aa3b5da). El 18-Dic, eAuction lo aplicó y avisó de la búsqueda trabada; aquí quedó arreglado ese mismo día (567/567).

**18-Dic: cierre.** Todo con commit y push; 570/570. **Para mañana:** Luis sube a la prueba de Android y a TestFlight; en el A34, la 2.5 de Play encima de la 2.3.1; probar el borrado en la nube con una cuenta nueva y el agendador con la hora. Detalle abajo y en `sesiones/TRABAJO_20261218.md`.

**18-Dic:** la búsqueda trabada de la ubicación, arreglada (traspaso de eAuction, `5e2942c`, 567/567). **La red local, quitada del `Info.plist`** (doc 01, 9-Dic). **La importación de la 2.3.1, probada por Luis en el iPhone** (2.3.1 de la tienda, dos trabajos en modo avión y la 2.5 encima): llegaron los dos trabajos, la foto y la nota de voz; el video no, porque la 2.3.1 anotaba `.mov` y guardaba `.mp4`. **Arreglado y certificado con la copia real del iPhone de Luis** (570/570; `360_DATOS_231_20261212.md` § 10): también cubre el caso de Android, con la fecha que agrega el grabador. **Listo para subir a la prueba de Android y a TestFlight** (Luis, 18-Dic). **El borrado de archivos en la nube, encendido a las 21:38** (`scripts/droplet/borrado_nube.sh`); falta probarlo con una cuenta nueva. Opcional, a decisión de Luis: limpiar los registros de depuración. Recomendado, a decisión de Luis: encender el borrado de archivos en la nube y limpiar los registros de depuración. Bitácora: `sesiones/TRABAJO_20261218.md`.

**Pendientes al cierre del 16-Dic** (lo de antes del 16 sigue vigente abajo):
1. **Pruebas de Luis en los teléfonos:**
   - el enlace de un trabajo en Android (Luis comparte y Dellys lo abre en el Samsung);
   - el aviso de subir de nivel;
   - la baja desde el panel;
   - el aviso general en Android;
   - la importación de la 2.3.1;
   - borrar una cuenta nueva y ver que se limpia el teléfono;
   - copiar un enlace y ver el aviso;
   - Android en release, sin la advertencia del grabador.
   - la regla del agendador con la hora: en otro teléfono, antes de la hora sale «Desde las …» sin botón, y a la hora exacta aparece el botón;
2. **Decisiones de Luis antes de las tiendas:**
   - ~~encender el borrado de archivos en la nube~~: encendido el 18-Dic (falta probarlo con una cuenta nueva);
   - la lista para las tiendas: bundle a Play, TestFlight y la prueba con Iván y Karelis;
   - ~~la pregunta abierta de quién cronometra un agendado~~: resuelta el 16-Dic, con la hora (implementado, 564/564; falta verlo en los teléfonos).
3. **Seguridad:**
   - rotar las credenciales;
   - los dos huecos del API 1 (IDOR por `idUser` y la clave en claro de `forgotPassword`), vivos mientras esté la 2.3.1.
4. **Al apagar el API 1:** mudar los videos. Hoy los sirve su `express.static('assets')`, incluidos `videos_v25`.

**14-Dic, noche: cierre (22:55).** Todo con commit y push (app hasta el cierre; API `a075dd5`). Bitácora: `sesiones/TRABAJO_20261214.md`.
- **Recibir un trabajo por enlace,** hecho según la maqueta aprobada. En la app (`31a8a46`): la pantalla «Te compartieron un trabajo», que abre directo si ya lo ves; la píldora azul «Compartido · nombre» y «⋯», con favorito y «Quitar de mi cuenta». En el API, la migración 008 (`a075dd5`; certify-workouts 305/305). **En producción desde las 21:15:** la 008 con `scripts/droplet/m008_prod.sh`, el API publicado y `/v2/w/*` en el AASA (la red de Apple puede tardar hasta un día).
- **La 2.3.1 en iPhone y los enlaces nuevos:** se acepta que no los abra; la gente migra a la 2.5 (doc 01). Obligar a actualizar: la 2.5 ya lo hace con el 426 `UPDATE_REQUIRED` (`app_version_policy`).
- **Un solo mensaje de «Sin conexión» y «El servidor no responde»** (pedido de Luis, `c852a51`, 557/557). Es el de «Mis dispositivos»: `AppLoadFailure` en las cargas (la bandeja, los inicios de sesión, usuarios del caballo y el impacto de borrar) y su versión compacta `AppErrorMessage` junto al botón, en hojas y formularios. La franja de arriba no cambia. **Luis lo compiló y en teoría funciona;** si ve algo, avisa.
- **Recibir un caballo por enlace: probado por Luis** (Dellys en el Samsung → Luis en el iPhone).
- **Pedir cambios al entrar a Caballos, Trabajos y Calendario** (`a74c2a5`, 558/558), como la 2.3.1, no más de una vez cada 30 s. **Probado por Luis: «sin demora alguna».** Antes, un cambio hecho en otro teléfono tardaba hasta 5 minutos (validado en producción; doc 06 § 7, doc 01).
- **El enlace de un trabajo abrió Safari en el iPhone (22:52):** la app está bien y el dominio sirve `/v2/w/*` desde las 21:15. La red de Apple (`app-site-association.cdn-apple.com`) todavía tenía la copia anterior: su robot pasó por última vez a las 20:38. **Luis decidió esperar a mañana, sin tocar nada.**
- **15-Dic, 15:40: recibir un trabajo por enlace, probado por Luis en el iPhone.** La red de Apple tomó `/v2/w/*` el 14-Dic a las 23:44. Con la app reinstalada, el enlace abre la app directo y pregunta lo esperado (bitácora del 15-Dic, con la lección para futuras rutas de enlaces en iOS). **Falta:** el sentido contrario en Android (Luis comparte y Dellys lo abre en el Samsung).
- **Falta también, de Luis en los teléfonos:**
  - el aviso de subir de nivel;
  - la baja desde el panel;
  - el aviso general en Android;
  - subir el bundle de Android a Play.

**14-Dic, el panel PHP:** escrito el traspaso para su sesión (`sesiones/HANDOFF_PANEL_API2_20261214.md`) y el script que lo sube (`scripts/droplet/subir_docs_panel.sh`). **Subido a las 14:20** a `docs/` del panel, 17 archivos. **Plan revisado y aprobado por Luis** con tres correcciones; respuesta subida a las 15:32 (`sesiones/RESPUESTA_PLAN_PANEL_20261214.md`). **El panel ya tiene en producción** el plan completo (S1 a S4, A, B y C), revisado aquí hasta `3c09dcb`. Aviso real probado en iPhone (2.5) e iPad (2.3.1); **falta Android, y hasta entonces no va ningún aviso general**. Faltan pruebas de Luis: aviso en Android, caballo con dueño y contraseña nueva vistos desde la 2.5. En vivo espera a que haya datos. **De nuestro lado:** un trabajo dado de baja en el panel no desaparecía de la 2.5.

**14-Dic, la baja del panel:** estudiada (`sesiones/360_BAJA_TRABAJO_PANEL_20261214.md`) y resuelta con un trigger en la base, la **migración 007** (`trg_workout_status_off`). No cambian ni la app, ni el API, ni el panel. Certificada en `echronometer_test` (275/275; 268/275 sin ella). **En producción desde las 18:28** (`scripts/droplet/m007_trigger_prod.sh`; se quita con `--undo`). **Falta la prueba real:** dar de baja desde el panel un trabajo de prueba y ver que sale del iPhone.

**14-Dic, el enlace de compartir un caballo** (`sesiones/360_ENLACE_CABALLO_20261214.md`): no había página ni la app lo abría. **Hecho:** la app abre `/v2/h/` y el viejo de la 2.3.1 en «Aceptar» (536/536). **Maqueta de la página aprobada.** **La página `/v2/h/` hecha en el API 2.0 y validado el proceso** (19:12; `api_v2/05-PAGINAS.md` § 6b; 281/281, `certify-horses` 94/94). **En producción desde las 19:37, con `/v2/h/*` en el AASA** (ya en la red de Apple). **Falta:** la prueba de Luis en los teléfonos con la 2.5 recompilada (en Android, build de release o «Abrir enlaces compatibles»). **Aviso de subir de nivel** al aceptar, hecho y certificado (539/539). ~~El enlace de un trabajo~~: hecho y en producción el 14-Dic, 21:15 (ver el cierre de arriba).

**14-Dic, la firma para las tiendas:** Android firma `release` con la llave de subida de la 2.3.1 (alias `upload`, SHA1 4A:B9…73:56, la misma de eAuction), copiada a `android/key.properties` y `android/app/upload-keystore.jks`, que git ignora. Sin ellos, el release se detiene (precedente de eAuction). iOS ya tenía el mismo equipo y la firma automática. **Falta:** que Luis compile el bundle y lo suba a Play.

**13-Dic:** los avisos de trabajos viejos, hechos en el API 2.0 (235/235; certificación 247/247; `api_v2/04-TRABAJOS.md`, 4.2). **La importación de la 2.3.1, hecha en la app** (473 pruebas; `sesiones/360_DATOS_231_20261212.md`, § 8 y 9), con su aviso (opción A de Luis). Bitácora: `sesiones/TRABAJO_20261213.md`.

**Falta de la importación:** la prueba en un teléfono con la 2.3.1 de la tienda. **Ese teléfono no se actualiza todavía.** Sigue el despliegue del API 2.0, empezando por su 360.

**Punto exacto (12:40): el API 2.0 corre en el droplet contra la base de producción `echronometer`.** Migraciones aplicadas, 8 usuarios de la v1 copiados, ranuras puestas, correo y push encendidos, permisos del API 1 cerrados. nginx aplicado por Luis y comprobado desde fuera: `https://api.echronometer.gelfensteinfarm.com/v2/` responde. **Sigue la prueba de Luis con la 2.5 reinstalada,** sin `API_BASE_URL`. Detalle: `sesiones/360_DESPLIEGUE_API2_20261213.md`, § 11. Código nuevo del API: `scripts/deploy/v2-update.sh`.

**Páginas públicas, vigentes desde el 13-Dic** (portada, privacidad, términos y borrar cuenta; sin la marca de borrador). **Los textos prometen tres cosas que faltan:** borrar los archivos al borrar la cuenta, borrar la copia del teléfono al borrar la cuenta y la página `/w/:código`. Van antes de las tiendas. 360 escrito: `sesiones/360_PROMESAS_LEGALES_20261213.md`; las tres recomendaciones, aprobadas. **La limpieza del teléfono, hecha** (13:16; § 9); el API, certificado y en producción; falta probarla en los teléfonos con una cuenta nueva. Sigue la página `/w/` y los archivos en la nube.

**La página `/w/:código`, en producción desde el 13-Dic, 14:01** (`api_v2/05-PAGINAS.md`, § 6). Falta abrir un enlace real en un teléfono. También las notas de voz viejas como voz (app, 486/486); piden compilar la 2.5 de nuevo. **Borrar los archivos de la nube al borrar la cuenta:** en producción desde las 14:51, **apagado** (`sesiones/360_PROMESAS_LEGALES_20261213.md`, § 10). Las fotos viejas unidas por comas ya abren (app, 488/488). **Sigue:** compilar la 2.5 en los teléfonos y el sí de Luis para encender el borrado.

**Pausa de Luis. Al volver:**
1. ~~La cabecera~~: hecha en las seis pantallas principales (`AppMenuBar`) y en las páginas internas (`AppPageBar`), 494/494. Logo y título a la izquierda; ☰ solo en Cronómetro y Trabajos (doc 01). Falta verla en los teléfonos.
   **Letra grande del teléfono:** barras, cronómetro, pantallas, hojas, acceso, ayuda y menú ☰, corregidos (519/519; `sesiones/TRABAJO_20261213.md`, 15:24 a 15:53). Falta verlo en los teléfonos.
   **El reloj del cronómetro siempre en su tamaño:** hecho (526/526; maqueta `sesiones/maqueta_reloj_entrega1_20261213.html`, bitácora del 13-Dic). Los agendados de hoy, el agendado cargado y «En vivo ahora» van en botones de un renglón y sus listas en hoja. Falta verlo en los teléfonos.
2. **Preparar la app para las tiendas** (lista en `sesiones/TRABAJO_20261213.md`, 14:51). ~~La firma de Android~~, hecha el 14-Dic. Lo demás espera el sí de Luis.
3. **Encender el borrado de archivos en la nube.** Espera el sí de Luis.

**Antes de apuntar un teléfono a producción:** borrar la 2.5 e instalarla de nuevo; guarda datos de `echronometer_test`.

## Cierre del 12-Dic

**Hecho:**
- **Fase 7 (en vivo):** cerrada en la app y probada por Luis en los dos teléfonos.
- **Tendencias:** la pestaña y la ficha, también con los trabajos que no cuentan. Probada por Luis.
- **Los datos que la 2.3.1 dejó sin subir:** 360 (`sesiones/360_DATOS_231_20261212.md`) y las cinco recomendaciones aprobadas (doc 01).
- **Salir en la raya («02 Furlongs Plus»):** ya la aceptan el API 2.0 (234 pruebas; 225/225 y 80/80 contra la base de prueba), la app (441/441; se lee «2F+») y el API 1 en producción, aplicado a las 16:36.

Las cinco pestañas ya tienen su pantalla.

**Sigue, en orden:**
1. ~~**API 2.0: no avisar de trabajos viejos**~~ (decisión 2). Hecho el 13-Dic.
2. **La importación de la 2.3.1 en la app:** hecha el 13-Dic, con su aviso; falta la prueba en un teléfono.
3. **Con su 360 y el sí de Luis, desplegar el API 2.0 en producción:** todas las migraciones, porque allá no hay ninguna (corregido el 13-Dic), y la ruta de nginx. Orden: 001, 002, 003, **002c/003c**, 002b, 003b, 004, 005, 005b (con la hora real del corte) y 006. Después, la prueba del en vivo sin señal.
4. **Antes de publicar:** ~~la página `/w/:código`~~ (hecha el 13-Dic), los enlaces del sistema para los caballos, quitar del plist de iOS la red local, limpiar los registros de depuración y rotar credenciales.

**Por comprobar:**
- **Los 29 atascados:** el 13-Dic a las 09:05 no había subido ninguno. Cada teléfono tiene que abrir la 2.3.1 con señal. Se mira en producción, solo lectura: `SELECT COUNT(*) FROM workout WHERE distance = '02 Furlongs Plus'`.
- **Luis, en la 2.5:** un trabajo que salga desde la raya. Debe subir y leerse «2F+».

Bitácora: `sesiones/TRABAJO_20261212.md`.

## Cierre del 11-Dic y para mañana (12-Dic)

**Hecho hoy:**
- **Push 3b:**
  - los dobles se arreglaron en el API;
  - el push real llegó a los dos teléfonos (abierta, segundo plano y cerrada).
- **Clima de la ubicación:** la última posición conocida y precisión media, un freno de 5 minutos y nada en segundo plano (d71b630).
- **Bandeja 3c:**
  - el API está certificado: API e8aed8b, contrato en `api_v2/08-AVISOS.md`, Postman sincronizado con 77 peticiones;
  - la app está hecha (d2abd52, 364/364);
  - Luis la probó en el iPhone con dos push reales (74f722e).
- **La regla del agendador** («solo quien agenda cronometra»; los demás ven el en vivo) quedó registrada abajo, en «Preguntas abiertas», para la fase 7.

**12-Dic, 10:13:** Luis probó en el A34 la bandeja, los push y el clima: bien; y el canal viejo de avisos está borrado. El punto 1 queda cerrado. **El 360 de la fase 7 está escrito** (`sesiones/360_EN_VIVO_20261212.md`) con las 7 respuestas de Luis (doc 01, 12-Dic) y su maqueta (`sesiones/maqueta_en_vivo_entrega1_20261212.html`). **Maqueta aprobada** a las 11:38: el botón «EN VIVO» junto al clima, de 28 de alto. **Hechos a las 11:50 (app e046380, API 8232fd3):** la regla del agendador (API 219/219; arregla el `FORBIDDEN` del Trainer), los recordatorios para toda la gente del caballo y el número del ícono como avisos sin leer (app 372/372). **Falta:** la prueba de Luis en los teléfonos, recompilando por el paquete nuevo. **El API del en vivo, hecho a las 12:12** (`api_v2/09-EN_VIVO.md`; 83/83 contra la base de prueba y Spaces; migración 006 solo en test; API cca1777). **La app del en vivo, hecha a las 13:10** (quien transmite y quien mira; 411/411; `lib/features/live/`). **Sigue:** la prueba de Luis con su cuenta y la de Karelis (gmail), una en cada teléfono, con los caballos Offline o Essential Quality. El push «en vivo» no llega contra el API de desarrollo: se entra por «En vivo ahora», en el cronómetro. Esa tarjeta se queda también con el push (Luis, 12-Dic). **Probado por Luis en los dos teléfonos,** con el push real en el iPhone con la app cerrada. El visor perdía el último lapso al guardar enseguida: corregido (414/414) y probado por Luis a las 13:54. **Con esto se cierra la fase 7 en la app.** La prueba sin señal, al desplegar el API 2.0 (Luis). **Sigue, propuesto:** Tendencias, que está en blanco, empezando por su 360. Bitácora: `sesiones/TRABAJO_20261212.md`.

**La lista del 11-Dic** (1 y 2, hechos; 3 y 4, en el cierre del 12-Dic):
1. **Pruebas de Luis en el A34:**
   - la bandeja;
   - el clima (que no se corte; si la «Precisión de la ubicación de Google» está activa);
   - un solo canal de avisos en Ajustes.

   Para ver avisos nuevos: `SOLO=<inicio del FID> BANDEJA=1 scripts/droplet/push_prueba/run.sh armar`, luego `ensayo` y `enviar`. Usa la credencial de producción, así que va con el sí de Luis.
2. **El 360 de la fase 7** (en vivo), con las 4 preguntas de la regla del agendador.
3. **Al desplegar el API 2.0, con el sí de Luis:** las migraciones 005, 005b (con la hora real del corte) y 006.
4. **Más adelante:**
   - limpiar los registros de depuración;
   - quitar del plist de iOS la red local antes de TestFlight;
   - rotar credenciales.

Bitácora: `sesiones/TRABAJO_20261211.md`.


## 11-Dic: recordatorios validados en los dos teléfonos

**A34 (10:16, Luis):** llegaron los dos avisos y tocarlos abrió el cronómetro con el agendado precargado. Con el iPhone de ayer, **la fase 6 queda validada**. Pruebas opcionales, sin bloquear: el aviso corto con la app abierta, el reinicio del teléfono y borrar deslizando.

**El push en la 2.5 (tramo 3b), 11-Dic:** 360 con las tres fuentes, decisiones de Luis (doc 01), maqueta aprobada, 360 empírico (3 recomendaciones aprobadas) e **implementado** (API `9d37947`; app 341/341). Detalle y prueba de Luis en `sesiones/360_PUSH_20261211.md`. Lo que llega con esto:
- el FID;
- la hoja única «¿Te avisamos?» al entrar;
- el canal `equitime_avisos` con `first_call`, también para los recordatorios;
- la baja del token de la 2.3.1;
- el aviso corto y el toque.

**Falta:** la prueba de Luis (compilar, el FID en `echronometer_test`, un solo canal en Android). La llegada real, al desplegar el API 2.0. Después, el tramo 3c (la bandeja) y la fase 7. Bitácora: `sesiones/TRABAJO_20261211.md`.

**11-Dic, noche:** bandeja hecha en la app (Más → Avisos → Notificaciones, número en Más, tocar el push la marca leída; 364/364). Probada por Luis en el iPhone (21:37 a 21:44): los dos push llegaron y abrieron lo correcto. Falta el A34.

**11-Dic, 20:55:** API de la bandeja certificado (API e8aed8b; contrato en `api_v2/08-AVISOS.md`). Sigue la pantalla de la bandeja en la app. Al desplegar, con el sí de Luis: migraciones 005 y 005b.

**11-Dic, 20:32:** push real probado por Luis en los dos teléfonos (abierta, segundo plano y cerrada; foto, sonido y toque). Clima de la ubicación hecho (d71b630), falta su prueba en el A34. Sigue la bandeja 3c, aprobada.

**11-Dic, tarde:** `sesiones/360_UBICACION_CLIMA_20261211.md` (los cortes de la ubicación del clima en el A34) y `sesiones/360_BANDEJA_20261211.md` con `maqueta_bandeja_20261211.html` (tramo 3c, 4 abiertos).

## Lo que quedaba para el 11-Dic

1. **Luis prueba en el Samsung A34** los recordatorios: 5 minutos antes y a la hora, la hora exacta (hoja de Alarmas), el sonido, el reinicio del teléfono, el toque, el aviso corto con la app abierta y Más → Permisos. En el iPhone ya funcionaron perfecto (10-Dic, 21:15). **A34, 11-Dic: los dos avisos llegaron.**
2. En el mismo teléfono: borrar desde «Agendados de hoy» deslizando (con la pista) y lo demás de la fase 6.
3. Con eso, **el push en la 2.5 (tramo 3b)**: 360 con las tres fuentes y maqueta antes de programar.

## 10-Dic: Android probado

Luis probó en un Samsung A34: el audio del video y lo demás, **bien**. Falla el trazado en negro con la preferencia en rojo: diagnóstico y propuesta en `sesiones/TRABAJO_20261210.md`, Luis decidió dejarlo así (detalle menor; se corrige al reabrir la app). El audio para eAuction va en su `docs/HANDOFF_AUDIO_DEL_VIDEO_20261210.md`. **Fase 3 (volumen) hecha** (304/304; 360 en `sesiones/360_BOTONES_VOLUMEN_20261210.md`): el plugin de eAuction y la franja B alineada. **En Android, las teclas no llegaban a Flutter** (la vista sin el foco): la `MainActivity` se las entrega; **Luis lo probó en el A34 a las 17:45: funciona.** El cronómetro queda en vertical sin la cámara (opción A de Luis); el instante en horizontal al cerrar la cámara girado queda vacío (306/306). **iPhone 16e: los botones funcionan** (registro de Luis, 10-Dic). Falta el resto de los 8 puntos del 360 y el iPhone. **Ranuras:** Luis y Karelis, 2 aparatos; Iván, 3; los demás, 1 (`user_device_limit` estaba vacía); sembrado en `echronometer_test` el 10-Dic (Karelis: la cuenta de gmail). En producción, con la migración 001 al publicar. Pendiente: quitar el registro de diagnóstico de los sonidos; **Fase 6 (programado), 10-Dic:** maquetas 1 y 2 aprobadas; hechos los datos, `AppMonthCalendar`, la hoja «Agendar», la tarjeta del agendado en la ficha y el cronómetro con la franja y «Agendados de hoy» y la pestaña Calendario (322/322); **los recordatorios, hechos el 10-Dic** (5 minutos antes y a la hora para quien cronometra; 360 y maqueta aprobada; 329/329). **iPhone probado por Luis (21:15): los dos avisos, el toque y guardar, bien.** Falta el Samsung A34 (la hora exacta y el reinicio). Borrar desde «Agendados de hoy» deslizando, hecho (331/331), falta su prueba. Después, el push en la 2.5 (tramo 3b, con su 360). Sigue la fase 7 (transmisión).

## Lo que quedó para el 10-Dic

1. **Luis prueba en un Android** el sonido de la app en el video:
   - con el micrófono apagado (debe oírse el cronómetro);
   - con el micrófono encendido (como antes);
   - tomando una foto mientras graba (el video debe terminar bien).

   En Android 7 a 9 no hay sonido de la app: el sistema no lo permite.
2. **Luis prueba en el teléfono** el zoom a la vista mientras graba, y lo que falta de las fases 2, 4 y 5.
3. Con la confirmación de Android:
   - se quita el registro de diagnóstico de los sonidos (`AudioChronoSounds` y `_startRecording`);
   - se pregunta a Luis si se lleva el arreglo del audio a eAuction 2.0, que tiene el mismo defecto.
4. **Sigue la fase 3 (volumen)**, con su maqueta.

## Dónde estamos

- **Cronómetro, fase 1 completa (9-Dic, 18:29):** la pantalla y los gestos, guardar local (un trabajo por caballo, la distancia), los sonidos, la pantalla encendida, la hoja de salir, retomar (un borrador por cuenta) y las pruebas por perfil y escenario (bitácora `TRABAJO_20261209.md`). **Luis la probó en el teléfono el 9-Dic, 19:46: los sonidos y lo demás, bien.** Siguen las fases 2 a 7 (clima, volumen, nota y comentario, cámara, programado, transmisión), cada una con su maqueta.
- **Cronómetro, fase 2, el clima (9-Dic):** maqueta aprobada; API `GET /v2/weather` hecho y certificado 24/24 (`api_v2/07-CLIMA.md`). **La app, hecha (19:56, 261/261):** el renglón en °F y mph, la hoja previa una vez, reintentar hasta guardar, el borrador y Permisos. Postman 71/71 y publicada (20:03). Falta la prueba de Luis en el teléfono (reiniciar `dev.sh` antes). **Siguen las fases 4 y 5 (Luis, 20:03), antes de la 3.**
- **Cronómetro, fase 4, la nota de voz y el comentario (9-Dic, 20:14, 270/270):** con la maqueta 2 ya aprobada. La nota antes, durante (sin hoja, «Detener nota») y después; el comentario; las insignias; el borrador; a cada trabajo de la sesión. Falta la prueba de Luis en el teléfono. Sigue la fase 5 (cámara).
- **Cronómetro, fase 5, la cámara (9-Dic, 20:26, 276/276):** la de eAuction 2.0 con la maqueta 2 ya aprobada (cuadros 4 y 5). La hoja de la primera vez, la foto, grabar la pantalla al arrancar con la cámara abierta (y detener la detiene), el video y las fotos con el trabajo, públicos como en la 2.3.1; sin permiso, la hoja de los ajustes; atrás cierra la cámara. Luis la probó (9-Dic, «muy buena») y pidió dos arreglos, ya hechos: los sonidos con la cámara grabando (el silencio en bucle no sirvió y se retiró; la causa real era el audio del video, ver abajo) y cerrar la cámara al terminar el trabajo. Después, la ayuda «Para no perder la salida» al arrancar sin grabar (3 veces o hasta «Entendido»; 280/280). Falta su segunda prueba. Después, la copia en las fotos del teléfono y la pregunta «Archivo grande» (285/285); «Primera llamada» se queda visible. Y la preferencia «Videos grandes con datos móviles», solo del teléfono, con «Preguntar» de entrada (289/289). **El audio del video** (`360_AUDIO_DEL_VIDEO_20261209.md`): sin micrófono, el video lleva el sonido de la app; iOS probado por Luis («funciona»); Android 10 o más nuevo hecho (compila con javac), falta la prueba en un Android. El zoom queda a la vista mientras graba, con el pellizco (290/290). **Sigue la fase 3 (volumen).**
- **Meta (Luis, 7-Dic):** API 2.0 y 2.5 en la primera semana de enero de 2027. No se parcha más el API 1.
- **Método (como eAuction):** tramos verticales: documento → base de prueba → endpoints del API 2.0 con Postman → pantallas → prueba de Luis.
- **La app** (`lescalona1976/eworkout-v2.5`) tiene:
  - el tema dorado, los tokens y los componentes `App*`;
  - drift y el cliente del API;
  - las 5 pestañas; Caballos ya tiene sus pantallas y las demás siguen en blanco;
  - **el arranque, el ícono y la bienvenida** (maqueta 5);
  - **el acceso conectado al API** (maqueta 4): login, olvidé mi clave, crear cuenta, verificar el código, límite de aparatos, Face ID o huella y la renovación de la sesión;
  - **la conectividad igual a eAuction**: la franja, `AppAsyncView` y `load_state`;
  - **«Más» (tramo 2, 8-Dic)**, según la maqueta aprobada sin el cuadro 3: la lista por secciones de eAuction, Perfil (correo de solo lectura), Cambiar clave, Mis aparatos y accesos, Preferencias del cronómetro (las 12 de la 2.3.1, local primero y sincronizadas con `/me/preferences`), Apariencia, Idioma, Permisos, Bienvenida, Acerca de, Soporte, Privacidad, Términos, Limpiar caché, Cerrar sesión y Borrar cuenta. La foto responde «todavía no se pueden subir fotos» (503 del API) hasta que haya almacenamiento.

  - **Caballos (tramo 3, 8-Dic)** con la sincronía local primero:
    - drift en esquema 2: `horse`, `userhorse`, `outbox` y `sync_state`;
    - el motor de la sincronía en `lib/core/sync/`, que Trabajos reusa: cola por entidad, espera creciente, fusión por campos en el 409, cuarentena con su motivo, bajada por cursor, bajas y cambio de cuenta sin perder nada;
    - las pantallas de la maqueta entrega 2: lista, tarjeta con accesos directos por nivel y «⋯», ficha con pestañas, alta y edición, usuarios, compartir y recibir por enlace, borrar para todos y «Por subir»;
    - el botón del cronómetro con la regla de la 2.3.1 (decisión de Luis del 8-Dic);
    - **los ajustes de Luis al probar (8-Dic, de 13:49 a 14:02):**
      - accesos directos en una fila de botones de solo ícono, en la tarjeta y en la ficha;
      - la estrella es un botón, separada de «⋯»;
      - avisos cortos que dicen que el cambio quedó hecho, nunca si subió; «Por subir» solo si algo quedó atascado;
      - en el formulario, la foto arriba como en el perfil (cambiarla llega con el almacenamiento de archivos);
      - el sexo con su símbolo y su color, como eAuction (`AppMdiIcon` y `flutter_svg` 2.3.3);
      - ordenar la lista en una hoja: nombre (el de entrada), fecha de registro y fecha de nacimiento.

  Analyze está limpio y pasan **122 pruebas**. Todo está en GitHub; el último commit del día es el de este cierre. **Luis lo
  probó en el simulador y lo aprobó** («se ve bien»). Paquetes nuevos del día: `share_plus` y `flutter_svg`; tras ellos hay que
  compilar completo.
- **Luis lo probó en el simulador de iPhone el 7-Dic:**
  - funcionan crear cuenta, verificar con el código de prueba, olvidé mi clave y el login hasta las 5 pestañas;
  - la bienvenida no sale en ese simulador porque tiene los datos de la 2.3.1, que la tenía apagada: es lo aprobado (ver 01).
- **Tramo 1, acceso:**
  - **El diseño:** maqueta 4 aprobada ([sesiones/maqueta_acceso_entrega4_20261207.html](sesiones/maqueta_acceso_entrega4_20261207.html)), con su 360 en [sesiones/360_ACCESO_20261207.md](sesiones/360_ACCESO_20261207.md).
  - **El documento de los endpoints**, aprobado: [api_v2/01-ACCESO.md](api_v2/01-ACCESO.md).
  - **La base de prueba `echronometer_test`** en el droplet: una copia de producción más los 8 usuarios de la base v1. Producción no se tocó.
  - **El API** (`~/Development/APIs/api_echronometer_v2`): los endpoints de acceso están hechos y certificados 83/83, con 86 pruebas.
  - **Postman:** la colección «Equitime Chronometer API 2.0» (19 peticiones) y el entorno «Equitime Chronometer Local».
  - **Para trabajar en local:** `scripts/dev.sh` abre el túnel y el API de un golpe.
- **GitHub:** `lescalona1976/eworkout-v2.5` y `lescalona1976/echronometer-api-v2`, privados. El CI del API está activo desde el 8-Dic; el token no tiene el permiso `workflow`, así que los cambios en `.github/workflows` se hacen por la web.
- **Bitácora del día:** [sesiones/TRABAJO_20261207.md](sesiones/TRABAJO_20261207.md).

## Siguiente paso

**9-Dic, tarde (Luis prueba en su iPhone 16e contra el API de la Mac):**
- **Antes de TestFlight y de la prueba en Android de Iván y Karelis**, cuando Luis avise:
  1. desplegar el API 2.0 en el droplet, con su sí;
  2. quitar del `Info.plist` `NSLocalNetworkUsageDescription` y `NSAppTransportSecurity` (doc 01, 9-Dic);
  3. confirmar en producción `…/v2/privacypolicy` y `…/v2/termsandconditions`; la app ya los abre.
- **La página `/w/:código`** (abrir un trabajo compartido) **falta implementarla en el API**: la maqueta, entrega 2, está aprobada desde el 8-Dic. Hoy el enlace se crea, pero da 404 también contra la Mac. Hay que hacerla antes del despliegue.

**9-Dic, 13:44 (cambiar el caballo de un trabajo):**
- **Hechos y probados por Luis:** la nota de voz y tocar el caballo del carrusel para abrir su ficha (`4ace889`). La maqueta de «Cambiar caballo» está aprobada (`de1ec6c`).
- **El API 2.0 está hecho y certificado** (API `bcdfda0`; 189/189 en `echronometer_test`, pruebas 184/184; 04 §4.2b y §10):
  - el PUT de 4.2 cambia el caballo con bajas y marcas;
  - `GET /workouts/:id/horse-change` hace la vista previa.
- **La app está hecha (13:53):** la fila «Caballo» en Datos, la hoja con «Actual», la confirmación (nombres, cuántos o el texto general) y la cola. Un rechazo va a «Por subir». Análisis limpio y 196/196.
1. **Luis prueba** (no hay paquetes nuevos):
   - como Owner, cambiar un trabajo de caballo, con y sin señal;
   - como Trainer, en uno suyo y en uno ajeno;
   - en otro teléfono, de un usuario que deja de verlo: el trabajo se va.
2. **Luego, el tramo del cronómetro**, con la nota de voz «durante».
3. **Abierto para Luis:** cambiar quién ve un archivo ya subido; abrir en el visor lo que todavía espera.

**9-Dic, 12:18 (nota de voz):**
- **Hecha la nota de voz** en «Agregar», como eAuction: se graba en la misma hoja, con tope de 10 minutos; nunca se pierde lo grabado; va por la cola como audio «después». Análisis limpio y 181/181 pruebas. Luis ya probó la galería.
1. **Luis prueba** con una compilación completa (paquete nativo nuevo `record` y permisos): grabar, «Listo», «Descartar», negar el micrófono, el modo avión y escucharla en «Audios».
2. **Sigue el tramo del cronómetro**, con la nota de voz «durante» desde su pie.
3. **Abierto para Luis:** cambiar quién ve un archivo ya subido; abrir en el visor lo que todavía espera.

**9-Dic, 12:02 (galería del trabajo):**
- **Hecha la galería:** «Agregar» (foto, video y del teléfono), con Público o Equipo; lo agregado se ve al instante con su estado (subiendo, «Sin subir», espera el Wi-Fi con «Subir ahora») y sube solo; quitar con confirmación; la lectura tolerante (P11). drift en esquema 6. Análisis limpio y 175/175 pruebas.
1. **Luis prueba** con una compilación completa, porque cambió `Info.plist` (micrófono): agregar foto, video y varios del teléfono; el modo avión; quitar; un video grande con datos móviles.
2. **Sigue la nota de voz:** un paquete de grabación nuevo, «Grabar nota de voz» en «Agregar», el permiso del micrófono en Android y el tope de 10 minutos como eAuction.
3. **Luego, el tramo del cronómetro.**
4. **Abierto para Luis:** cambiar quién ve un archivo ya subido; abrir en el visor lo que todavía espera.

**9-Dic, 11:38 (tramo de archivos):**
- **El API de archivos** está hecho y certificado (55/55, el 9-Dic). La llave de Spaces va al droplet con el despliegue, y la pone Luis.
- **La maqueta de fotos y archivos** está aprobada.
- **En la app ya está la foto del caballo y la del perfil**, por la cola `file_upload` (drift, esquema 5): se ven al instante, suben solas y nunca se pierden. Análisis limpio y 163/163 pruebas.
1. **Luis prueba** con una compilación completa, porque cambió `Info.plist`: la portada, el formulario, crear un caballo con foto y el modo avión.
2. **Sigue la galería del trabajo:**
   - «Agregar»: foto, video y archivo del teléfono;
   - los estados de subida y «Subir ahora»;
   - la lectura tolerante (P11).
3. **Después, la nota de voz:** un paquete de grabación nuevo y el permiso del micrófono en iOS y Android.
4. **Luego, el tramo del cronómetro.**

**9-Dic, 09:47 (cierre de la mañana):** hechos la zona horaria (API `aab01e1` y teléfono `45ab57f`), la ficha nueva del caballo con su lista de trabajos, las pestañas segmentadas, la miniatura del video, «Último trabajo», la navegación v3 y el menú lateral (propuesta A, que Luis aprobó en el simulador). La app tiene analyze limpio y 148/148 pruebas. Detalle en [sesiones/TRABAJO_20261209.md](sesiones/TRABAJO_20261209.md).
1. **Lo que sigue: el tramo del cronómetro** (propuesta de Claude, pendiente del sí de Luis). Es el corazón de la app y lo que destraba lo demás:
   - el cuerpo de la pestaña 0, que hoy es provisional;
   - el alta de trabajos, que guarda `utcOffset`;
   - Cámara, Nota y Comentario;
   - apagar ☰ y «Trabajos» con el trabajo corriendo.
   Se empieza como todo tramo: grep en `docs/` y en `lectura_231/`, las tres fuentes (droplet, la 2.3.1 y eAuction 2.0), y luego el 360 y la maqueta. Hay que cerrar antes el abierto «el cronómetro con la opción A o B y la pantalla de entrada».
2. **Luis prueba con calma** con un reinicio completo (`video_frame` es nativo): la ficha, la galería, Trabajos y el menú.
3. **Quedan para su tramo:**
   - el número de avisos en ☰ y «Notificaciones» en el menú (notificaciones);
   - ~~Tendencias y Calendario, que siguen en blanco.~~ Hechas (Calendario, 10-Dic; Tendencias, 12-Dic).

**Para retomar el 9-Dic (cierre del 8-Dic, 22:22):**
1. **Luis prueba en el simulador** lo de la noche (bitácora del 8-Dic, del 21:11 al cierre). Para correrlo: `scripts/dev.sh` en el API y `fvm flutter run --dart-define=API_BASE_URL=http://127.0.0.1:4400`.
   - El túnel 64148 ya no existe (revisado el 9-Dic, 07:47): `dev.sh` abre el suyo.
   - Hay que probar:
     - compartir;
     - los 8 lapsos sin desplazar;
     - las barras de abajo;
     - los visores y los audios;
     - el filtro de varios caballos;
     - «Crear caballo» desde Asignar.
2. **La zona horaria en el teléfono.**
   - Ya está hecho: la 004 del API en `echronometer_test` y drift en el esquema 4 con `workout.utcOffset`.
   - Falta:
     - que el API la acepte en 4.2 y la devuelva en 4.1;
     - tomarla al cronometrar;
     - mostrar las dos horas.
3. ~~La navegación v3 y «Último trabajo» en Caballos~~ (hechos el 9-Dic).
4. **Diagnóstico:** la app imprime `SessionController.refresh =>` y `WorkoutShare =>` cuando fallan. El 401 del 8-Dic venía del túnel de `dev.sh`, cerrado por un pkill de Claude, no de la app.


**8-Dic, 19:50:** las páginas públicas del API 2.0 (portada, privacidad, términos y borrar cuenta) están hechas como eAuction y certificadas 62/62 ([api_v2/05-PAGINAS.md](api_v2/05-PAGINAS.md)). Los textos salen como borrador hasta que Luis los lea; sus pendientes están en el §6 de ese documento.

**8-Dic:** el CI del API quedó activo (Luis lo creó por la web; `0b01126`).

1. **«Más» en el teléfono:** Luis lo prueba en el simulador con `scripts/dev.sh`. Hay paquetes nuevos (`image_picker`, `path_provider`, `cached_network_image`): en iOS, `pod install` corre solo con `fvm flutter run`. Abiertos de este tramo, en la bitácora del 8-Dic (10:20):
   - la foto ya se muestra (8-Dic): la dirección se arma como en la 2.3.1, desde el bucket público `eworkoutspace` (`core/session/profile_photo.dart`). Subirla sigue en 503 hasta que el API tenga almacenamiento (decisión 1: el mismo bucket, prefijo `app/`);
   - el estado real de cada permiso llega con el tramo que lo usa;
   - listas `idUserShared`: se limpian al borrar la cuenta (decisión 3, hecho el 8-Dic, certificación 83/83).
2. **Caballos (tramo 3, 8-Dic):**
   - aprobados el 360, la maqueta entrega 2 y los permisos de Luis (`01-DECISIONES.md`);
   - el API 2.0 está hecho y certificado en `echronometer_test`, con la 002 aplicada: 90/90 y Postman 53/53 (`api_v2/03-CABALLOS.md`).

   **Hecho el 8-Dic:** las pantallas de Caballos en Flutter, con drift y la cola de sincronía, y los ajustes de Luis al probarlas
   (bitácora del 8-Dic, de 13:40 a 14:06). Luis las probó en el simulador y las aprobó.

   **Tramo 4, Trabajos (en curso, 8-Dic):**
   - el 360 está en [sesiones/360_TRABAJOS_20261208.md](sesiones/360_TRABAJOS_20261208.md):
     - del § 11 al § 14, las respuestas de Luis y las recomendaciones N1 a N10, aprobadas;
     - el § 15, la investigación en las tres fuentes, con sus citas;
     - del § 16 al § 20, el carrusel y la navegación;
   - **la navegación está aprobada** en [sesiones/maqueta_navegacion_v3_20261208.html](sesiones/maqueta_navegacion_v3_20261208.html) y en el doc 01, filas del 8-Dic:
     - «Cronómetro» es la palabra única;
     - solo carrusel, sin vista de lista;
     - el ☰ y el logo al centro en Cronómetro y Trabajos;
     - los avisos van en Más;
     - «⇇ Trabajos» es la primera herramienta de abajo;
     - **las tres barras de abajo son una sola pieza**;
   - **la maqueta de Trabajos, entrega 2.1,** está en [sesiones/maqueta_trabajos_entrega2_20261208.html](sesiones/maqueta_trabajos_entrega2_20261208.html), con 14 cuadros y la fuente de cada uno; Luis respondió sus 4 preguntas (360 § 23);
   - **[api_v2/04-TRABAJOS.md](api_v2/04-TRABAJOS.md) está escrito (8-Dic, 17:19)**, con la migración 003 (`api_echronometer_v2/migrations/003_workouts.sql`), la 003b de triggers y `scripts/check-003.mjs`:
     - **la 003 y la 003b están aplicadas en `echronometer_test`** (17:49, con el sí de Luis):
       - verify dio 21 de 21, con las huellas iguales;
       - los 5 triggers quedaron creados por root;
       - Caballos sigue en 89/89 y Más en 83/83;
     - **el módulo `workouts` del API 2.0 está hecho y certificado (8-Dic, 18:45):** `certify-workouts.mjs` 85/85; Caballos 89/89 y Más 83/83 tras la mezcla en `/sync/changes`; tiempos contra el API 1 en 04 § 10 (crear −47 %, editar −38 %, descarga −50 %; favorito +121 ms y borrar +392 ms, explicados allí);
     - **compartir (4.7) y el aviso al crear (4.2) están hechos y certificados (8-Dic, 19:05):** Trabajos 128/128, Caballos 89/89 y Más 83/83. Se sumó `PUT /me/push-token` (02, 3.9), que faltaba;
     - **la página `/w/:código`:** maqueta entrega 2 aprobada (19:25), con las 5 propuestas de «recibir un trabajo»; hecha el 13-Dic, y recibir el trabajo en la app, el 14-Dic;
     - **abierto para Luis:** apuntar el push de producción a la cuenta de servicio del droplet (04 § 9.5);
     - **sigue (Luis, 8-Dic, 20:00):** Postman de Trabajos y, enseguida, **las pantallas de Trabajos en Flutter** con la maqueta 2.1 y la navegación v3 ya aprobadas. Las maquetas de Trabajos no se rehacen.
     - **Postman de Trabajos: 68/68 (20:04).**
     - **La capa de datos de Trabajos en el teléfono está hecha (8-Dic, 20:33).** Está en `lib/features/workouts/`:
       - drift con esquema 3: `workout` (con los lapsos en JSON), `userhorseworkout` y `workoutcomment`. Al migrar, el cursor vuelve a cero para bajar todo;
       - la regla de quién ve, igual que en el servidor;
       - la cola: el trabajo (orden 2, espera a su caballo), las marcas y el comentario (orden 3);
       - la bajada: `workout`, `comment` y `removed`;
       - «Por subir» ya nombra los trabajos;
       - 18 pruebas en `test/features/workouts/`; el total pasa a 141, con el análisis limpio.
     - **Sincronía de un caballo compartido certificada (20:47):** `certify-workouts.mjs` 136/136.
     - **Zona horaria aprobada por Luis (doc 01, 8-Dic):** la hora del lugar manda, cada trabajo nuevo guarda `utcOffset` y, si quien mira está en otra zona, se muestran las dos horas. **Falta implementarla:**
       - la migración del API, que se aplica en `echronometer_test` con el sí de Luis;
       - la columna en drift;
       - la toma al cronometrar;
       - la pantalla.
     - **El carrusel está hecho (8-Dic, 21:11)**, con la maqueta 2.1:
       - las pestañas Trabajo (la pista de eAuction y los lapsos), Galería (subir, apagado hasta que haya almacenamiento) y Datos (el clima en solo lectura, los campos y los comentarios);
       - todas las hojas;
       - las entradas: el botón «⇇ Trabajos» en la pestaña Cronómetro y «Ver sus trabajos» en la ficha del caballo;
       - 141 pruebas en verde. Detalle en la bitácora del 8-Dic, 21:11;
       - **Luis lo probó en el simulador (8-Dic, noche).** Los ajustes de esa prueba están en la bitácora:
         - lapsos que se borraban;
         - direcciones de archivos;
         - «Distancia»;
         - «Crear caballo» fijo y que asigna de una vez;
         - la placa del tiempo;
         - el filtro de varios caballos;
         - solo trabajos con lapsos;
         - la pantalla más compacta;
         - fotos, videos y audios dentro de la app;
       - **drift va en el esquema 4** (`workout.utcOffset`). La migración 004 del API está aplicada en `echronometer_test`;
       - **abierto:** el error al compartir de Luis no se reprodujo. Ya se traducen los códigos; falta la línea de la terminal del API.
     - **Sigue:**
       - la zona horaria;
       - la navegación v3 (☰ y las barras en una sola pieza);
       - «Último trabajo» en la tarjeta del caballo y como orden de entrada de Caballos.
   - **Al construir:** `ChronometerScreen` ya no es provisional a pantalla completa con barra. La pestaña 0 abre el cronómetro sin barra. La palabra «Entrenar» (`horseTrain`) pasa a «Cronómetro».

   **Abierto de la app** (bitácora del 8-Dic, 13:40):
   - los enlaces del sistema (AASA, `assetlinks.json`, dominios asociados e intent filters) para que el teléfono abra `/h/<código>`;
     la ruta y la pantalla «Aceptar» ya están;
   - guardar un enlace recibido sin sesión y usarlo al entrar;
   - la tarjeta PNG al compartir (hoy va el texto con el enlace);
   - importar lo pendiente de la 2.3.1 (360, § 5.7).

   **Para el tramo de Trabajos (Luis, 8-Dic):** agregar el orden «Último trabajo» a la hoja de orden de Caballos (los más
   recientes primero; los que nunca se entrenaron, al final por nombre) y hacerlo **el orden de entrada** en lugar del nombre. Se
   calcula en el teléfono con los trabajos de drift, sin pedir nada nuevo al API. Va junto con el «Último entrenamiento» de la
   tarjeta, que ya tenía la 2.3.1.

   **Pendiente de Luis:**
   - ~~el sí para la página `/h/:código` y el AASA en el droplet~~ (hecho el 14-Dic, 19:37);
   - confirmar el dominio de los enlaces.

   **Hecho:** la 002b (5 triggers) se aplicó en `echronometer_test` con root por `~/.my.cnf`, como en eAuction (`ea7be9d`, 89/89).
   En producción, la 002 y la 002b van al lanzar, con el sí de Luis.

   **Deuda técnica de Caballos:** cuando la 002b sea obligatoria, quitar las bajas que el API escribe por su cuenta, porque
   duplican las de los triggers.

1. **Luis prueba en un teléfono físico**, cuando tenga uno:
   - el ícono y el arranque nativo;
   - la bienvenida;
   - modo avión: la franja «Sin conexión a internet» y la entrada con sesión sin red;
   - el límite de aparatos entre dos teléfonos;
   - Face ID o huella;
   - importar `wa_language` y `wa_isonboarding` en un Android que tenga la 2.3.1.

   Para correrlo:
   - en el API, `scripts/dev.sh --lan`;
   - en la app, `fvm flutter run --dart-define=API_BASE_URL=http://<IP de la Mac>:4400`.

   En el simulador de iPhone basta `scripts/dev.sh` y `http://127.0.0.1:4400`; en el emulador de Android, `http://10.0.2.2:4400`.

   Los abiertos de la app están en `sesiones/360_ARRANQUE_Y_ACCESO_APP_20261207.md`:
   - el «?» con los videos de ayuda;
   - si se hereda el id del aparato de la 2.3.1;
   - el botón de cerrar sesión, que va en Más.
2. **Pendientes del tramo 1:**
   - los ids de Iván y Karelis en `user_device_limit`;
   - el logo para los correos;
   - la comparación en vivo con el API 1.
3. **Al lanzar:**
   - la migración 001 en producción;
   - la copia `v1-prod` de los 8 usuarios, con el sí de Luis.
4. **Abiertos de antes:**
   - los 5 puntos del 06;
   - el cronómetro con la opción A o B y la pantalla de entrada;
   - las placas de los íconos de Karelis en modo oscuro;
   - el bloque A de permisos;
   - las preguntas del 02.

## Preguntas abiertas para Luis

### Quién cronometra un agendado y a dónde lleva su aviso (Luis, 11-Dic, noche; con la fase 7)

**Resuelta.** El 12-Dic (doc 01, regla del agendador) y el 16-Dic, con la hora: solo quien agendó; los demás, desde la hora exacta y con confirmación (`sesiones/360_AGENDADOR_HORA_20261216.md`). Lo de abajo queda como historia.

- **La regla de Luis:**
  - un agendado lo cronometra **quien lo agendó**;
  - a los demás (también al dueño, si no fue él quien agendó), el aviso no les abre el cronómetro: si el trabajo ya arrancó, les abre la **transmisión en vivo**;
  - ya hecho, el aviso lleva al trabajo en el carrusel, que ya funciona así.
- **Cómo está hoy:**
  - `push_host.dart` abre el cronómetro a cualquiera que **pueda** cronometrar el caballo (`CalendarEntry.canRun`, por permiso), no solo a quien lo agendó;
  - los recordatorios locales usan la misma regla (`reminder_plan.dart:85`), según la decisión del 10-Dic: «todos los que cronometran, 5 minutos antes y a la hora».
- **Cruza con esa decisión.** Si solo quien agenda cronometra, hay que redecidir quién recibe los recordatorios y qué abre su toque.
- **Abierto para su 360, con la fase 7** (sin transmisión en vivo no hay a dónde llevar a los demás):
  1. a los demás, antes de que arranque, ¿qué les abre el aviso? (¿el Calendario en su día?);
  2. ¿siguen recibiendo los recordatorios, o solo quien agendó?;
  3. ¿quién agendó para otro, como un dueño que agenda para su entrenador?;
  4. ¿puede otro cronometrarlo igual desde el Calendario, si quien agendó no llega?

Consolidadas en [02-INVENTARIO_V231.md](02-INVENTARIO_V231.md), sección «Preguntas consolidadas», y resumidas en
[01-DECISIONES.md](01-DECISIONES.md), «Pendientes».

## Dónde está cada cosa

| Qué | Dónde |
|---|---|
| La 2.3.1 (solo lectura) | `~/Development/MobileApps/eworkout/v2.0/eworkout` |
| Modelo de trabajo | `~/Development/MobileApps/eauction/v2.0/eauction` y `~/Development/APIs/api_eauction_v2` |
| API actual (copia atrasada) | `~/Development/APIs/api_echronometer` |
| API actual (verdad) | droplet, `~/api_echronometer`, PM2 `api_echronometer`, puerto 4200 |
| Panel PHP de eWorkout | droplet, `/var/www/apps/eworkout` |
| Scripts para el droplet | `scripts/droplet/`. Se copian a `/home/lescalona` y Luis ejecuta con sudo |
| Respaldo de nginx del 7-Dic | droplet, `/var/backups/nginx/apps.gelfensteinfarm.com.backup_20261207_170324_cerrar_privados` |

## Riesgos vivos

- **Credenciales expuestas sin rotar:**
  - las cuentas de servicio de Firebase (eAuction y eWorkout);
  - la clave root de MySQL;
  - la llave de Spaces;
  - el token de GitHub;
  - la clave SMTP;
  - el `JWT_KEY` de `api_echronometer`;
  - la llave de OpenWeatherMap.
- **Huecos de `api_echronometer` registrados, no corregidos:**
  - ~~`/api/migration/*` y `/api/test/fcm-by-user` sin autenticación~~: cerrados el 7-Dic (`/migrate` pide sesión y solo da lo propio);
  - IDOR por `idUser` del cuerpo;
  - `forgotPassword` envía la clave en claro.

  Ver `lectura_231/` y la bitácora.
