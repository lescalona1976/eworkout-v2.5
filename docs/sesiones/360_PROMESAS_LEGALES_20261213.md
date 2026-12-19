# 360: las tres promesas de los textos legales

**Fecha:** 13-Dic-2026, 12:57 (Costa Rica). **Estado:** las tres recomendaciones (§ 7), aprobadas por Luis. La limpieza del teléfono (§ 4), hecha en la app y en el API (13:16); el API, en producción desde el 13-Dic; falta probarla en los teléfonos. La página, en producción; los archivos, en producción y apagados (§ 10).

Los textos vigentes desde hoy prometen tres cosas que no se cumplen:
1. al borrar la cuenta se borran sus archivos en la nube (privacidad, 6);
2. al borrar la cuenta se borra la copia del teléfono (privacidad, «Copia en tu teléfono»; página de borrado);
3. el enlace de un trabajo se abre en el navegador.

## 1. Qué se leyó

- **Completo:** `files.service.ts`, `fileStorage.ts`, `page.ts`, `public.routes.ts` y `MeRepository.deleteAccount` (API 2.0); `accountFiles.ts` (eAuction 2.0); `app_database.dart`, `tables.dart`, `preferences.dart` y `secure_store.dart` (app); el texto de la maqueta del enlace, entrega 2.
- **Por partes:** `me.service.ts`, `workouts.service.ts`, `session_controller.dart`, `sync_controller.dart`, `file_uploads.dart`, `reminders_controller.dart`, `legacy_database.dart`, 04-TRABAJOS y los textos legales.
- **Solo buscado:** la 2.3.1, por el inventario (`inventario_231/01_arranque_cuenta.md`, 3.20).
- **Producción, solo lectura:** las columnas de archivos. Solo se guardaron los totales.

## 2. Cifras de producción

| Dato | Valor |
|---|---|
| Archivos distintos nombrados en la base (perfil, caballos, trabajos y la imagen de los enlaces) | 3.191 |
| Cuentas con archivos; la que más tiene | 95; 1.227 archivos |
| Archivos nombrados en más de una fila | 53 |
| Archivos nombrados por dos dueños distintos | 0 |
| **El mismo archivo en un trabajo que se queda y en otro que se borraría** | **28** |
| Archivos de trabajos; en trabajos que otra persona también tiene | 3.043; 1.441 |
| Enlaces de trabajos, todos de la 2.3.1 | 95 |
| Filas de `workoutstream` con archivos; de `galleryrating` con foto | 80; 46 |

`workoutstream` y `galleryrating` no entran en los 3.191: hay que incluirlas al implementar.

**Un mismo campo viene escrito de varias formas:** el nombre solo, la URL con `:443`, la URL sin `https://` y varios nombres separados por comas. Todo lo que borre o muestre archivos tiene que entenderlas.

## 3. Archivos en la nube al borrar la cuenta

**Hoy:** `DELETE /me` borra las filas y no toca los archivos. El borrado del bucket está apagado para todo (`SPACES_DELETE_ENABLED`).

**eAuction** borra primero los archivos que solo usa esa cuenta y después la cuenta. Compara **por dueño**. Aquí eso no sirve: los trabajos que otros tienen se quedan con el dueño viejo en `createdBy`, y se perderían sus archivos.

**Propuesta:**
1. Dentro de la misma transacción, anotar los archivos de las filas que se van a borrar.
2. Borrar las filas y buscar esos archivos en **todas las filas que quedan**. El que aparezca se conserva.
3. Borrar del bucket los demás, por lotes, y confirmar la transacción al final.
4. Si el bucket falla, no se confirma nada: la cuenta sigue viva y se reintenta.

**Riesgos:**
- El bucket no tiene réplica: lo borrado no vuelve. Por eso se ensaya primero en seco, con la lista de una cuenta real y sin borrar.
- Si falla a medias, la cuenta sigue viva con algunos archivos ya borrados. Es el mismo riesgo de eAuction.
- El borrado por lotes en Spaces hay que certificarlo en `app/qa-v2/`.

**La 2.3.1:** quien borre su cuenta desde ella usa el API 1, que esta propuesta no cambia.

**Aparte:** la base tiene tres copias de usuarios de agosto (`user_backup_pre_*`) que el borrado de cuenta no limpia. Hay que decidir cuándo se eliminan.

