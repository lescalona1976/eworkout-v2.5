# 360: abrir el enlace de un trabajo en la app (14-Dic-2026)

**Pedido de Luis (19:45):** «Y luego pasamos a cuando se abre un enlace, cuando comparten un trabajo. … Necesito que evalúes los escenarios, si ya tengo el caballo, si no tengo el caballo, cuando me comparten un trabajo de ese caballo.»

**Estado:** evaluado; las cinco recomendaciones, aprobadas por Luis el 14-Dic. Siguen las maquetas. No se cambió código.

## 1. Lo que hay hoy

**La 2.5 y el API 2.0:**
- **El que comparte:** `POST /v2/workouts/:id/share-links` (04-TRABAJOS, 4.7). Puede compartir el Owner, cualquier trabajo, y el Trainer, los suyos. Elige fotos, videos, audios y «Más información». El enlace no vence.
- **El que recibe:**
  - `/v2/w/<código>` abre **siempre la página web**, con o sin la app. No está en el archivo de Apple ni en el filtro de Android: lo dejamos así a propósito (decisión del 13-Dic).
  - **La app no recibe trabajos.** No hay «Agregar a mi cuenta», ni pantalla, ni tabla, ni rutas del API.
- **Los enlaces viejos** `/api/workout/share?ref=`:
  - en el iPhone con la 2.5 abren la app, porque esa ruta sigue en el archivo de Apple, y la app los pasa a su navegador interno con la página del API 1;
  - en Android abren el navegador.
- **La importación de la 2.3.1** solo trae los trabajos que creó la persona (`createdBy`). Los que recibió en la 2.3.1 no pasan.

**La 2.3.1 (`lib/main.dart`, `_handleWorkoutShare`, leído completo):**
- Abría el enlace en la app.
- Bajaba el trabajo con sus lapsos y lo guardaba **solo en el teléfono**, con un permiso local, sin preguntar.
- Después abría el carrusel.
- Si ya lo tenía, no lo pisaba. No miraba si tenía el caballo.
- Al cambiar de teléfono, o al reinstalar, lo perdía.

**El API 1 del droplet (`getSharedWorkout`, solo buscado):**
- Con la app, devuelve JSON; con el navegador, la página.
- Solo anota al que lo abre en `shareworkout.idUserShared` si llega con sesión. La ruta no pide sesión, así que casi nunca pasa.

**Cifras de producción (lectura, 14-Dic, 19:55):**

| | Enlaces | Trabajos | Quienes comparten | Con destinatario anotado |
|---|---|---|---|---|
| Trabajos | 96, uno ya del API 2.0 | 50 | 8 | **1** |
| Caballos (para comparar) | 42 | — | — | 20 |

El enlace de trabajo se usa poco y casi siempre para mandarlo afuera, a un dueño o cliente.

**eAuction 2.0 (decisión 44):** el enlace abre la app directo en lo compartido, y si no la tiene, la página. Se acepta en una hoja, como «Aceptar» en Caballos.

## 2. Ya decidido (Luis, 8-Dic; doc 01)

Las cinco reglas de «recibir un trabajo», aprobadas con la maqueta del enlace, entrega 2, cuadros 7 y 8:
1. **Lo ve al día** por la sincronización, no como copia fija.
2. **Solo lectura,** con lo que eligió quien compartió. Puede marcarlo favorito, pero no comenta ni ve comentarios.
3. **Desaparece** si lo quita, si lo borran o si quien compartió pierde el permiso.
4. **Si le dan acceso al caballo,** se quita la píldora.
5. **La píldora** es azul: «Compartido · nombre».

Y: **si el caballo ya está en mis registros, el trabajo no es «compartido»:** llega por la vía normal, sin píldora.

## 3. Escenarios

**Quién ve qué hoy, sin enlace** (04-TRABAJOS, la matriz): Owner y Trainer ven todos los trabajos del caballo; el Guest, los de su ventana, desde que entró; el bloqueado, ninguno.

| # | Quien recibe | ¿Ya lo ve en la app? | Hoy | Propuesta |
|---|---|---|---|---|
| 1 | Sin la app o sin cuenta | — | La página | Igual. La página suma «Abrir en la app», que con la app instalada abre la app |
| 2 | Quien lo creó, o quien lo compartió | Sí | La página | **Abre el trabajo en la app,** sin hoja |
| 3 | Owner o Trainer del caballo | Sí, todos | La página | **Abre el trabajo en la app,** sin hoja (regla del 8-Dic: vía normal) |
| 4 | Guest, trabajo dentro de su ventana | Sí | La página | **Abre el trabajo en la app,** sin hoja |
| 5 | Guest, trabajo **anterior** a su entrada | **No** | La página | **Abierto 1** |
| 6 | Bloqueado en el caballo | No | La página | **Abierto 2** |
| 7 | Sin acceso al caballo | No | La página | **Hoja «Agregar a mi cuenta»**; queda con la píldora, en solo lectura (8-Dic) |
| 8 | Trabajo sin caballo (solo lo ve su creador) | No | La página | Como el 7 |
| 9 | Ya lo agregó antes | Sí, compartido | — | Abre el trabajo, sin hoja |
| 10 | Lo agregó y después le dan el caballo | Sí | — | Se quita la píldora; rigen las reglas del caballo (8-Dic). Si es Guest y el trabajo es anterior a su ventana, se queda como compartido |
| 11 | Quien compartió pierde el permiso o borra el trabajo | — | La página dice «No encontramos este trabajo» | Desaparece de su lista (8-Dic) |
| 12 | Trabajo agendado que aún no se corre | No | 404 | Igual, «No encontramos este trabajo», como la página |
| 13 | Enlace viejo `?ref=` de la 2.3.1 | — | Página del API 1 | **Abierto 3** |
| 14 | Recibió varios enlaces del mismo trabajo con distintas opciones | — | — | **Abierto 4** |
| 15 | Trabajos recibidos en la 2.3.1, solo en ese teléfono | Solo en la 2.3.1 | No se importan | **Abierto 5** |

