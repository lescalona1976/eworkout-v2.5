# 360 del arranque, el ícono, la bienvenida y el acceso en la app (7-Dic-2026)

> **Estado:** implementado el 7-Dic en tres commits locales (fases 1 a 3); falta la prueba de Luis en el teléfono. Luis aprobó la maqueta 4 (acceso) y la maqueta 5 (arranque, ícono y bienvenida) con «Sí a todo».
> Fuentes: `maqueta_acceso_entrega4_20261207.html`, `maqueta_arranque_entrega5_20261207.html`, `360_ACCESO_20261207.md`,
> `docs/api_v2/01-ACCESO.md` y el doc 01 del 7-Dic.

## Qué se leyó

**Leído completo en eAuction 2.0:**
- **Arranque y bienvenida:** `splash_screen.dart`, `onboarding_screen.dart` y `app_pager.dart`.
- **Acceso:** `login_screen.dart`, `forgot_password_screen.dart`, `register_screen.dart`, `device_limit_sheet.dart` y `biometric_method.dart`.
- **Sesión:** `session_controller.dart`, `session_models.dart`, `device_identity.dart`, `app_notices.dart` y `biometrics.dart`.
- **Almacenamiento:** `preferences.dart` y `secure_store.dart`.
- **Acceso, capa de datos:** `auth_api.dart`, `auth_models.dart`, `auth_providers.dart` y `auth_rules.dart`.
- **Arranque de la app:** `router.dart`, `app.dart`, `config.dart` y `main.dart`.
- **Componentes:** `app_backdrop.dart`, `app_form_page.dart`, `app_logo.dart`, `app_language_switch.dart`, `app_switch.dart`, `app_text_field.dart`, `app_message.dart`, `app_bar_back_button.dart`, `app_dialog.dart` y `app_icons.dart`, más `AppHeaderLogo` (`app_sliver_header.dart:177-225`).
- **Configuración:** el bloque `flutter_launcher_icons` y las dependencias del `pubspec.yaml`.

**Leído completo en el API 2.0:** `auth.schema.ts`, `auth.routes.ts`, `messages.ts` y los `throw` de `auth.service.ts`, que dan los códigos y los cuerpos exactos.

**Leído en la 2.3.1:**
- Las claves `wa_language` (`'es'`/`'en'`) y `wa_isonboarding` (`'true'`/`'false'`) en `general_provider.dart`.
  - Se guardan en `FlutterSecureStorage` con `encryptedSharedPreferences: true` en Android y `first_unlock` en iOS.
- Los enlaces de términos y privacidad, en `signup_page.dart:119` y `settings_page.dart:276`: los dos responden 200.

**Leído en la 2.5:** todo `lib/` y las pruebas.

## Aguas arriba

- **Las preferencias:**
  - `SharedPreferences` (nuevo, como eAuction): la bienvenida y el idioma elegido.
  - `SecureStore`: el token de renovación, el usuario y el identificador del aparato.
- **La 2.3.1 en el mismo teléfono:** se leen `wa_language` y `wa_isonboarding` del almacenamiento seguro, una sola vez.
  - Se leen con las mismas opciones con que se escribieron.
  - En Android, `flutter_secure_storage` 11 migra solo los datos de `encryptedSharedPreferences`.
- **El API 2.0:** `/auth/login`, `/register`, `/email/verify`, `/email/code`, `/password/forgot`, `/devices/release`, `/refresh` y `/logout`.
  - La app lo encuentra en `AppConfig.apiBaseUrl`, que mientras tanto se cambia con `--dart-define=API_BASE_URL=http://<IP de la Mac>:4400`.

## Aguas abajo

- **El router** decide qué pantalla abre. Sin invitado (2.3.1), cualquier ruta interna sin sesión lleva al login.
- **El cliente de red** recibe los ganchos de la sesión: el token, la renovación ante `TOKEN_EXPIRED`, `SESSION_KICKED` y `UPDATE_REQUIRED`.
- **Las pruebas:** `theme_smoke_test` arrancaba directo en las pestañas y ahora tiene que entrar con sesión. Se le da una sesión de prueba.

## Daños colaterales

- **El esqueleto** arrancaba en `/home`. Ahora arranca en `/`.
- **`AppButton` sigue exigiendo ícono.** Los enlaces de texto de la maqueta 4 («¿Olvidaste tu clave?», «Crear cuenta», «Inicia sesión») van en un componente aparte, `AppLinkButton`. Es la excepción de eAuction para enlaces, sin aflojar la regla de los botones.
- **`MainActivity`** pasa a `FlutterFragmentActivity`, porque la biometría lo exige (eAuction).
- **El manifiesto principal no tenía el permiso `INTERNET`:** en *release*, Android no habría tenido red. Se agrega, como eAuction.