## 4. La copia del teléfono

**Hoy:** `accountDeleted()` borra la sesión, apaga la biometría y devuelve la bienvenida. Los recordatorios se cancelan solos al salir. La base local queda.

**Propuesta,** solo después de que el API confirme el borrado:

| Qué | Cómo |
|---|---|
| Sincronía en marcha | Se espera a que termine, para que no vuelva a escribir |
| Caballos, trabajos, marcas y comentarios de la cuenta | Se borran, también lo que faltaba por subir |
| Colas `outbox` y `file_upload`, con sus copias en `pendientes/` | Se borran las de esa cuenta |
| Cronómetro a medias, sus archivos y la transmisión | Se borran los de esa cuenta |
| Fotos en caché | Se vacía la caché |
| La base de la 2.3.1 y sus archivos sueltos | Se borran si la base solo tiene esa cuenta; si tiene otra, no se tocan |
| **Lo pendiente de otra cuenta en ese teléfono** | **Se queda** |
| Las fotos guardadas en la galería del teléfono | Se quedan: son del usuario |

**Escenarios:**
- **Sin red:** no se puede borrar la cuenta; nada cambia.
- **El API borró, pero la respuesta se perdió:** la app intenta renovar la sesión. Si el API la rechaza, la cuenta ya no existe y se limpia el teléfono.
- **Cerrar sesión:** sigue igual, no borra nada.

## 5. La página `/w/:código`

**Ya existe:** el enlace, sus permisos y sus datos (`GET /share-links/workout/:code`, certificado), el marco de las páginas y la maqueta, entrega 2, aprobada el 8-Dic.

**Falta la página:**
- los bloques de la maqueta: quién comparte, tiempo, distancia, velocidad, parciales del último al primero, óvalo, detalles, caballo, fotos, videos y notas de voz;
- español o inglés, claro u oscuro, y la vista previa para WhatsApp;
- «No encontramos este trabajo», con 404 y sin decir por qué;
- las direcciones de los archivos corregidas: hoy el endpoint devuelve `filename` tal como está en la base (§ 2), y con un nombre solo la foto no abriría.

**«Agregar a mi cuenta» es otro tramo.** Necesita recibir trabajos en la app, una migración y los enlaces del sistema. En el droplet, esos enlaces solo cubren hoy las rutas de la 2.3.1. El texto legal solo promete abrirlo en el navegador.

**La 2.3.1:** sus 95 enlaces siguen en el API 1.

## 6. Resuelto por precedente

| Qué | Fuente |
|---|---|
| Lo compartido se queda para los demás, con sus archivos | Doc 01, 8-Dic; privacidad, 6 |
| Primero los archivos y la cuenta al final | eAuction `me.service.ts` |
| Borrar la cuenta borra los datos del teléfono | La 2.3.1 limpia sus tablas (`user_provider.dart:1101-1129`) |
| Lo pendiente de otra cuenta no se pierde | CLAUDE.md; `forgetOtherAccounts` |
| Contenido y diseño de la página | Maqueta del enlace, entrega 2 |

## 7. Abierto, para Luis

1. **Encender el borrado solo para «Borrar cuenta».** Quitar una foto suelta seguiría sin borrarla de la nube mientras viva la 2.3.1, que puede volver a nombrarla desde una copia vieja. **Recomendación: sí.**
2. **Publicar la página sin «Agregar a mi cuenta»,** y hacer ese botón después con su propio 360. **Recomendación: sí.**
3. **El otro teléfono de la misma cuenta** (dueños y testers). Se cierra la sesión, pero su copia queda hasta que entre otra cuenta. **Recomendación:** que el API diga que la cuenta se borró y ese teléfono también se limpie al conectarse.

## 8. Orden y pruebas

1. **La copia del teléfono** (app). Pruebas: dos cuentas en el mismo teléfono, pendientes propios y ajenos, sincronía en marcha, respuesta perdida y base de la 2.3.1.
2. **La página `/w/`** (API). Pruebas: las formas del campo de archivos, los dos idiomas, sin caballo, sin archivos y enlace que no sirve.
3. **Los archivos en la nube** (API), al final por ser lo único irreversible. Pruebas: el archivo repetido entre un trabajo que se queda y otro que se borra, y el bucket caído. Después, ensayo en seco con datos reales.

