# API 2.0: las páginas públicas (portada, privacidad, términos y borrar cuenta)

**Estado:** implementado y certificado el 8-Dic-2026: 62/62 y 168 pruebas. **Publicado y vigente desde el 13-Dic-2026** en `https://api.echronometer.gelfensteinfarm.com/v2/`, sin la marca de borrador.
**Decisión:** 01-DECISIONES, 8-Dic: «Portada, privacidad, términos y borrar cuenta en el API 2.0, como eAuction».
**Maqueta aprobada:** [../sesiones/maqueta_paginas_legales_entrega1_20261208.html](../sesiones/maqueta_paginas_legales_entrega1_20261208.html).
**Textos y sus cambios:** [../legal/CAMBIOS_TEXTOS_LEGALES_20261208.md](../legal/CAMBIOS_TEXTOS_LEGALES_20261208.md).

## 1. Rutas

Son las mismas del API 1, sin sesión. nginx quita el prefijo `/v2`, como en todo el API 2.0.

| Ruta pública | Página |
|---|---|
| `GET /v2/` | Portada: enlaces a las otras tres y el correo de soporte, con «Copiar» |
| `GET /v2/privacypolicy` | Política de privacidad: índice y 20 secciones |
| `GET /v2/termsandconditions` | Términos y condiciones: índice y 22 secciones |
| `GET /v2/deleteaccount` | Cómo borrar la cuenta: 3 pasos, lo que se borra y lo que se queda (02-MAS §3.8) |

**Idioma.** Si el navegador prefiere el español, va en español; si no, en inglés. La marca **EQUITIME CHRONOMETER** se escribe igual en los dos.

## 2. El código (`api_echronometer_v2`)

| Archivo | Qué hace | Molde en eAuction 2.0 |
|---|---|---|
| `src/modules/public/page.ts` | El marco común, que también usará la página del enlace de un trabajo (`/w/`):<br>- `pageLang`, `brand` y `storeBadges`;<br>- `layout`, `pageSecurityPolicy` y `sendPage`;<br>- los colores dorados, claros y oscuros | `sharePage.ts` y `public.routes.ts` |
| `src/modules/public/infoPages.ts` | Las cuatro páginas y sus textos fijos. Lee los textos legales de `assets/legal/` | `infoPages.ts` |
| `src/modules/public/public.routes.ts` | Las cuatro rutas | `public.routes.ts` |
| `assets/legal/{privacy,terms}.{en,es}.json` | Los textos, con la fecha 2026-12-13 (sin `status`: vigentes) | `assets/legal/` |
| `assets/page-logo.png` | El ícono de la app a 192 px | `mail-logo.png` |
| `assets/store-*` | Las insignias oficiales de las tiendas | Las mismas |

**Enlaces de las tiendas:**
- App Store: `id6444242846`.
- Google Play: `com.stelliscorp.eworkout`.

Son los correctos según `lectura_231/lote_06.md:271`.

## 3. Privacidad de las páginas

Las cabeceras de cada respuesta:
- `Cache-Control: no-store`;
- `X-Robots-Tag: noindex, nofollow`;
- `Referrer-Policy: no-referrer`;
- **sin cookies.**

**Política de contenido propia, con un nonce por respuesta.** La de helmet no deja estilos en línea. Permite solo:
- sus estilos y su script;
- las fuentes de Google;
- imágenes `data:`.

No se permiten marcos ni formularios.

**El logo y las insignias van incrustados.** Por eso cada página pesa entre 82 y 112 KB, como en eAuction.

## 4. Certificación (`scripts/certify-pages.mjs`)

Sirve las 8 páginas (4 páginas en 2 idiomas) desde `dist/`, con una base vacía: si alguna página la tocara, fallaría. **Resultado: 62/62.**

En cada página comprueba:
- el código 200;
- el idioma y el texto propio de esa página;
- la marca, el favicon y las dos tiendas;
- las cabeceras de privacidad;
- el nonce;
- que no quede nada de eAuction (subastas, dossiers, Deepgram, Stellis Solutions);
- el correo de soporte;
- en privacidad y términos, que digan que rigen desde el 13-Dic-2026.

Además confirma que el 404 y `/health` siguen igual.

