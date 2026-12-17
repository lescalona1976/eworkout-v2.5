# 360: la regla del agendador con la hora (16-Dic-2026)

**El pedido de Luis (16-Dic):**
- «solo los va a cronometrar quien los agenda»;
- si otra persona que puede cronometrar entra, es porque ya llegó la hora y quien agendó no lo ha hecho, y le sale un aviso;
- «desde la hora exacta».

**Lo que ya rige (doc 01, 12-Dic; `360_EN_VIVO_20261212.md`):**
- **Quien agendó** abre el cronómetro directo.
- **Los demás que pueden cronometrar** lo hacen desde el Calendario o «Agendados de hoy», con confirmación, **a cualquier hora de ese día**.
- **Los recordatorios** les llegan a todos: a quien agendó, el aviso le abre el cronómetro; a los demás, el Calendario.
- **Al día siguiente**, «No se hizo», en gris, y solo se borra.

**Lo que cambia:** los demás solo pueden cronometrarlo desde la hora del agendado. Antes de esa hora lo ven, pero sin el botón.

## Qué se leyó

**Completo:**
- `CalendarEntry` (`workouts_providers.dart` 90-145): `canRun`, `runsDirectly`, `missed` y `todayScheduledProvider`;
- `scheduled_widgets.dart` 30-75 (`runScheduled` y `confirmRunScheduled`) y la tarjeta (115-200);
- `chrono_scheduled.dart`: el recuadro y la hoja «Agendados de hoy».

**Solo buscado:**
- `reminders_host.dart:114` y `open_notification.dart:87`: abren el cronómetro solo si `runsDirectly` (quien agendó); a los demás, el Calendario;
- `WorkoutItem.instant` (`workout_models.dart:272`): el instante real, con el `utcOffset` del lugar.

**En el API 2.0:**
- `executesScheduled` y el PUT de `workouts.service.ts` 90-130 (4.2c).

## Aguas arriba

La hora sale de `workout.date` y `utcOffset`, que se guardan al agendar. `instant` da el momento real, aunque el teléfono esté en otra zona.

Sin `utcOffset` (datos viejos de la 2.3.1), se toma la fecha como hora local del teléfono, igual que hoy en el Calendario.

## Aguas abajo

Hay **tres puntos de entrada**, y los tres pasan por `CalendarEntry`. Se agrega un solo dato:
- `opensAt`: el instante desde el que los demás pueden cronometrarlo;
- `canRunAt(now)`: es mío, o ya llegó `opensAt`.

1. **La tarjeta del Calendario**, también en la pestaña Trabajos de la ficha:
   - el botón y el toque, solo si `canRunAt(now)`;
   - si no, una línea: «Lo cronometra {nombre}. Desde las {hora} podrás hacerlo tú».
2. **«Agendados de hoy» del cronómetro** (`todayScheduledProvider`):
   - el agendado ajeno se ve, con la misma línea, pero no se toca antes de la hora;
   - el número del recuadro sigue contando todos.
3. **La confirmación** (`confirmRunScheduled`) suma una línea: «Ya pasó la hora y {nombre} no lo ha cronometrado».

**El aviso y el recordatorio no cambian:**
- a los demás les siguen abriendo el Calendario, nunca el cronómetro;
- el recordatorio «a la hora» coincide con el momento en que aparece el botón.

**El cambio de la hora con la pantalla abierta:** hoy nada vuelve a pintar la tarjeta al llegar la hora. Se agrega un temporizador al instante exacto, en la tarjeta y en la hoja, para que el botón aparezca solo, sin salir de la pantalla.

**Pruebas que lo vigilan y hay que ajustar:**
- `reminders_test.dart` 144-165: el aviso de uno ajeno, cronometrado con la confirmación;
- `chronometer_scheduled_test.dart`;
- `calendar_screen_test.dart`.

Las de un agendado ajeno deben ponerlo en una hora ya pasada. Se agregan casos nuevos: antes de la hora, sin botón y con la línea; a la hora, aparece el botón; y la línea nueva en la confirmación.

## Daños colaterales

**No cambia nada para:**
- quien agendó: abre directo a cualquier hora del día, también antes;
- los agendados sin caballo, que solo ve su creador;
- «No se hizo», al día siguiente.

**Los mensajes nuevos** van en l10n: tres líneas en español y en inglés.

## Permisos y perfil

| Perfil | Antes de la hora | Desde la hora |
|---|---|---|
| **Owner o Trainer que agendó** | Directo | Directo |
| **Owner o Trainer que no agendó** | Lo ve, sin botón, con la línea | Botón y confirmación |
| **Guest y Bloqueado** | Lo ve, sin botón | Lo ve, sin botón |
| **Sin sesión** | No aplica | No aplica |

El Owner sigue la misma regla: **solo quien agendó**.

## Sin red

- La regla es del teléfono: su reloj y el instante guardado. Funciona igual sin red.
- Lo cronometrado sin red sube después, como hoy.
- **Si dos lo cronometran a la vez** (quien agendó llega tarde y otro ya empezó), el API ya lo resuelve (4.2c):
  - el primero que sube se queda con el agendado;
  - el segundo recibe 409 con la copia, y su teléfono guarda sus lapsos en un trabajo nuevo.

  **No se pierde nada.** Antes podía pasar todo el día; con la hora, solo a partir de ella.
- **Un teléfono con la hora mal puesta** podría abrir el botón antes o después. Se acepta: no se pone el control en el API, porque rechazar ahí dejaría el trabajo atascado en «Por subir», contra «nunca se pierde lo que el usuario hizo».

## Android e iOS

Igual en los dos: es Flutter y no hay nada nativo.

## Resuelto por precedente

- **La confirmación y el traspaso** al que cronometra: doc 01, 12-Dic; API 4.2c.
- **El 409 con copia** cuando dos lo ejecutan: API 4.2c (`workouts.service.ts` 92-96).
- **Los recordatorios para todos,** y su toque, que a los demás les abre el Calendario: doc 01, 12-Dic.
- **La hora del lugar** con `utcOffset`: doc 01, 9-Dic (zona horaria).
- **Mensajes en l10n y botones con ícono:** CLAUDE.md, Diseño.

## Abierto (para Luis)

1. **Los textos** de las dos líneas nuevas. Propuesta:
   - antes de la hora: «Lo cronometra Ana. Desde las 6:30 podrás hacerlo tú.»;
   - en la confirmación: «Ya pasó la hora y Ana no lo ha cronometrado.»
2. **Maqueta:** el cambio es una línea de texto en una tarjeta existente y un botón que aparece o no. Propongo no hacer maqueta y que Luis lo vea en el teléfono. Si la quiere, se hace antes del código.
