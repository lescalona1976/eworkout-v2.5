# 360 · Cambiar el caballo: lo que pasa en los demás teléfonos (9-Dic-2026, 14:34)

Luis probó el cambio de caballo en su teléfono y funciona. El otro teléfono no lo puede probar sin montar un segundo equipo con
el túnel a la base de prueba, así que pidió certificarlo con un 360.

**Qué se leyó:**
- **Completo:**
  - en la app: la baja de un trabajo (`workouts_sync.dart`, `_removeWorkout`), `forget` y `applyServer` (`workouts_repository.dart`), la cola de archivos (`file_uploads.dart`, `flush` y `finish`) y cómo se recoloca el carrusel (`workouts_screen.dart:83-90`);
  - en el API 2.0: `CHANGES`, `VISIBLE`, `SEES_IN`, `LOSING`, `updateWorkout` y `shareWithHorse` (`workouts.repository.ts`), y el trigger `trg_workout_horse_change` (`003b`).
- **Lo empírico:** la certificación del API (04 §10, 189/189) ya probó contra `echronometer_test`:
  - las bajas van solo a quien deja de verlo;
  - a quien lo sigue viendo le llega el trabajo con el caballo nuevo;
  - el que lo perdió recibe 404 si lo toca.
- **Las pruebas de la app** (`workouts_sync_test.dart`) comprueban que la baja quita el trabajo del teléfono, y que con cambios sin subir queda en cuarentena.

## 1. Los escenarios

| Quién | Qué le llega | Qué hace su teléfono | Estado |
|---|---|---|---|
| Quien lo mueve, en sus otros teléfonos (dueños y testers) | El trabajo con el caballo nuevo | `applyServer` cambia el caballo (la fila no tiene cambios) | ✓ |
| Quien está en los dos caballos | El trabajo con el caballo nuevo; nunca una baja (certificado) | Igual | ✓ |
| Quien deja de verlo, sin nada pendiente | La baja (`removed`, `reason: workout`) | Lo olvida con sus marcas y comentarios. Si lo tenía abierto, el carrusel salta al más reciente, como al borrarlo otro | ✓ |
| Quien deja de verlo, con datos sin subir (estrella, comentario, un campo) | La baja | Cuarentena: el trabajo se esconde y queda en «Por subir» con el motivo «borrado» | ✓ con un texto inexacto (punto 4) |
| Quien deja de verlo, **con un archivo sin subir** (un video esperando el Wi-Fi, una nota de voz) | La baja | **El archivo se pierde** (punto 2) | ✗ |
| Quien empieza a verlo (usuarios del caballo nuevo) | El trabajo, con «Nuevo» (el reparto le crea su marca) | Lo agrega; el Guest, solo si el trabajo es posterior a su entrada | ✓ |
| Quien empieza a verlo: **los comentarios visibles que ya tenía el trabajo** | **No le llegan** (punto 3) | — | ✗ |
| Quien lo recupera porque lo devuelven al caballo anterior | El trabajo; **sus comentarios, no** (punto 3) | — | ✗ |
| El bloqueado del caballo anterior | Una baja del trigger, aunque nunca lo tuvo | No hace nada: no tiene qué quitar | ✓ |
| Sin red | Todo lo anterior llega con la próxima bajada, en el mismo orden | Igual | ✓ |
| Un teléfono con la 2.3.1 | No borra lo que baja; si edita ese trabajo, cae en el bucle conocido `PUT 403 → POST` | — | Documentado (360 del caballo, § 2) |

Android e iOS se comportan igual: todo es Dart y drift, sin nada nativo.

## 2. Hallazgo grave: el archivo sin subir de quien deja de verlo se pierde

- **Cómo pasa:**
  - la baja solo revisa la cola de datos (`outbox`), no la de archivos (`file_upload`), así que el trabajo se olvida;
  - después, la cola de archivos ve que el trabajo ya no está y llama a `finish`, que saca el archivo de la cola **y lo borra del teléfono** (`file_uploads.dart:372-378` y `313-316`);
  - si en cambio el archivo intenta subir, el API lo rechaza con 403 y pasa lo mismo (`file_uploads.dart:406-408`).
- **Cuándo pasa:** el Owner pasa un trabajo del Trainer a un caballo donde ese Trainer no está, mientras el video de ese Trainer sigue esperando el Wi-Fi. Es justo el caso de corregir un trabajo mal asignado, poco después de grabarlo. Es raro, pero rompe la regla de que nunca se pierde lo que el usuario hizo.
- **Viene de antes:** lo mismo pasa hoy si otro borra el trabajo para todos mientras tu archivo espera. El cambio de caballo lo hace más probable, porque el trabajo sigue existiendo.

**Recomendación (A):** guardar el archivo, nunca borrarlo sin que el usuario lo decida.
1. Si llega la baja de un trabajo con archivos míos sin subir, el trabajo queda en cuarentena, como cuando hay datos sin subir.
2. La cola de archivos no intenta subir archivos de un trabajo en cuarentena por baja, y no los borra.
3. «Por subir» muestra ese trabajo con sus archivos y dos acciones:
   - **Guardar en el teléfono**, con la hoja de compartir que ya existe (`share_plus`);
   - **Descartar**, en rojo y con confirmación: solo entonces se borran.
4. Lo mismo vale para «borrar para todos».

Lleva maqueta de «Por subir» (un cuadro) y pruebas.

## 3. Hallazgo del API: a quien empieza a verlo no le llegan los comentarios que ya tenía

- **Cómo pasa:** en `CHANGES`, un comentario baja con la hora mayor entre la del comentario y la de mi acceso (`workouts.repository.ts:79-81`), nunca con la del trabajo. Al mover el trabajo, los comentarios viejos quedan detrás del cursor de los usuarios del caballo nuevo. La certificación no lo vio porque el trabajo de la prueba no tenía comentarios.
- **Arreglo propuesto:**
  - En la misma transacción del cambio, `UPDATE workoutcomment SET updatedAt = CURRENT_TIMESTAMP(3) WHERE idWorkout = ?`. Así los comentarios vuelven a bajar a quien ahora ve el trabajo.
  - A quien lo sigue viendo le llegan otra vez, sin daño: el teléfono los reemplaza.
  - No toca otros cambios del trabajo, y la tabla es solo del API 2.0: la 2.3.1 no la lee.
- **Certificación:** un caso nuevo en `certify-workouts.mjs`, contra `echronometer_test` y con tu sí: un comentario visible antes del cambio; después del cambio, un usuario que solo está en el caballo nuevo lo recibe.

## 4. Menores

- **El motivo de la cuarentena** dice «borrado» aunque el trabajo se movió. Propuesta: cambiar el texto de `WORKOUT_DELETED` a «Ya no lo ves: lo borraron o lo pasaron a otro caballo».
- **Si quien lo pierde está escribiendo** en un campo de Datos justo cuando llega la baja, lo escrito y no guardado se pierde con la página, igual que al borrarlo otro. Se acepta: el trabajo ya no es suyo.

## Resuelto por precedente

- **La baja y la cuarentena** (360 de Caballos, § 5.4).
- **Al desaparecer el trabajo abierto,** el carrusel salta al más reciente, como al borrarlo otro.
- **«Nuevo»** para quien empieza a verlo, como al crear (reparto del API 1).
- **Las bajas dobles con los triggers** (04 § 9.3).

## Abierto (para Luis)

1. **Punto 2:** ¿la recomendación A, con su maqueta de «Por subir»?
2. **Punto 3:** ¿el arreglo del API y su certificación contra `echronometer_test`?
3. **Punto 4:** ¿el texto nuevo del motivo?
