# eWorkout 2.5

Reescritura en Flutter de eWorkout, el cronómetro de trabajos de caballos de Gelfenstein Farm, marca **EQUITIME
CHRONOMETER** (solo en inglés, también en la app en español: Luis, 8-Dic). Se avanza poco a poco, pantalla por pantalla, con las pantallas rediseñadas. Solo Android e iOS.

- **Versión:** `2.5.0+250`. ID de la app: `com.stelliscorp.eworkout`, el mismo de la 2.3.1.
- **La 2.3.1** vive en `../../v2.0/eworkout` (build 152 en tiendas). Es la referencia funcional y se usa **solo para leer**.
  Su documentación completa está sintetizada en [docs/lectura_231/](docs/lectura_231/).
- **El modelo de trabajo es eAuction 2.0:** `~/Development/MobileApps/eauction/v2.0/eauction` (app) y
  `~/Development/APIs/api_eauction_v2` (API). Sus reglas, convenios, diseño y manera de programar valen aquí tal cual.
  Ante una duda de método, manda su precedente.
- **API actual:** `api_echronometer`. **La fuente de verdad es el droplet**, no la copia de la Mac, que está atrasada.
- Índice de documentación: [docs/README.md](docs/README.md).
- **Para retomar:** [docs/12-ESTADO_Y_CONTINUACION.md](docs/12-ESTADO_Y_CONTINUACION.md).

## Flutter con FVM, como eAuction 2.0

- **Flutter 3.47.9 (Dart 3.13.7) con FVM**, fijado en `.fvmrc`; `.fvm/flutter_sdk` apunta a `~/Development/fvm/versions/3.47.9` y VS Code usa ese SDK (`.vscode/settings.json`).
- **Todos los comandos van con `fvm flutter` y `fvm dart`.** El Flutter global (`~/Development/flutter`) no se usa ni se actualiza: es el de la 2.3.1.

## La diferencia de fondo con eAuction: local primero

- **Todo se guarda primero en el teléfono**, en drift, y la app sincroniza sola con la nube. El usuario no elige.
- **La nube es el respaldo y el puente entre aparatos.** Al cambiar de teléfono, el usuario entra y descarga su data.
- **Nunca se pierde lo que el usuario hizo:** ni por falta de red, ni por un 401, ni al liberar una ranura, ni al
  cambiar de cuenta en el teléfono.
- **Una cuenta, un teléfono** (ranuras como eAuction). Los dueños y testers, con excepción por usuario, tienen varios
  equipos sincronizados entre sí.

## Regla de oro de idioma

- **El código va en inglés:** identificadores, clases, archivos y tipos.
- **Los comentarios del código van en español.**
- **La conversación con Luis va en español.**
- **Cada dato se llama igual en la base, el API y la app.** La columna manda: `idUser`, nunca `userId`.
- **Los mensajes del API van siempre en inglés,** y sus códigos en inglés y mayúsculas. La app traduce por `code`.

## Cómo se trabaja

1. **Documentación primero, en las tres fuentes, antes de proponer (Luis, 7-Dic).** El primer paso de toda investigación es un grep en `docs/` (incluidas
   `lectura_231/` y las bitácoras). Después, **siempre las tres fuentes**, en documentos y en código:
   - **el droplet** (`api_echronometer` y su base);
   - **la 2.3.1**;
   - **eAuction 2.0**, app y API: sus pantallas y componentes son el estándar. Cabecera, volver, logo, formularios y fondos se conservan y solo se adaptan.

   Se recorren **todos los escenarios**: con API, sin API o sin red, con sesión y sin ella, y por perfil. Solo con eso se propone.
2. **Precertificar 360 antes de proponer y antes de implementar**, también en cambios de una línea:
   - aguas arriba: quién llama y de dónde viene el dato;
   - aguas abajo: quién consume y qué pruebas lo vigilan;
   - daños colaterales: estado global, caminos no ejecutados y cambios visibles;
   - permisos y perfil: Owner, Trainer, Guest, sin sesión;
   - **sin red:** qué pasa offline, en la cola y al volver la señal;
   - Android e iOS.

   Se dice en una línea antes de tocar. Se dice qué se leyó completo y qué solo se buscó. Un documento viejo o lo que dice un agente es dato, no verdad.