| Página | API 1 en producción (8-Dic, 19:5x) | API 2.0, en proceso |
|---|---|---|
| `/` | 200, 11 KB, 0.73 s | 200, 82-88 KB, 2-9 ms |
| `/privacypolicy` | 200, 38 KB, 0.90 s | 200, 104-112 KB, 1 ms |
| `/termsandconditions` | 200, 37 KB, 0.78 s | 200, 102-110 KB, 1 ms |
| `/deleteaccount` | 200, 15 KB, 0.63 s | 200, 83-89 KB, 1 ms |

Las dos columnas no se miden igual:
- **API 1:** la vuelta completa desde la Mac hasta el droplet;
- **API 2.0:** el tiempo de armar la página dentro del proceso.

Lo que sirve de la tabla es que las cuatro rutas responden igual, con 200.

## 5. Pruebas (`tests/infoPages.test.ts`, 7)

1. La marca, el logo, el favicon y las tiendas de eWorkout, en los dos idiomas, sin restos de eAuction.
2. Los enlaces completos de la portada y el correo con «Copiar».
3. Todas las secciones en el índice, en los dos idiomas, la fecha del 13-Dic y ninguna marca de borrador.
4. Solo lo que hace eWorkout:
   - nada de Deepgram;
   - sí OpenWeatherMap;
   - la ley de Florida;
   - prevalece el inglés.
5. Dentro de los textos, solo `<b>` y enlaces seguros.
6. Borrar la cuenta: «Más», la clave, lo que se borra y lo que se queda.
7. Por HTTP: las cuatro rutas, sus cabeceras, el nonce, el idioma y el 404 de siempre.

## 6. El enlace de un trabajo (`GET /v2/w/:código`, 13-Dic-2026)

**Estado:** certificada en la base de prueba y **en producción desde el 13-Dic-2026, 14:01**. No lleva migración.
**Maqueta aprobada:** [../sesiones/maqueta_enlace_trabajo_entrega3_20261213.html](../sesiones/maqueta_enlace_trabajo_entrega3_20261213.html).

| Archivo | Qué hace |
|---|---|
| `src/modules/public/workoutPage.ts` | La página, sus textos, la vista previa de WhatsApp y «No encontramos este trabajo» |
| `src/modules/public/trackDiagram.ts` | El óvalo, con las reglas de la pista de la app (`track_model.dart`, `track_geometry.dart`) |
| `src/shared/mediaFiles.ts` | Las direcciones de los archivos y su clase (foto, video, voz) |
| `GET /v2/share-logo.png` | El logo para la vista previa cuando no hay fotos |

**Reglas:**
- El código es el permiso. Uno mal copiado y uno que ya no sirve dan la misma página, con 404. Una falla de la base sigue siendo un 500.
- **Archivos:** solo https y solo de nuestro bucket. Se entienden el nombre solo, la URL con `:443`, la URL sin `https://` y varios nombres separados por comas. Uno que ya no está en el bucket se quita solo de la página.
- **Voz:** lo que dice ser `audio/…` es voz, aunque termine en `.mp4`. Hay 594 así en la copia (2023 a 2025); en una muestra de 8, ninguno tenía pista de video.
- **Tiempo:** si el caballo siguió después de la meta, dice «Tiempo total», y la tabla marca la meta, +1F y +2F. La vista previa da el tiempo a la meta, y nunca dice «5F en…» si la meta no se marcó.
- **Velocidad máxima:** no cuenta lapsos de menos de 9 s, como Tendencias. Con la distancia confirmada, se corrige por ella, como la app.
- **Sin óvalo:** un trabajo sin distancia o de más de 6 furlongs.
- `GET /share-links/workout/:code` ahora devuelve las direcciones completas, `kind` en cada archivo y `actualDistanceFurlongs`. Ya no devuelve `uploadedAt`. Ninguna app lo usa todavía.

**Comprobado:** 257 pruebas del API (20 nuevas), `certify-pages` 65/65 y `certify-workouts` 257/257, con los datos de los demás intactos. En Chrome, con trabajos reales de la copia: cargan foto, video y voz, sin desbordes ni bloqueos de la política. **No se probó en Safari.**

**Límites:** WhatsApp decide el idioma de su vista previa; si no pide español, sale en inglés. Una foto muy pesada puede salir sin imagen en la vista previa.

## 6b. El enlace de un caballo (`GET /v2/h/:código`, 14-Dic-2026)

