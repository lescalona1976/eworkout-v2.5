# 360: el trabajo dado de baja en el panel sigue en los teléfonos (14-Dic-2026)

**Estado:** en producción desde el 14-Dic a las 18:28, con el sí de Luis. Certificado antes en `echronometer_test`. Falta la prueba real desde el panel.

## 1. Qué pasa

1. El panel da de baja un trabajo con `UPDATE workout SET status = 0` (`src/management/workout.php:360`). La fila se conserva.
2. El API 2.0 deja de entregarlo: `VISIBLE` exige `w.status = 1` (`workouts.repository.ts:45`).
3. Nadie anota la baja en `sync_tombstone`. El trigger `trg_workout_tombstone` solo se dispara con `DELETE`.
4. El teléfono que ya lo tenía lo conserva. Un teléfono nuevo no lo baja.

Hoy hay **0 casos** en producción (3438 hechos y 163 agendados, todos con `status = 1`).

## 2. Quién usa `status = 0` en un trabajo

| Origen | Cómo borra | ¿Se entera la 2.5? |
|---|---|---|
| App 2.5 y API 2.0 | `DELETE`, con sus bajas | Sí |
| API 1 y 2.3.1 | `DELETE` en el servidor (`workout.controller.js:1205`) | Sí, por el trigger |
| Panel | `status = 0` (única sentencia que lo hace) | **No** |

## 3. Propuesta

Un trigger en la base: al pasar `status` de 1 a otro valor, anota una baja para cada usuario del caballo y para el creador. Son los mismos destinatarios que al borrar.

```sql
CREATE TRIGGER trg_workout_status_off AFTER UPDATE ON workout
FOR EACH ROW INSERT INTO sync_tombstone (entity, entityId, idUser, idHorse, payload)
SELECT 'workout', OLD.id, viewers.idUser, NULLIF(OLD.idHorse, ''), NULL
  FROM (SELECT uh.idUser FROM userhorse uh WHERE uh.idHorse = OLD.idHorse AND OLD.idHorse <> ''
        UNION
        SELECT OLD.createdBy) viewers
 WHERE OLD.status = 1 AND NOT (NEW.status <=> 1)
   AND viewers.idUser <> '';
```

- Sin copia JSON: la fila sigue en la base con todos sus datos.
- No cambian ni la app, ni el API 2.0, ni el panel.

**Descartado:**
- **Que el panel borre con `DELETE`:** se pierde la posibilidad de recuperar el trabajo.
- **Que el API deduzca la baja en `CHANGES`:** obliga a desplegar el API y complica la consulta de todos, por un caso que la base resuelve sola.

## 4. Escenarios, según el código

| Caso | Resultado |
|---|---|
| Sin cambios por subir | Sale del teléfono en la siguiente sincronización |
| Teléfono sin señal | Lo ve hasta que vuelva la señal |
| Con cambios por subir | No se pierden en silencio: quedan en «Por subir» con «Lo borraron para todos; el cambio no se subió.» |
| El usuario también lo había borrado | El API responde 404 y la baja que llega lo quita |
| Owner, Trainer, Guest, bloqueado | Todos los del caballo reciben la baja; a quien no lo tenía no le hace nada |
| Trabajo sin caballo | La recibe el creador |
| Dar de baja dos veces | Una sola baja: la segunda ya no pasa de 1 a 0 |
| Cambio de caballo y baja a la vez | Actúan los dos triggers; una baja repetida no hace daño |
| Agendado | Igual; el plan de recordatorios del teléfono se rehace sin él |
| Se recupera (`status = 1`) | `updatedAt` sube y el trabajo vuelve a bajar, después de su baja |
| Enlace `/w/`, archivos, comentarios, edición | Ya responden 404 con `status = 0` |
| Importación de la 2.3.1 | No lo resucita: si alguna vez estuvo en la nube, no se recupera (`legacy_import.dart:235`) |
| iPad o teléfono con la 2.3.1 | **Lo sigue mostrando.** Esa versión no recibe bajas, tampoco las de un borrado. No se corrige aquí |

## 5. Daños colaterales revisados

- **API 1:** su `UPDATE` de trabajos no toca `status`, así que el trigger no anota nada.
- **Lapsos:** sus triggers actualizan `workout`, sin cambiar `status`. El nuevo no escribe en `workout` ni en `workouttime`: no hay error 1442.
- **Si el trigger fallara,** fallaría el `UPDATE` de ese trabajo, como con los otros tres. Por eso se prueba antes con las sentencias del API 1. Se deshace con un `DROP TRIGGER`.
- **Borrar la cuenta:** la baja no lleva copia, no hay nada que vaciar.

## 6. Resuelto por precedente

- Destinatarios y forma: `trg_workout_tombstone` (003b).
- Una sola sentencia, aplicada con root: 002b y 003b.
- La app ya sabe quitar el trabajo, con prueba: «la baja que llega…» (`workouts_sync_test.dart`).
- eAuction 2.0 no tiene bajas por sincronización: ahí no hay precedente.

## 7. Cómo se haría

1. Migración `007_workout_status_tombstone.sql` y su verificador.
2. Aplicarla en `echronometer_test` y certificar: baja, baja repetida, sin caballo, recuperación, cambio de caballo, lapsos y las sentencias del API 1.
3. Actualizar el contrato (`docs/api_v2/04-TRABAJOS.md`) y la lista de triggers de `v2-migrate.sh` (`undo-triggers`).
4. En producción: respaldo, ensayo en seco y aplicar, con otro sí de Luis.
5. Prueba real: dar de baja desde el panel un trabajo de prueba y ver que sale del iPhone.

## 8. Hecho en pruebas (14-Dic)

- `api_echronometer_v2/migrations/007_workout_status_tombstone.sql`, la sentencia de la § 3.
- `scripts/droplet/m007_trigger_test.sh` (esta app): ensayo en seco, después `--apply`. Se para si el archivo cambió, si la sesión no es root o si en `workout` no están justo los 3 triggers de la 003b. Comprueba que producción no cambió.
- `certify-workouts.mjs`, sección «4.5b baja del panel», 14 casos con la sentencia del panel y la del API 1.
  - **Sin el trigger:** 268/275. Fallan justo los 7 de la baja: el problema, probado.
  - **Con el trigger:** 275/275. Limpieza: ninguna huella de otros cambió.
  - **Además:** Caballos 89/89, Más 86/86, En vivo 80/80 y las pruebas del API 267/267.

## 9. Abierto

- ~~Producción~~: hecha a las 18:28 con `scripts/droplet/m007_trigger_prod.sh` (ensayo en seco, después `--apply`). Respaldo de las definiciones en `backups/`. La definición en `echronometer` es idéntica a la certificada. Los cuatro APIs siguieron en línea, sin errores en los registros. **Para quitarla:** el mismo script con `--undo`.
- `v2-migrate.sh` no se tocó a propósito: sus listas son las 10 migraciones del despliegue del 13-Dic, y su `undo-triggers` no quita este trigger.
- **La prueba real:** dar de baja desde el panel un trabajo de prueba y ver que sale del iPhone.

## Qué se leyó

- **Completo:** la 003b, la consulta de cambios, el borrado y los permisos de Trabajos en el API 2.0, la baja del panel, cómo aplica la app una baja y `v2-migrate.sh`.
- **Solo buscado:** el API 1, la 2.3.1, la importación, los recordatorios y eAuction.
