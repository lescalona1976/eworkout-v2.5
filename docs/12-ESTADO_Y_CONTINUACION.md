# Estado y continuación de eWorkout 2.5

**Para retomar, empieza aquí.** Actualizado: 7-Dic-2026, 20:02 (Costa Rica).

## Dónde estamos

- **Meta (Luis, 7-Dic):** API 2.0 y 2.5 en la primera semana de enero de 2027. No se parcha más el API 1.
- **Método (como eAuction):** tramos verticales: documento → base de prueba → endpoints del API 2.0 con Postman → pantallas → prueba de Luis.
- **Base de la app hecha:** el proyecto Flutter con el tema dorado, los tokens, los componentes `App*` iniciales, drift, el cliente del API, la conectividad y la barra de 5 pestañas. Analyze está limpio y pasan 14 pruebas.
- **Tramo 1, acceso:**
  - **El diseño:** maqueta 4 aprobada ([sesiones/maqueta_acceso_entrega4_20261207.html](sesiones/maqueta_acceso_entrega4_20261207.html)), con su 360 en [sesiones/360_ACCESO_20261207.md](sesiones/360_ACCESO_20261207.md).
  - **El documento de los endpoints**, aprobado: [api_v2/01-ACCESO.md](api_v2/01-ACCESO.md).
  - **La base de prueba `echronometer_test`** en el droplet: una copia de producción más los 8 usuarios de la base v1. Producción no se tocó.
  - **El API** (`~/Development/APIs/api_echronometer_v2`): los endpoints de acceso están hechos y certificados 83/83, con 86 pruebas.
  - **Postman:** la colección «Equitime Chronometer API 2.0» (19 peticiones) y el entorno «Equitime Chronometer Local».
  - **Para trabajar en local:** `scripts/dev.sh` abre el túnel y el API de un golpe.
- **GitHub:** `lescalona1976/eworkout-v2.5` y `lescalona1976/echronometer-api-v2`, privados. El CI del API está pendiente porque el token no tiene el permiso `workflow`.
- **Bitácora del día:** [sesiones/TRABAJO_20261207.md](sesiones/TRABAJO_20261207.md).

## Siguiente paso

1. **Luis prueba en el teléfono el arranque, el ícono, la bienvenida y el acceso** (hechos el 7-Dic: maquetas 4 y 5, 48 pruebas, en GitHub).
   - Primero borrar la app del teléfono.
   - Correr `scripts/dev.sh --lan` en el API y luego `fvm flutter run --dart-define=API_BASE_URL=http://<IP>:4400`.
   - Lo que queda abierto está en `sesiones/360_ARRANQUE_Y_ACCESO_APP_20261207.md`.
2. **Pendientes del tramo 1:**
   - los ids de Iván y Karelis en `user_device_limit`;
   - el logo para los correos;
   - la comparación en vivo con el API 1.
3. **Al lanzar:**
   - la migración 001 en producción;
   - la copia `v1-prod` de los 8 usuarios, con el sí de Luis.
4. **Abiertos de antes:**
   - los 5 puntos del 06;
   - el cronómetro con la opción A o B y la pantalla de entrada;
   - las placas de los íconos de Karelis en modo oscuro;
   - el bloque A de permisos;
   - las preguntas del 02.

## Preguntas abiertas para Luis

Consolidadas en [02-INVENTARIO_V231.md](02-INVENTARIO_V231.md), sección «Preguntas consolidadas», y resumidas en
[01-DECISIONES.md](01-DECISIONES.md), «Pendientes».

## Dónde está cada cosa

| Qué | Dónde |
|---|---|
| La 2.3.1 (solo lectura) | `~/Development/MobileApps/eworkout/v2.0/eworkout` |
| Modelo de trabajo | `~/Development/MobileApps/eauction/v2.0/eauction` y `~/Development/APIs/api_eauction_v2` |
| API actual (copia atrasada) | `~/Development/APIs/api_echronometer` |
| API actual (verdad) | droplet, `~/api_echronometer`, PM2 `api_echronometer`, puerto 4200 |
| Panel PHP de eWorkout | droplet, `/var/www/apps/eworkout` |
| Scripts para el droplet | `scripts/droplet/`. Se copian a `/home/lescalona` y Luis ejecuta con sudo |
| Respaldo de nginx del 7-Dic | droplet, `/var/backups/nginx/apps.gelfensteinfarm.com.backup_20261207_170324_cerrar_privados` |

## Riesgos vivos

- **Credenciales expuestas sin rotar:**
  - las cuentas de servicio de Firebase (eAuction y eWorkout);
  - la clave root de MySQL;
  - la llave de Spaces;
  - el token de GitHub;
  - la clave SMTP;
  - el `JWT_KEY` de `api_echronometer`;
  - la llave de OpenWeatherMap.
- **Huecos de `api_echronometer` registrados, no corregidos:**
  - ~~`/api/migration/*` y `/api/test/fcm-by-user` sin autenticación~~: cerrados el 7-Dic (`/migrate` pide sesión y solo da lo propio);
  - IDOR por `idUser` del cuerpo;
  - `forgotPassword` envía la clave en claro.

  Ver `lectura_231/` y la bitácora.
