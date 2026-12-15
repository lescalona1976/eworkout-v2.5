# Documentación de eWorkout 2.5

**Para retomar el trabajo, empieza por [12-ESTADO_Y_CONTINUACION.md](12-ESTADO_Y_CONTINUACION.md).**

La numeración sigue la de eAuction 2.0, para que cada documento tenga su par.

| Documento | Contenido | Estado |
|---|---|---|
| [01-DECISIONES.md](01-DECISIONES.md) | Decisiones tomadas y pendientes | Vivo |
| [02-INVENTARIO_V231.md](02-INVENTARIO_V231.md) | Qué hace la 2.3.1: pantallas, funciones, reglas, datos locales, sincronización y deuda, más las preguntas consolidadas. Partes en [inventario_231/](inventario_231/) | Hecho, 7-Dic-2026 |
| 03-BASES_TECNICAS.md | Pila, arquitectura, conectividad, errores y diseño, partiendo de eAuction 2.0 | Por escribir |
| [04-INVENTARIO_BACKEND.md](04-INVENTARIO_BACKEND.md) | `api_echronometer` vivo en el droplet, la base `echronometer`, el panel PHP, riesgos y datos dañados. Partes en [inventario_backend/](inventario_backend/) | Hecho, 7-Dic-2026 |
| 05-API_V2.md | API 2.0: decisión, convivencia bajo `/v2`, paridad y fases | Por escribir |
| [api_v2/01-ACCESO.md](api_v2/01-ACCESO.md) | API 2.0, tramo 1: login, alta, código de correo, clave olvidada, renovación, cierre, ranuras, convivencia con la 2.3.1, migración 001 y cifras | Propuesta, 7-Dic-2026 |
| [api_v2/02-MAS.md](api_v2/02-MAS.md) | API 2.0, tramo 2 («Más»): perfil, clave, aparatos y accesos, preferencias del cronómetro, soporte, foto y borrar la cuenta, con el mapa del borrado y sus cifras | Implementado, 8-Dic-2026 |
| [api_v2/03-CABALLOS.md](api_v2/03-CABALLOS.md) | API 2.0, tramo 3 (Caballos) y la base de la sincronización: `/sync/changes` con cursor y bajas, crear y editar con versión, favorito, quitar, borrar para todos, usuarios, enlaces de 72 h y los viejos de la 2.3.1, migraciones 002 y 002b, y sus cifras | Certificado, 8-Dic-2026: 002 y 002b aplicadas en `echronometer_test`, 90/90 y 89/89 con triggers, Postman 53/53; las pantallas, hechas y probadas por Luis |
| [api_v2/04-TRABAJOS.md](api_v2/04-TRABAJOS.md) | API 2.0, tramo 4 (Trabajos): quién ve (la ventana por acceso) y quién hace qué, `/sync/changes` con trabajos, lapsos, marcas y comentarios, crear y editar con versión y lapsos una sola vez, comentario por persona, archivos con `audience`, borrar, enlace reutilizable, migraciones 003 y 003b, y sus cifras | Documentado, 8-Dic-2026: 003 y 003b aplicadas en `echronometer_test` (verify 21/21); Caballos 89/89 y Más 83/83 sin regresiones; sigue el módulo |
| [api_v2/05-PAGINAS.md](api_v2/05-PAGINAS.md) | API 2.0, páginas públicas: portada, privacidad, términos y borrar cuenta, como eAuction; textos en `assets/legal/` (borrador) y su lista de cambios en `legal/` | Certificado, 8-Dic-2026: 62/62, 168 pruebas |
| [api_v2/09-EN_VIVO.md](api_v2/09-EN_VIVO.md) | API 2.0, la transmisión en vivo (fase 7): la foto completa del cronómetro, quien mira, las fotos y notas de voz en vivo y su paso al trabajo, el aviso, la migración 006 y la equivalencia con el API 1 | Certificado, 12-Dic-2026: 83/83 en `echronometer_test` y Spaces |
| [06-SINCRONIZACION.md](06-SINCRONIZACION.md) | Local primero: base drift, outbox, contrato con el API 2.0, conflictos, sesión y cuenta, base aditiva (A11: registro de bajas), paso desde la 2.3.1. Propio de eWorkout | Propuesta, 7-Dic-2026 |
| [sesiones/HANDOFF_PANEL_API2_20261214.md](sesiones/HANDOFF_PANEL_API2_20261214.md) | Traspaso para la sesión del panel PHP: qué cambia con la 2.5 y el API 2.0, por fases; pide un plan | Subido al droplet, 14-Dic-2026; plan recibido |
| [sesiones/RESPUESTA_PLAN_PANEL_20261214.md](sesiones/RESPUESTA_PLAN_PANEL_20261214.md) | Respuesta al plan del panel: tres correcciones, 7 preguntas y las decisiones de Luis | Subida al droplet, 14-Dic-2026 |
| [sesiones/RESPUESTA_2_PANEL_20261214.md](sesiones/RESPUESTA_2_PANEL_20261214.md) | Respuesta al estado del panel (su documento 08): C3 bien, 5 preguntas y el borrado de destinos inexistentes | Subida al droplet, 14-Dic-2026 |
| [sesiones/360_BAJA_TRABAJO_PANEL_20261214.md](sesiones/360_BAJA_TRABAJO_PANEL_20261214.md) | El trabajo dado de baja en el panel sigue en los teléfonos: causa, escenarios y el trigger (migración 007) | Certificado en pruebas; producción espera el sí de Luis, 14-Dic-2026 |
| [12-ESTADO_Y_CONTINUACION.md](12-ESTADO_Y_CONTINUACION.md) | Dónde estamos, cómo retomar, pendientes y riesgos | Vivo |
| [lectura_231/](lectura_231/) | Síntesis de la lectura completa de la documentación de la 2.3.1 (Mac y droplet), en 12 lotes | Hecho, 7-Dic-2026 |
| [sesiones/](sesiones/) | Una bitácora por jornada: `TRABAJO_YYYYMMDD.md` | Vivo |

## Convenciones

- Cada jornada se cierra actualizando su bitácora, y las decisiones nuevas pasan a `01-DECISIONES.md`.
- Los documentos nuevos siguen la numeración del índice, y este índice se actualiza el mismo día.
- Los respaldos locales van a `../backups/`, con el nombre `<archivo>.backup_YYYYMMDD_tema`. No se versionan.
- Aquí no se escriben credenciales. Si hacen falta, se nombra el servicio y dónde se gestionan.
