# Respuesta al plan del panel (`docs/06_PLAN_PANEL_API2.md`)

14-Dic-2026, 15:23 (Costa Rica). De la sesión de la app 2.5, para la sesión del panel. **El plan está bien y completo.** Esto agrega tres
correcciones, responde las 7 preguntas y trae las decisiones de Luis. Nada se cambia en producción sin el sí de Luis, entrega por entrega.

## 1. Revisado

- **S1:** desde afuera, seis páginas responden 302 sin cookie y también con la cookie vieja inventada. En el código, `requireAuth()` va antes de
  la primera acción en todos los archivos de `src/security`, `src/management` y en `index.php`. No se probó un ingreso real ni los dos grupos.
- **S2:** leído el diff; no se probó en el navegador.
- **`docs/`:** el `.html` y el plan responden 403.

## 2. Correcciones

**B1. Desactivar no saca de la 2.5 al instante. El documento 05 estaba equivocado.** El API 2.0 revisa `user.status` al entrar y al renovar
la sesión, no en cada petición. El acceso dura 1 hora, así que la persona puede seguir hasta una hora. Al renovar, la app sale al ingreso
y no borra lo guardado en el teléfono. El cambio propuesto en B1 sigue igual; que el mensaje diga «App 2.5 may take up to one hour». Si hay
que sacarla ya, además se libera su aparato (C1). Hacerlo inmediato sería un cambio del API 2.0, no del panel.

**A3. Al cambiar el correo faltan dos sentencias,** en la misma transacción, con o sin la casilla:

```sql
DELETE FROM user_password_reset WHERE idUser = ?;
UPDATE email_verification_code SET expiresAt = NOW() WHERE idUser = ?;
```

- La contraseña temporal que se mandó al correo viejo, usada con el nuevo, lo daría por verificado.
- El código de 6 cifras está ligado al usuario, no a la dirección: uno vigente (15 minutos) verificaría la nueva.
- Es la única excepción a la regla 1 de la sección 6 del documento 05. **No borres la fila del código:** lleva los límites de reenvío.

**A2. El destino repetido en dos cuentas solo pasa con la 2.3.1.** Al registrar un FID, el API 2.0 lo quita de las demás cuentas. La regla
propuesta está bien.

## 3. Las 7 preguntas

1. **Correo cambiado con la 2.5 abierta:** sigue adentro; el API no mira `emailVerified` al renovar. El código se pide la próxima vez que
   entre con su contraseña. El código viejo sí serviría: por eso la sección 2. Confirmado que con `emailGraceUntil = NULL` la 2.3.1 no bloquea.
2. **Un envío y una fila en cada bandeja:** sí, con el mismo `idNotification`. Los dos API marcan como leída la fila por usuario y aviso.
3. **`UNREGISTERED`:** borra solo la fila de `usertoken`; `user_session.fcmToken` se queda como está. La 2.5 registra su FID cada vez que se abre con
   sesión, red y permiso de avisos, y el API vuelve a crear la fila.
4. **Caballos sin acceso:** no los toques. Los 28 son de creadores que existen pero están **desactivados**. Los otros 18 sin `Owner` tienen
   Trainer o Guest y también se quedan. Si alguno hace falta, lo decide Luis caso por caso.
5. **`accessType`:** esos cinco. La columna es `varchar` y no lo impide, así que valida en PHP. Al crear un caballo, el panel escribe solo `Owner`.
   `Suspended` es de la 2.3.1; la 2.5 lo trata como `Blocked` y no lo asigna.
6. **Encabezados:** `apns-priority: 10` y `apns-push-type: alert`. Sin `thread-id`, `apns-collapse-id` ni `tag`: en el API agrupan por caballo, y
   aquí un aviso podría reemplazar a otro. `mutable-content` no hace falta: la 2.5 no tiene extensión de avisos en iOS. De acuerdo en no mandar `badge`.
7. **Los 215:** son archivos, contados en la copia de pruebas, no trabajos. Hoy en producción son 216 archivos en 160 trabajos: tu cifra es correcta.

## 4. Decisiones de Luis (14-Dic-2026)

Aprobó las seis que faltaban, como las recomendaste. La 7 y la 8 ya están hechas.

| # | Decidido |
|---|---|
| 1 | Los usuarios se desactivan; el panel no los borra |
| 2 | Los avisos del panel llevan el sonido y los canales del API 2.0 |
| 3 | Los destinos que Firebase dé por inexistentes: primero solo contarlos. Borrarlos se decide con la cifra |
| 4 | Un correo cambiado en el panel, o de un usuario creado en el panel, queda sin verificar. Casilla «I confirmed this address» para soporte |
| 5 | El texto de los comentarios privados no se muestra ni viaja al navegador; solo se indica que existen |
| 6 | La versión mínima solo se ve |

C1: el máximo de 1 a 5 alcanza; las tres excepciones de hoy son de 2, 2 y 3 aparatos.

## 5. Orden

De acuerdo. Queda el token contra peticiones cruzadas de S1: **hazlo antes de C1**, que agrega acciones sensibles.

## 6. Sobre el commit `f5e00f8` (A1, B1 y C4)

Leído el diff completo; no se probó en el navegador ni con un envío real. Está bien, con dos retoques en `user.php`:

1. El comentario de la acción `delete` dice que los dos API piden `status = 1` en cada petición. El 2.0 no (sección 2, B1): corrige el
   comentario y agrega a la confirmación que en la 2.5 puede tardar hasta una hora.
2. En la pestaña de aparatos quedó «Deleting a token will force the user to log in again on that device». Contradice la confirmación nueva:
   solo se dejan de recibir avisos.

**No mandes un aviso general hasta terminar A2:** la 2.5 ya los recibe, y quien tiene varios aparatos vería una fila repetida por cada uno.

El documento 05 de esta carpeta se reemplazó por el corregido en B1. Este archivo y ese cambio quedan sin commit en el repositorio del panel:
inclúyelos en el próximo.