**Estado:** certificada en la base de prueba y **en producción desde el 14-Dic-2026, 19:38**, con `/v2/h/*` en el AASA del dominio (`scripts/droplet/aasa_v2h.sh` del repo de la app; ya en la red de Apple). No lleva migración. Falta abrir un enlace real en los teléfonos.
**Maqueta aprobada:** [../sesiones/maqueta_enlace_caballo_entrega1_20261214.html](../sesiones/maqueta_enlace_caballo_entrega1_20261214.html), con sus dos propuestas. 360: [../sesiones/360_ENLACE_CABALLO_20261214.md](../sesiones/360_ENLACE_CABALLO_20261214.md).

| Archivo | Qué hace |
|---|---|
| `src/modules/public/horsePage.ts` | La página, sus textos, la vista previa de WhatsApp, «Este enlace venció» y «No encontramos este enlace» |
| `HorsesService.publicShareLink` | El caballo del enlace, con las mismas reglas de `resolveLink` (03-CABALLOS, 4.11) |
| `src/shared/mediaFiles.ts` | `mediaItems` y `profilePhoto`: la foto del caballo en cualquiera de las formas de `media`, como el teléfono |
| `workoutPage.ts` → `horseSection` | La tarjeta «El caballo», la misma en las dos páginas |

**Reglas:**
- **La página nunca acepta ni escribe.** Aceptar es en la app. «Abrir en la app» apunta a la misma dirección, como eAuction 2.0: con la app instalada, el sistema la abre en «Aceptar».
- **Muestra** lo que mostraba sin sesión la página de la 2.3.1: foto, nombre, sexo, pelaje, nacimiento, padres, quién lo comparte y el nivel, con lo que ese nivel podrá hacer. **Nunca** trabajos, comentarios ni usuarios.
- **Solo los enlaces nuevos.** El viejo `/api/horse/share?ref=` lo sigue sirviendo el API 1.
- **Vencido:** 410, con quién lo compartió y sin el caballo. **Mal copiado, caballo borrado o quien lo compartió ya no es Owner:** la misma página 404, sin decir cuál. Una falla de la base sigue siendo un 500.
- **La hora del vencimiento** sale en la de Nueva York en el HTML y el navegador la cambia a la de quien la abre, como eAuction (`expiry`).
- **La foto:** la primera que un navegador sabe mostrar (no HEIC), solo https y solo de nuestro bucket; si ya no está, se quita sola.

**Comprobado:** 281 pruebas del API (14 nuevas, `tests/horsePage.test.ts`, con una de punta a punta: el Owner genera, la página muestra sin cambiar nada y «Aceptar» da el acceso). `certify-horses` 94/94 (5 nuevos de la página), `certify-workouts` 275/275 y `certify-pages` 65/65, con los datos de los demás intactos. **No se vio todavía en un navegador real.**

**Diferencia con la maqueta:** el sexo sale con las palabras ya aprobadas en la página del trabajo («Potranca», no «Potra»).

## 7. Pendiente

1. ~~**Publicar en el droplet**~~ Hecho el 13-Dic con el API 2.0. La carpeta `assets/` va junto a `dist/`: las páginas leen de ahí los textos, el logo y las insignias.
2. ~~**Quitar la marca de borrador**~~ Hecho el 13-Dic, a pedido de Luis. El texto ya está vigente y promete tres cosas que faltan: borrar los archivos y borrar la copia del teléfono al borrar la cuenta (punto 4), y la página `/w/:código`.
3. **Las consolas de las tiendas:** cambiar los enlaces de privacidad y de borrado a `…/v2/privacypolicy` y `…/v2/deleteaccount`. Sus
   secciones de datos tienen que coincidir con el texto (ver la lista de cambios).
4. **Los compromisos de la 2.5** (aprobados el 8-Dic):
   - ubicación aproximada;
   - quitar los permisos sin uso;
   - borrar la copia del teléfono al borrar la cuenta;
   - borrar los archivos al llegar el almacenamiento.
5. **La app 2.5:** hecho el 9-Dic. Abre las páginas del mismo API con el que habla (`AppConfig.termsUrl` y `privacyUrl`, sobre `apiBaseUrl`): contra la Mac, las de la Mac; en producción, `/v2/...`, que dan 404 hasta el despliegue, igual que todo el API 2.0.
6. **El API 1** sigue sirviendo sus páginas hasta que se retire.
