# 360 · El caballo del trabajo en el carrusel (9-Dic-2026, 12:30)

Luis, 9-Dic, antes de empezar el cronómetro, pidió dos cosas en el carrusel de Trabajos:
1. tocar el caballo de la cabecera y llegar a su ficha;
2. poder cambiar el caballo de un trabajo, por si se asignó mal.

Sobre los trabajos acompañados (varios caballos que trabajan juntos), Luis confirmó que ya se ven con la etiqueta de la sesión: no hay nada que hacer.

**Qué se leyó:**
- **Completo:**
  - el regreso de `PUT /workouts/:id` en el API 2.0 (`workouts.service.ts`, la regla del caballo);
  - la consulta de quién ve y de los cambios (`workouts.repository.ts`, `VISIBLE` y `CHANGES`);
  - la cabecera del carrusel (`workouts_screen.dart`) y las rutas (`router.dart`).
- **Por búsqueda:**
  - la cabecera de la 2.3.1 (`inventario_231/03`, sección 1.4, y `lote_08`);
  - el 04-TRABAJOS, 4.2;
  - el doc 01 (8-Dic, N1 a N10);
  - la tarjeta del caballo (`horse_card.dart`).

## 1. Tocar el caballo y llegar a su ficha

**Es una función de la 2.3.1 que la 2.5 todavía no tiene.** El inventario la marcaba «Conservar» (`inventario_231/03`, cabecera del caballo).
- **En la 2.3.1:** tocar el caballo abría su lista de trabajos, salvo que el usuario estuviera bloqueado o suspendido (`workout_carousel_page.dart:1957-2063`). La cabecera llevaba un chevrón.
- **En la 2.5,** el destino natural es la ficha, que ya tiene su pestaña Trabajos.

**Recomendación:**
- **Qué se toca:** el avatar y el nombre de la cabecera, con un chevrón chico al lado del nombre, como la 2.3.1.
- **El bloqueado o suspendido** no abre la ficha, igual que en la lista de Caballos (`horse_card.dart:43`) y en la 2.3.1. Ve el nombre sin chevrón.
- **Sin caballo:** no se abre nada. Ya está el botón «Asignar».
- **Sin vueltas infinitas:** si el carrusel se abrió desde la ficha de ese mismo caballo, tocarlo vuelve a la ficha (atrás) en vez de apilar otra.
- **Sin red:** la ficha es local, así que abre igual.
- **Perfiles:** Owner, Trainer y Guest la abren; el bloqueado no.
- **Riesgo:** ninguno con datos. Es solo navegación.

## 2. Cambiar el caballo de un trabajo

### Hoy

- **La 2.3.1:** un trabajo sin caballo se asigna en el carrusel; una vez asignado, el selector queda de solo lectura (`lote_08`).
- **El API 2.0:** sigue esa regla (04-TRABAJOS, 4.2; decisión «Asignar» del 8-Dic). Solo se pasa de vacío a un caballo; cambiarlo a otro da 409 `HORSE_LOCKED` (`workouts.service.ts:100`).
- **Por eso, cambiarlo es una decisión nueva de Luis:** abre lo que se cerró el 8-Dic.

### Qué pasa al mover un trabajo del caballo A al caballo B

Quién ve un trabajo sale de su caballo (`VISIBLE`: mi acceso al caballo del trabajo). Al moverlo:

| Quién | Qué pasa |
|---|---|
| Los usuarios de A que no están en B | **Dejan de verlo.** Sus comentarios quedan guardados en el trabajo, pero ya no los ven |
| Los usuarios de B | **Empiezan a verlo**, según su acceso: el Guest, si el trabajo es posterior a su entrada |
| Quien está en los dos | No nota nada |
| Los archivos «Equipo» | Pasan a verlos los usuarios de B |
| Tendencias y «Último trabajo» | Se recalculan solos en los dos caballos |

**Lo que hay que construir en el API 2.0 para que no queden fantasmas:**
- **Las bajas:** hoy `CHANGES` solo manda bajas cuando hay una fila en `sync_tombstone`. Si el trabajo solo cambia de caballo, los teléfonos de los usuarios de A **se quedarían con una copia vieja para siempre**. Al mover, hay que escribir una baja para cada usuario que deja de verlo.
- **`userhorseworkout`** (lo que lee la 2.3.1):
  - quitar las filas de quien deja de verlo;
  - crear las de los usuarios de B (`shareWithHorse`, ya existe).
- **La 2.3.1 mientras conviva:** el teléfono con la 2.3.1 de un usuario de A conserva su copia local, porque la 2.3.1 no borra lo que baja. Si ese usuario edita ese trabajo, cae en el bucle conocido `PUT 403 → POST duplicado` (`lote_11`, punto 1).
  - El caso es raro: un trabajo mal asignado, que otro edita después.
  - Se dice en las novedades. No tiene arreglo desde la 2.5.
- **Avisos:** asignar hoy no avisa. Mover tampoco debería, para no repetir el «Workout Completed».
- **Certificación:** como todo cambio del API, va primero en el 04-TRABAJOS y se certifica con cifras antes de programar la app (regla de oro).

### Recomendación

- **Quién lo cambia:** quien puede editar el trabajo (el Owner, cualquiera; el Trainer, los que hizo él: N1), y solo hacia un caballo donde sea Owner o Trainer. Es la misma regla de «Asignar». El Guest y el bloqueado no.
- **Dónde:** en la pestaña **Datos**, una fila «Caballo · Luna Tormenta» con «Cambiar», junto a los demás datos que se editan. La cabecera queda para ir a la ficha.
  - Abre **la misma hoja de «Asignar»**: búsqueda, el caballo actual marcado y «Crear caballo» abajo.
- **Antes de guardar, una hoja de confirmar** que dice lo que pasa, con nombres: «Los usuarios de Luna Tormenta que no están en Rayo dejarán de verlo (Ana, Pedro). Lo verán los de Rayo». El botón es el principal; Cancelar va con contorno.
- **Local primero:** el cambio se ve al instante y sube solo por la cola, como cualquier dato del trabajo.
  - Si al subir el API lo rechaza (te quitaron el acceso a B mientras tanto), vuelve al caballo anterior y se avisa.
- **Sin «Quitar el caballo»** por ahora: solo mover de un caballo a otro. Dejarlo sin caballo lo esconde de todos menos de su creador, y no resuelve el error que motivó el pedido.

## Abierto (para Luis)

1. **¿Se permite cambiar el caballo?** Abre la regla del 8-Dic. Recomendación: sí, con las reglas de arriba.
2. **¿Quién?** Recomendación: quien edita el trabajo y es Owner o Trainer en el caballo nuevo. ¿O solo el Owner del caballo actual?
3. **¿Con límite de tiempo?** Por ejemplo, solo en los primeros 7 días, cuando se nota el error. Recomendación: sin límite, pero con la confirmación que nombra a quién deja de verlo.
4. **¿«Quitar el caballo» también?** Recomendación: no, por ahora.
5. **¿Avisar a los usuarios del caballo nuevo?** Recomendación: no, como al asignar.

## Plan, con el sí de Luis

1. **Tocar el caballo:** solo app, sin maqueta nueva (es la cabecera de la maqueta 2.1 con su chevrón). Pruebas por perfil.
2. **Cambiar el caballo:**
   1. maqueta de la fila en Datos y de la confirmación;
   2. el API 2.0: la regla, las bajas, `userhorseworkout`, el 04-TRABAJOS y su certificación;
   3. la app.
3. **Después, el cronómetro.**