## Perfiles

- **Owner, Trainer y Guest:** el acceso es igual para todos. El perfil llega con los datos, en tramos posteriores.
- **Sin sesión:** solo el arranque, la bienvenida y las pantallas de acceso. No hay invitado.

## Sin red

| Caso | Qué pasa |
|---|---|
| Con sesión guardada | El arranque abre **directo**, sin login. La renovación va en segundo plano; si falla por red, la sesión se queda |
| Sin sesión | El login se ve completo. «Entrar» muestra «Sin conexión…» sin borrar lo escrito (maqueta 4, cuadro 2) |
| Bienvenida | El video muestra «No se pudo cargar el video» y se puede saltar |
| Crear cuenta, verificar u olvidé mi clave | El mismo aviso. Nada se pierde |
| 401 de renovación (`INVALID_REFRESH_TOKEN`, `ACCOUNT_DISABLED`) | Se olvida la sesión y se va al login. **No se toca nada local** (drift) |
| `SESSION_KICKED` | Aviso único y login. No reactiva la bienvenida |

## Android e iOS

- **Ícono:**
  - `flutter_launcher_icons` 0.14.4, como eAuction, con fondo blanco;
  - iOS sin transparencia;
  - Android clásico y adaptativo.
- **Arranque nativo, hecho a mano como eAuction:**
  - **iOS:** `LaunchScreen.storyboard` con el logo completo, al 84 % del ancho y como mucho 480, sobre blanco.
  - **Android:** `launch_background` blanco con el logo centrado. En Android 12 o más, el sistema pone el ícono sobre blanco.
- **Biometría:** Face ID con `NSFaceIDUsageDescription` en iOS y `USE_BIOMETRIC` en Android.
- **Video:** `video_player`. Los videos son https, así que no hace falta abrir permisos de red en iOS.

## Resuelto por precedente

| Pieza | Fuente |
|---|---|
| El arranque de 2 s que restaura la sesión sin esperar la red | eAuction `splash_screen.dart` |
| La bienvenida: «Saltar» sale, «Empezar» en la última, «Mostrar al iniciar», ES·EN, video sin sonido y en bucle sin cortar la música | eAuction `onboarding_screen.dart` |
| La bienvenida se reactiva al cerrar sesión a propósito y no por expulsión | eAuction `session_controller.dart` |
| El idioma elegido manda; si no hay, el del teléfono (es→es, el resto→en) | eAuction `preferences.dart` |
| El token en memoria (1 h) y el de renovación en el almacenamiento seguro (90 días), con una sola renovación a la vez | eAuction `session_controller.dart` |
| La hoja del límite de aparatos, que libera uno y entra | eAuction `device_limit_sheet.dart` |
| La clave olvidada en un paso, con el aviso verde y «Volver a iniciar sesión» | eAuction `forgot_password_screen.dart` |
| Crear cuenta con nombre y apellido en una fila, correo, clave con su regla, teléfono opcional, términos y huella | eAuction `register_screen.dart` |
| La biometría solo abre la sesión guardada y nunca guarda la clave | eAuction `biometrics.dart` |
| Sin invitado | La 2.3.1 y el 360 del acceso |
| Fondo blanco con el logo completo; el ícono de la 2.3.1, nítido; los 7 videos; respetar `wa_isonboarding`; sin «?» en el arranque ni en la bienvenida | Luis, maqueta 5 |
| Verificar el correo con el código de 6 cifras, sin sesión hasta verificar | Luis, el doc 01 y `01-ACCESO.md` |

## Abierto

1. **La ayuda «?».** Los 16 videos de la tabla `help` vienen con su tramo. Mientras tanto, el «?» abre una hoja con un texto corto de ayuda de esa pantalla.
2. **El identificador del aparato de la 2.3.1.** La 2.5 crea el suyo (`ew2_deviceId`). Si se hereda el de la 2.3.1, el mismo teléfono contaría como la misma ranura. Ya estaba abierto en `secure_store.dart`.
3. **La lectura de las claves de la 2.3.1 en Android** depende de la migración automática de `flutter_secure_storage` 11. Hay que probarla en un teléfono que tenga la 2.3.1 instalada.
4. **`AppConfig.apiBaseUrl`** apunta a `/v2` del droplet, que todavía no existe. Para probar en el teléfono hace falta `--dart-define` con la IP de la Mac.
