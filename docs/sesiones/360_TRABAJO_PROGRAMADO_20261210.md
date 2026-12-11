# 360 — Fase 6: el trabajo programado (10-Dic-2026)

Pedido de Luis (18:19): seguir con la fase 6 del cronómetro, el trabajo programado.

## Qué se leyó

- **Documentación (completa):** `inventario_231/03_workouts_calendario_tendencias.md`, secciones 5 (Agendar), «Ejecución de un workout programado», «Agendar», la propuesta y las preguntas abiertas; `api_v2/04-TRABAJOS.md` §aviso; doc 01 (7-Dic: «sin lapsos solo si es programado a futuro»; pendiente 4, los recordatorios); `360_CRONOMETRO_20261209.md` (N5 y punto 6).
- **La 2.3.1 (comprobado en el código, no solo en el inventario):** `chronometer_page.dart:4033-4060`, el modo UPDATE: mismo id, **fecha programada**, el caballo puede cambiar y la media se suma.
- **El API 2.0 (código):** `workouts.service.ts:77-116`:
  - el alta con `isCalendar = 1` avisa «scheduled»;
  - el PUT con lapsos sobre un agendado lo ejecuta y avisa «executed», una sola vez;
  - el push real va solo en producción (`workouts.notices.ts`, `shared/push.ts`). **El API ya está; no hace falta tocarlo.**
- **La 2.5 (código):**
  - `isCalendar` en drift;
  - `watchScheduled` y `_ScheduledRow` en la ficha del caballo: se ve, pero no se toca;
  - «Agendar» en el menú del caballo con «Llega con el calendario» (`horse_actions.dart:144`);
  - la pestaña Calendario es provisional;
  - el cronómetro siempre crea trabajos nuevos (`createTimed`, `isCalendar: 0`).
  - **No hay** paquete de notificaciones locales ni de push (`firebase_messaging`), y no hay selector de fecha.
- **eAuction 2.0:** no tiene agendar, ni recordatorios, ni selector de fecha. Precedente solo de forma: hojas, `AppPickGroup`, toasts y la cola.
- **La base (`echronometer_test`, copia de producción):**

  | Año | Agendados sin ejecutar | Usuarios | En sesión |
  |---|---:|---:|---:|
  | 2023 | 109 | 15 | 0 |
  | 2024 | 10 | 8 | 0 |
  | 2025 | 35 | 7 | 6 |
  | 2026 | 9 | 4 | 0 |

  El último se agendó el 10-Jun-2026. Ejecutados desde la agenda (por el comentario automático): unos 32 en total. **Se usa poco**, pero lo usan.

## Alcance propuesto: dos partes

**6a. Agendar** (hoja nueva, desde el menú del caballo, y luego desde el Calendario):
- fecha y hora **a futuro** (regla del 7-Dic);
- uno o varios caballos, hasta 6, solo los que puedo cronometrar (`canTrain`);
- la distancia;
- un comentario opcional.

Se guarda local primero: un trabajo por caballo, `isCalendar = 1`, sin lapsos y con `sessionId` si son varios. Sube por la cola y el API avisa a los demás usuarios del caballo.

**6b. Ejecutar un agendado:**
- se toca la fila «Agendado» de la ficha (después también desde el Calendario y el aviso);
- abre el cronómetro con el caballo o los caballos, la distancia y el comentario;
- una franja dice «Agendado para hoy 3:30 pm». Al guardar:
  - **mismo id**, por PUT con lapsos, `isCalendar` 1 → 0;
  - la media se suma;
  - cada trabajo de la sesión recibe su propio caballo y los lapsos.

**Queda fuera, con su propio tramo:**
- la pantalla Calendario (mes, filtros y tarjetas);
- los recordatorios en el teléfono (paquete nativo nuevo);
- recibir el push (`firebase_messaging`, para toda la app).

## Escenarios

| Escenario | Qué pasa |
|---|---|
| Sin red, al agendar | Se guarda en el teléfono y se ve en la ficha al instante. Sube al volver la señal; el aviso a los demás sale entonces |
| Sin red, al ejecutar | Igual que hoy en el cronómetro: local primero, la cola manda el PUT después |
| Sin sesión | No aplica: las pestañas exigen haber entrado |
| Owner / Trainer | Agendan y ejecutan en caballos con `canTrain` |
| Guest / Blocked | No ven «Agendar» (`canSchedule`, `horse_actions.dart:99`); un agendado ajeno se ve sin tocar |
| Otro teléfono (ranuras de 2) | El agendado baja por la sincronización y se puede ejecutar allí. Si se ejecuta en los dos sin red, los dos mandan su PUT: **qué hace el API con el segundo está por comprobar** antes de implementar (ninguno debe perder lapsos) |
| Al agendado lo borran antes de ejecutarlo | Al guardar, si ya no existe, se guarda como trabajo nuevo: nunca se pierden los lapsos |
| Android e iOS | Sin código nativo nuevo en 6a y 6b |

## Resuelto por precedente

1. **Mismo id al ejecutar, `isCalendar` 1 → 0, y la media se suma.** Fuente: la 2.3.1, `chronometer_page.dart:4033-4060`; el API 2.0 ya lo soporta y avisa una vez.
2. **Hasta 6 caballos por sesión, con `sessionId` compartido.** Fuente: la 2.3.1.
3. **Solo caballos con `canTrain`, sin «No asignado».** Fuente: la 2.3.1, formulario de agendar.
4. **Fecha y hora a futuro.** Fuente: doc 01, 7-Dic.
5. **Cada caballo de la sesión recibe sus lapsos.** En la 2.3.1 solo uno, con el primer caballo (defecto). Fuente: el cronómetro 2.5 ya guarda un trabajo por caballo.
6. **Tipo «Breezing» y pista «good» al ejecutar,** como el cronómetro de hoy; se editan después en el carrusel. Fuente: `360_CRONOMETRO`, N5.
7. **Hoja modal y no diálogo; Cancelar con contorno; toast al guardar.** Fuente: eAuction 2.0 y la memoria del proyecto.
8. **Distancias:** la misma lista del cronómetro, con 09–10F si el cronómetro los ofrece. Fuente: inventario, «unificar la lista».

