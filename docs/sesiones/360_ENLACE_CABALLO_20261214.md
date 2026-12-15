# 360: el enlace para compartir un caballo (14-Dic-2026)

**Origen:** Luis compartió un caballo desde la 2.5 y el enlace `…/v2/h/<código>` no abre ninguna página: responde 404 en JSON. Con un trabajo (`/v2/w/`) sí la hay.

**Estado (14-Dic):** plan aprobado por Luis («Sí, haz la maqueta y que la app abra el enlace»).
- **B, hecha en la app:** `lib/features/links/` (`app_link.dart`, `pending_link.dart`, `app_link_host.dart`), `app_links` 7.2.2, Android e iOS. 10 pruebas nuevas; 536/536 y análisis limpio. Falta la prueba de Luis en los teléfonos, que necesita C.
- **A, maqueta entrega 1:** `maqueta_enlace_caballo_entrega1_20261214.html` (https://claude.ai/artifact/PVCogWtwoYdhgtUYEgirtb). **Aprobada por Luis** con las dos propuestas («Apruebo la maqueta con las dos»). Sigue programar la página.
- **C:** sin hacer; va con su propio sí.

**Para probar B en Android con un build de depuración:** `assetlinks.json` solo trae la huella de la firma de Play. Con la llave de depuración, Android no verifica el dominio y abre el navegador. Se prueba con el build de release, o activando a mano «Abrir enlaces compatibles» en los ajustes de la app.

## 1. Qué falta: tres piezas, no una

| Pieza | Hoy | Consecuencia |
|---|---|---|
| **Página web** `/v2/h/:código` en el API 2.0 | No existe: 404 JSON | Quien no tiene la app, o lo abre en una computadora, no ve nada |
| **La app abre el enlace** | Hay ruta y pantalla «Aceptar» (`router.dart:242`, `ShareReceiveScreen`), pero ningún paquete de enlaces, sin filtros en Android ni dominios asociados en iOS | **Nadie puede aceptar un caballo compartido desde la 2.5**, ni teniendo la app |
| **Enlaces del sistema en el droplet** | El AASA solo tiene `/api/workout/share` y `/api/horse/share` (los de la 2.3.1) | iOS nunca entregaría `/v2/h/` a la app |

Estaba anotado como pendiente desde el 8-Dic («antes de publicar», doc 12) y en 03-CABALLOS § 4.10 y § 9.

## 2. Propuesta

**A. La página `/v2/h/:código`** (API 2.0, sin migración), como `/v2/w/` y como la de la 2.3.1 (`views/horse_share.ejs`):
- foto, nombre, sexo, color, nacimiento, padre y madre del caballo;
- quién lo comparte, con qué nivel y hasta cuándo sirve el enlace;
- «Abrir en la app» y las insignias de las tiendas;
- vencido o mal copiado: su propia página, sin decir más (410 y 404, como eAuction `/s/`);
- **nunca acepta al abrirse:** aceptar es en la app, con su confirmación (decisión del 8-Dic, 360 de Caballos § 4.6).
- Va con maqueta antes del código y el sí de Luis.

**B. La app abre el enlace,** como eAuction 2.0 (decisión 44: `app_links`, `pending_link.dart`):
- `app_links`; el enlace que llega sin sesión se guarda y se abre al entrar (vence con el enlace, 72 h);
- Android: filtro con `autoVerify` para `/v2/h/` y `/api/horse/share` (los viejos de la 2.3.1); `flutter_deeplinking_enabled` en falso;
- iOS: `applinks:api.echronometer.gelfensteinfarm.com` y `FlutterDeepLinkingEnabled` en falso;
- `/v2/w/` **no** se abre en la app: es la página para quien no la tiene.
- Pruebas automáticas; la prueba en los teléfonos es de Luis, con la app compilada de nuevo.

**C. El droplet** (escritura, con su sí y script auditado): agregar `/v2/h/*` al AASA, sin quitar las rutas viejas. `assetlinks.json` no cambia: es la misma app.

## 3. Escenarios

| Caso | Con A + B + C |
|---|---|
| Tiene la 2.5, con sesión | Se abre «Aceptar» en la app |
| Tiene la 2.5, sin sesión | Entra y después ve «Aceptar» |
| No tiene la app, o en una computadora | Ve la página y las tiendas |
| Tiene la 2.3.1 | Ve la página (la 2.3.1 no conoce `/v2/h/`) |
| Enlace vencido o ya usado por quien dejó de ser Owner | Página «ya no sirve»; en la app, su mensaje |
| Enlace viejo de la 2.3.1 (`/api/horse/share?ref=`) | En la 2.5, «Aceptar»; sin la app, la página del API 1 de siempre |
| Sin señal | La app guarda el enlace y lo abre al volver la señal |

## 4. Resuelto por precedente

- Página pública sin sesión, el código es el permiso, 404/410 sin decir por qué: eAuction `/s/` y nuestra `/w/`.
- Recibir enlaces, guardarlos sin sesión, rutas exactas y no todo el dominio: eAuction decisión 44.
- Qué datos se muestran: la página de la 2.3.1 ya mostraba esos mismos datos sin sesión.

## 5. Abierto

- El sí de Luis al plan; después, la maqueta de A.
- iOS guarda el AASA en la caché de Apple: puede tardar hasta un día en tomar la ruta nueva.

## Qué se leyó

- **Completo:** las rutas públicas del API 2.0 y de eAuction 2.0, la recepción de enlaces de eAuction (`pending_link.dart`, manifiesto, entitlements), la ruta de la 2.5 y el AASA del droplet.
- **Solo buscado:** la página de la 2.3.1 en el API 1, 03-CABALLOS § 4.10 a 4.12 y el doc 12.

## 6. Certificación 360 del aviso de subir de nivel (14-Dic-2026)

**Escrito después de programarlo, a pedido de Luis.** Maqueta aprobada: `maqueta_aceptar_subir_nivel_entrega1_20261214.html`, con las dos propuestas.

**Qué cambió (solo la app):**
- `SharePreview.myAccess`: lee el nivel de hoy, que el API ya mandaba.
- En la pantalla de «Aceptar»:
  - **Al subir:** aviso con el nivel de hoy y el nuevo, más las dos insignias `AccessBadge`, las mismas de la lista de caballos.
  - **Igual o mayor:** el aviso dice el nivel y el botón es «Ver caballo».
- `AppMessage.footer`: el aviso común acepta algo bajo el texto. Opcional: las otras 36 llamadas no cambian.
- Tres textos nuevos, en español e inglés.

**Aguas arriba:**
- La vista previa sale de `GET /share-links/:token` y `/share-links/legacy/:ref`. Las dos pasan por `preview()` del API, que devuelve `myAccess` y `outcome`. Leídos completos en `horses.service.ts`.
- El nivel lo calcula el servidor con `shareOutcome`. El teléfono no decide nada.

**Aguas abajo:**
- Al aceptar, sin cambio: `applyServer`, la sincronización y el aviso corto «Ahora eres {nivel} de {caballo}».
- **«Ver caballo»:**
  - con el caballo en el teléfono, abre su ficha sin llamar al servidor;
  - si todavía no llegó (primera sincronización a medias), lo trae por «Aceptar», que en ese caso no cambia nada, y abre la ficha. Así la ficha nunca dice «ya no está».
- **Pruebas:** 3 nuevas en `horses_screens_test.dart` (sube; igual con el caballo en el teléfono; igual sin él) y la de «Aceptar» de siempre. **539/539**, análisis limpio.

**Escenarios:**

| Tengo el caballo como | Enlace de | Qué veo | Botón |
|---|---|---|---|
| No lo tengo | cualquiera | «Como {nivel}» y su explicación | Aceptar |
| Guest | Trainer u Owner | «Ya tienes… como Guest. Al aceptar, pasas a…» y Guest → {nivel} | Aceptar |
| Trainer | Owner | «…como Trainer… pasas a Owner» y Trainer → Owner | Aceptar |
| Trainer | Guest o Trainer | «Ya tienes… como Trainer: este enlace no cambia nada.» | Ver caballo |
| Owner (también quien lo generó) | cualquiera | «…como Owner: este enlace no cambia nada.» | Ver caballo |
| Bloqueado | cualquiera | «Estás bloqueado…», en rojo | Aceptar, apagado |
| Vencido | — | «El enlace venció…» | Aceptar, apagado |

**Daños colaterales:**
- Ninguna regla cambia: nunca baja ni desbloquea.
- Un API sin `myAccess` cae a los textos de antes. No pasa hoy: el API en producción lo manda.

**Perfiles:** igual para todos. Sin sesión no se ve esta pantalla: el enlace espera a que entre (`AppLinkHost`).

**Sin red:**
- La vista previa necesita la red, como antes, y muestra su error con «Reintentar».
- «Ver caballo» con el caballo en el teléfono funciona sin red.
- «Aceptar» sin red da su error junto al botón, como antes.

**Android e iOS:** Flutter puro, sin nada nativo.

**Leído completo:** `share_receive_screen.dart`, `SharePreview`, `AppMessage` y `preview()`, `accept()` y `resolveLink()` del API. **Solo buscado:** las otras llamadas a `AppMessage` (no usan `footer`).

**Resuelto por precedente:**
- La insignia del nivel es la de la lista de caballos («una pieza, un estilo»).
- El aviso es `AppMessage`, como los demás de esta pantalla.
- La confirmación, `showAppToast`, ya existía.

**Abierto:** nada.

**Falta:** la prueba de Luis en los teléfonos con la 2.5 recompilada.