Cada subida a producción lleva su script y el sí de Luis.

## 9. La limpieza del teléfono, como quedó (13-Dic, 13:16)

**App** (`lib/core/session/account_wiper.dart`): hace lo de la tabla del § 4.
- La cuenta queda anotada antes de cerrar la sesión. Si la app se cierra a la mitad, la limpieza sigue en el próximo arranque.
- Solo corre con la prueba del API. Cerrar sesión, una ranura liberada, una sesión vencida o un fallo de red no borran nada.

**API, la prueba:** al borrar la cuenta queda en `sync_tombstone` una fila `account` por sesión abierta, con parte de la huella de su token. Sin migración.
- Quien presenta esa sesión, o su token de acceso, recibe 401 `ACCOUNT_DELETED`. Cualquier otro recibe lo de siempre.
- Con esto se limpia el otro teléfono de la cuenta y se resuelve la respuesta perdida.
- Si la cuenta se borra desde la 2.3.1 (API 1) no queda esa marca: el teléfono con la 2.5 solo cierra la sesión.

**Dos fallos que ya existían, corregidos:**
1. La foto o la nota que esperaba subir se perdía si entraba otra cuenta y después volvía la primera. Ahora espera a que bajen sus trabajos.
2. El aviso «Sesión cerrada desde otro teléfono» no se veía estando dentro de la app.

**Pruebas:** app 485/485, API 237/237. Certificado contra la base de prueba: `certify-more.mjs` 86/86, con las filas de los demás usuarios sin cambios, y `certify-access.mjs` 83/83.

**Para el tramo de los archivos:** `sync_tombstone.payload` guarda copias de los caballos y trabajos borrados. Al borrar la cuenta también hay que vaciarlas.

## 10. Los archivos en la nube, como quedó (13-Dic, 14:49)

**Hecho en el API y en producción desde las 14:51, apagado.** El detalle, en `api_v2/02-MAS.md`, 3.8, pasos 15 y 16.

**Dos correcciones a este 360:**
1. `galleryrating` **no** lleva archivos del usuario: son los números del catálogo de la galería (`46.jpg`). Queda fuera.
2. `sync_tombstone` sí nombra archivos de trabajos y caballos ya borrados. Se incluyen.

**Certificado** con el bucket real, solo bajo `app/qa-v2/`: `certify-account-files.mjs` 37/37 y `certify-more.mjs` 86/86. Pruebas del API: 267/267.

**Ensayo en la copia** (`rehearse-account-files.mjs`: el borrado de verdad, deshecho; no toca el bucket ni la base). Qué pasaría si cada cuenta borrara la suya, de una en una:

| Dato | Valor |
|---|---|
| Cuentas probadas; con error | 289; 0 |
| Con archivos | 92 |
| Archivos que se borrarían, sumando todas | 1.852 |
| Archivos que se conservan porque otra fila los nombra | 80 |
| La que más borraría | 589 |
| Nombres sin forma de archivo de usuario | 0 |

Los archivos de los trabajos que otra persona también tiene no entran en la cuenta: esos trabajos no se borran.

**Falta, con el sí de Luis:** encenderlo (`SPACES_ACCOUNT_DELETE_ENABLED=true` en el `.env` del droplet y reiniciar el proceso) y probarlo con una cuenta nueva.


**Encendido el 18-Dic-2026, a las 21:38** (Luis: «Sí, enciéndelo, prepáralo, ejecútalo de una vez»):
- **El script:** `scripts/droplet/borrado_nube.sh`, con ensayo en seco, `--apply` y `--undo`.
- **El respaldo del `.env`:** `api_echronometer_v2/backups/.env.backup_20261218_213853_borrado_nube`.
- **Comprobado después:**
  - el Node con que pm2 arranca el API lee `SPACES_ACCOUNT_DELETE_ENABLED=true`;
  - pm2 está en línea, reiniciado;
  - `/v2/health` responde 200;
  - el API 1 no se tocó y responde 200.
- **El ensayo en seco** primero falló sin escribir nada: el `node` del sistema es la v18 y no conoce `--env-file`. El API corre con la v24 de `/home/lescalona/node`, y el script ahora la toma de pm2.
- **Falta:** probarlo con una cuenta nueva. Se crea, se sube una foto y se borra la cuenta desde la app; después se comprueba que la foto ya no está en Spaces.