## Abierto (para Luis), con mi recomendación

1. **La fecha al ejecutar:** ¿queda la programada (la 2.3.1) o la real de ejecución? **Recomiendo la real**: el trabajo se corrió entonces, y así el carrusel y las tendencias ordenan bien.
2. **El comentario automático** «Entrenamiento agendado para X»: **recomiendo no generarlo** y dejar solo el que escriba el usuario.
3. **El agrupado automático** de los agendados de hoy en una sesión (la 2.3.1, sin subirlo a la nube): **recomiendo retirarlo.**
4. **Si al ejecutar se cambian los caballos:**
   - **recomiendo** que el caballo quitado siga agendado;
   - y que el agregado sea un trabajo nuevo.
5. **Agendados pasados que nunca se ejecutaron:** **recomiendo** que se puedan ejecutar el mismo día. Los de días anteriores no se ofrecen en la ficha (ya es así); se verán en el Calendario.
6. **Borrar un agendado:** **recomiendo** desde la misma fila de la ficha, con confirmación en rojo.
7. **El orden de los tramos:** **recomiendo** hacer hoy 6a y 6b. Luego, el Calendario. Al final, los recordatorios y el push.

---

## Entrega 2 (10-Dic, 19:00): la pestaña Calendario y «Agendados de hoy» en el cronómetro

**Luis (18:55):**
- aprobó la maqueta, entrega 1, con las dos propuestas: las horas de 5:00 a 11:45 a. m. con «Otra hora», y la ✕ de la franja;
- pidió que el cronómetro muestre los agendados del día;
- pidió definir la pestaña Calendario mejorando la de la 2.3.1.

**Qué se leyó:**
- `inventario_231/03`, §4 Calendario, completo, y sus defectos 1, 2, 17, 19 y 20;
- comprobado en el código de la 2.3.1 (`calendar_page.dart`, 1.043 líneas): `TableCalendar` (paquete `table_calendar` 3.1.3), de 2020 a 2030, semana desde el lunes; los filtros `all`, `completed` y `scheduled`; mantener presionado para agendar;
- la base: 108 trabajos de 29 usuarios en los últimos 90 días, o sea pocos por día. Un mes con marcas basta.

### Inventario del Calendario de la 2.3.1

| Elemento de la 2.3.1 | En la 2.5 | Porqué |
|---|---|---|
| Mes con marcas por día, semana desde el lunes; cambiar a 2 semanas o 1 | **Se conserva**, con un componente propio (sin `table_calendar`). Mes y semana | Regla de componentes propios. Dos formatos bastan |
| Filtros Todos, Completados y Agendados | **Se conserva** como `AppSegmented`: Todos, Hechos y Agendados | |
| Mantener presionado un día para agendar | **Se conserva**, solo hoy o a futuro | Defecto 19: dejaba agendar en un día pasado |
| Botón «Programar entrenamiento» en el día vacío | **Se conserva**: «Agendar este día», solo hoy o a futuro | |
| Tarjeta agendada en naranja, con reloj | **Se mejora**: punteada en dorado, como la ficha. Una tarjeta por sesión, con sus caballos | Igual que la ficha, entrega 1 |
| Tarjeta hecha: check, tiempo y pista | **Se conserva**: el tiempo total, el tipo, la distancia y los lapsos, como la lista de la ficha | |
| Corazón de favorito en la tarjeta | **Se conserva** la estrella, como en el carrusel | |
| Tocar: hecho → carrusel; agendado → cronómetro | **Se conserva**, y se revisa `canTrain` antes del cronómetro | Defecto 20 |
| Menú ⋮ con Compartir y Eliminar | **Se mejora**: deslizar para borrar, solo con permiso; compartir solo en los hechos, desde el carrusel | Defectos 1, 2 y 17 |
| «N total workouts» en inglés en la barra | **Se retira**: el número va en el filtro (Todos · 12) | Textos en l10n |
| Agrupar sola en una sesión los agendados de hoy | **Se retira** (punto 3 de la entrega 1) | |
| Sincronizar al abrir y al volver | **Se conserva** con la sincronización de siempre: local primero, al instante y sin esperar | |
| Ayuda | **Se conserva**: el botón de ayuda de la cabecera | Navegación v3 |

**Nuevo:**
- «Hoy» en la cabecera del mes, para volver al día de hoy;
- **«Agendar» como acción de la pantalla** en la cabecera (navegación v3: logo, título, ayuda y la acción);
- **«Agendados de hoy» en el cronómetro**, con el cronómetro en reposo y solo de caballos que puedo cronometrar. Tocar uno lo carga, como en el cuadro 5 de la entrega 1;
- el menú lateral ya mostraba «Calendario · 2 hoy» (maqueta del menú, 9-Dic): ese número sale de aquí.

### Abierto (entrega 2)

1. **Una tarjeta por sesión** (varios caballos juntos) o una por caballo, como la 2.3.1. **Recomiendo una por sesión.**
2. **Los agendados de días pasados que nunca se ejecutaron** (162 en la base): **recomiendo** mostrarlos en su día, en gris y con «No se hizo». Se pueden borrar, pero no ejecutar.