**Por perfil (de quien recibe):** la tabla ya los cubre. Sin sesión, la app guarda el enlace 72 h y lo abre al entrar, como el del caballo (`AppLinkHost`).

**Sin red:**
- Los casos 2, 3, 4 y 9 abren el trabajo desde el teléfono, sin red, si ya llegó.
- Los casos 5 al 8 necesitan la vista previa del servidor: sin red, la pantalla da su error con «Reintentar».
- Lo agregado llega a los otros teléfonos de la cuenta por la sincronización. No se pierde al cambiar de teléfono, a diferencia de la 2.3.1.

**Android e iOS:** hay que sumar `/v2/w/*` al archivo de Apple (con script, como `/v2/h/*`) y al filtro de Android, con `autoVerify`. Desde ese momento, con la app instalada, el enlace siempre abre la app, también en los casos 2 al 4.

## 4. Resuelto por precedente

| Qué | Cómo | Fuente |
|---|---|---|
| Las reglas de lo compartido | Las cinco del 8-Dic | Doc 01 |
| Abrir en la app y, sin ella, la página | Igual que el caballo | eAuction 2.0, decisión 44; `/v2/h/` del 14-Dic |
| Aceptar en una hoja, Cancelar con contorno | Como «Aceptar» en Caballos | Maqueta del enlace, entrega 2, cuadro 7 |
| Sin sesión, esperar a que entre | `AppLinkHost` | 14-Dic |
| Ya lo ve: abrirlo directo | Como la 2.3.1, que abría el carrusel | `_handleWorkoutShare` |

## 5. Abierto, para Luis

**Decidido el 14-Dic:** Luis aprobó las cinco recomendaciones (doc 01). Lo que sigue son las dos maquetas.

1. **Guest y un trabajo anterior a su entrada** (caso 5). Hoy no lo ve, porque su ventana empieza cuando entró.
   - **Recomendación:** dejarlo agregar como compartido, con la píldora y en solo lectura, igual que alguien sin el caballo. Quien comparte eligió mostrárselo.
   - La regla del 8-Dic («si tengo el caballo, llega por la vía normal») no lo cubre, porque por la vía normal no le llega.
2. **Bloqueado en el caballo** (caso 6).
   - **Recomendación:** no lo puede agregar. El bloqueo manda, como en el enlace del caballo, que nunca desbloquea.
   - Ve la hoja con «Estás bloqueado en este caballo: el enlace no cambia eso», y «Agregar» apagado.
3. **Los enlaces viejos `?ref=`** (caso 13).
   - **Recomendación:** que sigan abriendo la página del API 1, sin «Agregar». Son 95, con un solo destinatario anotado, y el API 1 se retirará.
4. **Varios enlaces del mismo trabajo con distintas opciones** (caso 14), por ejemplo uno con fotos y otro sin ellas.
   - **Recomendación:** ve la suma de lo que le compartieron con enlaces que sigan vigentes.
5. **Lo recibido en la 2.3.1** (caso 15). Vivía solo en ese teléfono y la importación no lo trae.
   - **Recomendación:** no recuperarlo. No se puede saber con certeza quién lo recibió (solo 1 anotado en la base), y el enlace sigue sirviendo para verlo en la página.

## 6. Qué hace falta construir (un tramo, como Caballos)

1. **API 2.0:**
   - una tabla de lo recibido: quién, qué enlace y cuándo, en una migración 008, con su certificación en `echronometer_test`;
   - la vista previa con sesión: qué tengo y qué pasaría, como en Caballos;
   - agregar y quitar;
   - que la sincronización lo entregue con el filtro de lo elegido;
   - y que se quite solo en los casos del 8-Dic.
2. **La página `/w/`:** el botón «Abrir en la app». Pide maqueta, sobre la entrega 3.
3. **La app:**
   - recibir `/v2/w/`;
   - abrir directo los casos 2, 3, 4 y 9;
   - la hoja «Agregar a mi cuenta»;
   - la píldora en Trabajos;
   - el trabajo compartido en solo lectura, con «Quitar de mi cuenta»;
   - pide maqueta al día sobre los cuadros 7 y 8 de la entrega 2.
4. **El droplet:** `/v2/w/*` en el archivo de Apple, con script y el sí de Luis.

**Orden propuesto:** las respuestas de Luis → la maqueta al día → el API certificado → la app → el droplet → la prueba en los teléfonos.

## Qué se leyó

- **Completo:**
  - `_handleWorkoutShare` de la 2.3.1;
  - la condición de trabajos propios de `legacy_import.dart`;
  - 04-TRABAJOS (la matriz y 4.7);
  - la decisión del 8-Dic y el 13-Dic en el doc 01;
  - los cuadros 7 y 8 de la maqueta del enlace, entrega 2;
  - `app_link.dart`.
- **Solo buscado:** `getSharedWorkout` del API 1 en el droplet (qué escribe y cuándo) y las cifras de `shareworkout` y `sharehorse` en producción.