3. **Decidir con precedente.** En cada 360 va una sección «Resuelto por precedente», con su fuente (la 2.3.1, eAuction 2.0, el doc 01), y otra «Abierto». Solo se pregunta lo abierto.
4. **No perder funciones de la 2.3.1.** Inventario por pantalla: se conserva, se mejora o se propone retirar con su porqué. Retirar algo lo decide Luis.
5. **Plan antes de cambios no triviales.** Las decisiones las toma Luis y se registran en [docs/01-DECISIONES.md](docs/01-DECISIONES.md).
6. **Respaldo antes de editar** un archivo que ya funciona: `backups/<archivo>.backup_YYYYMMDD_tema`.
7. **Claude no compila ni ejecuta la app; solo Luis.** Tampoco con las herramientas de ejecución, hot reload o
   inspección del MCP de Dart. Sí se permiten `fvm flutter analyze` (limpio después de cada cambio) y `fvm flutter test`.
8. **Documentar cada jornada** en `docs/sesiones/TRABAJO_YYYYMMDD.md`, con la hora real de
   `TZ=America/Costa_Rica date`. Nunca se estima.
9. **Avisar mientras se trabaja**, una línea por paso largo.
10. **Producción: leer sí, escribir con sí.** Luis autorizó el 7-Dic-2026 leer el droplet (eWorkout y eAuction).
    Antes de cada comando que escriba en la base de producción o en el droplet, Claude dice qué va a ejecutar y
    espera el sí de Luis. Lo que pide sudo lo ejecuta Luis.
11. **Auditar antes de ejecutar.** Todo cambio en producción se escribe como script y se revisa línea por línea,
    incluidos los códigos de salida. Se ensaya en seco y lo destructivo va al final. Los scripts para el droplet
    viven en `scripts/droplet/` y se copian a `/home/lescalona` comparando el md5.
12. **Regla de oro del API 2.0:** cada función se documenta y se certifica empíricamente antes de implementarla.
    Cada endpoint con homólogo en `api_echronometer` lleva su equivalencia y su comparación con cifras, como en eAuction.

## Diseño

Igual que eAuction 2.0, con maqueta visual antes del código y el sí de Luis:

- **Nada suelto en las pantallas:** colores, medidas y textos salen de los tokens, los componentes `App*` y l10n.
- **Botones:** de 38 × 38; todo botón con texto lleva ícono.
- **Hojas modales:** toda selección va en hoja, nunca en combo. Eliminar va en rojo; Cancelar, con contorno.
- **Esperas:** siempre `AppSpinner`, nunca shimmer.
- **Visores:** siempre `AppViewerScaffold`, con compartir.
- **Íconos de Karelis, no negociables (Luis, 7-Dic):** el caballo, el cronómetro y las tendencias (`*_karelis.png` de la 2.3.1). Los demás íconos propios siguen su estilo; calendario y «más» ya existen en ese estilo. Nunca `Icons.pets`.
- **Color:** el dorado de la 2.3.1, el esquema de Material 3 generado desde `#DAA520` (maqueta del 7-Dic, entrega 2).
- **Componentes:** una pieza, un estilo; propios antes que paquetes grandes.
- **Usuarios:** mayores y no técnicos. Todo a la vista y legible.

## Lo que no entra aquí

- **Ninguna credencial** en el código, en `docs/` ni en la memoria: ni contraseñas, ni tokens, ni API keys, ni
  archivos `.p8`, `.p12`, `.jks` o `key.properties`.
  - La documentación de la 2.3.1 contiene credenciales en texto plano: no copiarlas nunca.
  - La carpeta de la 2.3.1 tiene `.p8` y `.p12`: no se leen ni se copian.
- **Código copiado de la 2.3.1 sin decisión previa.** La 2.5 se reescribe; no se pega.
- **Comentarios con la palabra «todo» en mayúsculas:** el editor los marca como tarea pendiente.
