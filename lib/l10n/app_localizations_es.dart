// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'EQUITIME CRONÓMETRO';

  @override
  String get navChronometer => 'Cronómetro';

  @override
  String get navHorses => 'Caballos';

  @override
  String get navTrends => 'Tendencias';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navMore => 'Más';

  @override
  String get navComingSoon => 'En construcción';

  @override
  String get chronometerTitle => 'Cronómetro';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get networkOffline => 'Sin conexión a internet';

  @override
  String get networkServerDown => 'No hay comunicación con el servidor. Reintentando…';

  @override
  String get networkBack => 'Conexión restablecida';

  @override
  String get stateOfflineTitle => 'Sin conexión';

  @override
  String get stateOfflineBody => 'Cuando vuelva la conexión, esto se carga solo.';

  @override
  String get stateServerDownTitle => 'El servidor no responde';

  @override
  String get stateErrorTitle => 'No se pudo cargar';

  @override
  String get stateErrorBody => 'Algo salió mal. Vuelve a intentar.';

  @override
  String get retry => 'Reintentar';

  @override
  String get errorNoConnection => 'Sin conexión. Revisa tu internet y vuelve a intentar.';

  @override
  String get errorTimeout => 'El servidor tardó demasiado. Vuelve a intentar.';

  @override
  String get errorServer => 'El servidor no responde ahora. Intenta en unos minutos.';

  @override
  String get errorGeneric => 'Algo salió mal. Vuelve a intentar.';

  @override
  String get tagline => 'Bienvenido a Equitime Cronómetro';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get welcomeTitle => 'BIENVENIDA';

  @override
  String get showOnStartup => 'Mostrar al iniciar';

  @override
  String get skip => 'Saltar';

  @override
  String get next => 'Siguiente';

  @override
  String get getStarted => 'Empezar';

  @override
  String pageCount(int current, int total) {
    return '$current / $total';
  }

  @override
  String get videoUnavailable => 'No se pudo cargar el video.';

  @override
  String get signInTitle => 'Iniciar sesión';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Clave';

  @override
  String get showPassword => 'Ver la clave';

  @override
  String get hidePassword => 'Ocultar la clave';

  @override
  String get forgotPassword => '¿Olvidaste tu clave?';

  @override
  String get signIn => 'Entrar';

  @override
  String get or => 'o';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get help => 'Ayuda';

  @override
  String get helpLogin =>
      'Escribe el correo y la clave de tu cuenta de Equitime Cronómetro y toca «Entrar». Si es tu primera vez, toca «Crear cuenta». Si no recuerdas la clave, toca «¿Olvidaste tu clave?» y te mandamos una temporal.';

  @override
  String get helpForgot =>
      'Escribe el correo de tu cuenta. Te mandamos una clave temporal que vale 24 horas; entra con ella y cámbiala cuando quieras.';

  @override
  String get helpRegister =>
      'Llena tus datos y acepta los términos. Te mandamos un código de 6 cifras para verificar tu correo antes de entrar.';

  @override
  String get helpVerify =>
      'Abre el correo que te mandamos y escribe aquí el código de 6 cifras. Si no llega, revisa el correo no deseado o pide otro código.';

  @override
  String get helpVideosSoon => 'Pronto: el video de ayuda de cada pantalla.';

  @override
  String get biometricFace => 'Face ID';

  @override
  String get biometricTouch => 'Touch ID';

  @override
  String get biometricFingerprint => 'la huella';

  @override
  String get biometricReason => 'Confirma que eres tú para entrar';

  @override
  String get biometricEnableReason => 'Confirma que eres tú para activar el acceso rápido';

  @override
  String biometricEnabledHint(String method) {
    return 'Listo: la próxima vez entrarás con $method. Esta vez, con tu clave.';
  }

  @override
  String sessionLocked(String method) {
    return 'Tu sesión está guardada. Usa $method para entrar, o escribe tu clave.';
  }

  @override
  String biometricNextTime(String method) {
    return 'Entrar con $method la próxima vez';
  }

  @override
  String get deviceLimitTitle => 'Tu cuenta ya está abierta en otro teléfono';

  @override
  String deviceLimitBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puedes usarla en $count teléfonos a la vez.',
      one: 'Puedes usarla en 1 teléfono a la vez.',
    );
    return '$_temp0 Libera uno para entrar en este. Lo guardado en el otro teléfono no se pierde.';
  }

  @override
  String deviceLastUsed(String date) {
    return 'Último uso: $date';
  }

  @override
  String get deviceUnknown => 'Teléfono';

  @override
  String get releaseAndSignIn => 'Liberar y entrar aquí';

  @override
  String get registerSubtitle => 'Con tu cuenta, tus trabajos se respaldan en la nube y pasan a tu próximo teléfono.';

  @override
  String get firstName => 'Nombre';

  @override
  String get lastName => 'Apellido';

  @override
  String get passwordWithRule => 'Clave (mínimo 6 caracteres)';

  @override
  String get phoneOptional => 'Teléfono (opcional)';

  @override
  String get acceptTermsPrefix => 'Acepto los ';

  @override
  String get termsLink => 'términos y condiciones';

  @override
  String get acceptTermsMiddle => ' y la ';

  @override
  String get privacyLink => 'política de privacidad';

  @override
  String get registerCodeNote => 'Al crearla te mandamos un código de 6 cifras para verificar el correo.';

  @override
  String get alreadyHaveAccount => '¿Ya tienes cuenta?';

  @override
  String get signInLink => 'Inicia sesión';

  @override
  String get forgotBody => 'Escribe tu correo y te mandamos una clave temporal, válida por 24 horas.';

  @override
  String get send => 'Enviar';

  @override
  String forgotSent(String email) {
    return 'Si $email tiene cuenta, en unos minutos le llega la clave temporal. Revisa también el correo no deseado.';
  }

  @override
  String get backToSignIn => 'Volver a iniciar sesión';

  @override
  String get back => 'Volver';

  @override
  String get verifyTitle => 'Verifica tu correo';

  @override
  String verifyBody(String email) {
    return 'Escribe el código de 6 cifras que mandamos a $email. Vence en 15 minutos.';
  }

  @override
  String get verifyCodeLabel => 'Código de 6 cifras';

  @override
  String get verify => 'Verificar';

  @override
  String get resendCode => 'Reenviar código';

  @override
  String resendCodeIn(String time) {
    return 'Reenviar código ($time)';
  }

  @override
  String get codeResent => 'Te mandamos un código nuevo.';

  @override
  String get wrongEmail => '¿Correo equivocado?';

  @override
  String get changeEmailLink => 'Cámbialo';

  @override
  String get changeEmailTitle => 'Cambiar el correo';

  @override
  String get changeEmailBody => 'Escribe el correo correcto y tu clave. Te mandamos ahí un código nuevo.';

  @override
  String get newEmail => 'Correo nuevo';

  @override
  String get change => 'Cambiar';

  @override
  String get verifyNote =>
      'Si no llega, revisa el correo no deseado. Tus datos no se pierden: la cuenta queda creada y puedes verificarla cuando vuelvas.';

  @override
  String verifyAttemptsLeft(int count) {
    return 'El código no es correcto. Te quedan $count intentos.';
  }

  @override
  String get requiredField => 'Este dato es obligatorio.';

  @override
  String get invalidEmail => 'Escribe un correo válido.';

  @override
  String get passwordTooShort => 'La clave debe tener 6 caracteres o más.';

  @override
  String get acceptTermsRequired => 'Acepta los términos y la política de privacidad para continuar.';

  @override
  String get errorInvalidCredentials => 'El correo o la clave no coinciden.';

  @override
  String get errorAccountDisabled => 'Esta cuenta está desactivada. Escríbenos si crees que es un error.';

  @override
  String get errorTooManyAttempts => 'Demasiados intentos. Espera unos minutos y vuelve a probar.';

  @override
  String get errorEmailNotFound => 'No hay una cuenta con ese correo. Revisa que esté bien escrito.';

  @override
  String get errorEmailAlreadyUsed => 'Ya existe una cuenta con ese correo. Inicia sesión o recupera tu clave.';

  @override
  String get errorEmailAlreadyVerified => 'Este correo ya está verificado. Inicia sesión.';

  @override
  String get errorSameEmail => 'El correo nuevo es igual al de ahora.';

  @override
  String get errorInvalidCode => 'El código no es correcto.';

  @override
  String get errorCodeExpired => 'El código venció. Pide uno nuevo.';

  @override
  String get errorResendTooSoon => 'Espera un poco antes de pedir otro código.';

  @override
  String get errorResendDailyLimit => 'Pediste demasiados códigos hoy. Prueba mañana.';

  @override
  String get errorMailUnavailable => 'No pudimos mandar el correo ahora. Prueba más tarde.';

  @override
  String get errorValidation => 'Revisa los datos y vuelve a probar.';

  @override
  String get errorFirstSignInOffline =>
      'Sin conexión. Para entrar la primera vez hace falta señal; lo que escribiste no se borra.';

  @override
  String get updateTitle => 'Actualización necesaria';

  @override
  String get updateBody => 'Esta versión de Equitime Cronómetro ya no funciona. Actualízala para seguir.';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get kickedTitle => 'Sesión cerrada desde otro teléfono';

  @override
  String get kickedBody =>
      'Tu cuenta entró en otro teléfono y esta sesión se cerró. Lo guardado aquí no se pierde. Inicia sesión de nuevo para seguir.';

  @override
  String get notNow => 'Ahora no';

  @override
  String devCodeHint(String code) {
    return 'Código de prueba (solo en desarrollo): $code';
  }

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get moreAppearanceTitle => 'Apariencia';

  @override
  String get moreAppearanceHint => 'Clara, oscura o como el teléfono.';

  @override
  String get moreAppearanceSystem => 'Sistema';

  @override
  String get moreAppearanceLight => 'Claro';

  @override
  String get moreAppearanceDark => 'Oscuro';

  @override
  String get moreLanguageHint => 'La app cambia al instante; se guarda en este teléfono.';

  @override
  String get moreSectionAccount => 'Tu cuenta';

  @override
  String get moreSectionApp => 'La app';

  @override
  String get moreSectionInfo => 'Información';

  @override
  String get moreChangePassword => 'Cambiar clave';

  @override
  String get moreDevices => 'Mis aparatos y accesos';

  @override
  String moreDevicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count aparatos', one: '1 aparato');
    return '$_temp0';
  }

  @override
  String get morePermissions => 'Permisos del teléfono';

  @override
  String get moreWelcome => 'Bienvenida al abrir';

  @override
  String get moreAbout => 'Acerca de';

  @override
  String get morePrivacy => 'Privacidad';

  @override
  String get moreTerms => 'Términos';

  @override
  String get moreClearCache => 'Limpiar caché';

  @override
  String moreCacheCleared(String size) {
    return 'Caché limpia: se liberaron $size.';
  }

  @override
  String get moreDeleteAccount => 'Borrar cuenta';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileSubtitle => 'Tus datos';

  @override
  String get profileFirstName => 'Nombre';

  @override
  String get profileLastName => 'Apellido';

  @override
  String get profilePhone => 'Teléfono (opcional)';

  @override
  String get profileSave => 'Guardar';

  @override
  String get profileSaved => 'Perfil guardado.';

  @override
  String get profilePhoto => 'Tu foto';

  @override
  String get profilePhotoHint => 'Se ve en tu perfil y en lo que compartes.';

  @override
  String get profilePhotoCamera => 'Tomar foto';

  @override
  String get profilePhotoGallery => 'Elegir de tus fotos';

  @override
  String get profilePhotoRemove => 'Quitar la foto';

  @override
  String profileBiometric(String method) {
    return 'Entrar con $method';
  }

  @override
  String get passwordChangeTitle => 'Cambiar clave';

  @override
  String get passwordChangeHint =>
      'Escribe tu clave actual y la nueva, de 6 caracteres o más. Los demás aparatos deberán entrar con la nueva.';

  @override
  String get passwordCurrent => 'Clave actual';

  @override
  String get passwordNew => 'Clave nueva';

  @override
  String get passwordRepeat => 'Repite la clave nueva';

  @override
  String get passwordMismatch => 'Las claves no coinciden.';

  @override
  String get passwordChangeAction => 'Cambiar';

  @override
  String get passwordChanged => 'Clave cambiada.';

  @override
  String get passwordWrong => 'La clave actual no es correcta.';

  @override
  String get deleteAccountTitle => 'Borrar tu cuenta';

  @override
  String get deleteAccountPassword => 'Escribe tu clave para confirmar';

  @override
  String get deleteAccountAction => 'Borrar';

  @override
  String get deleteAccountDone => 'Tu cuenta se borró.';

  @override
  String get devicesTitle => 'Mis aparatos y accesos';

  @override
  String get devicesSection => 'Aparatos con sesión';

  @override
  String get devicesThis => 'Este aparato';

  @override
  String get devicesHint =>
      'Para liberar un aparato, cierra la sesión desde ese teléfono, o entra desde otro y elige cuál liberar.';

  @override
  String get loginsSection => 'Últimos accesos';

  @override
  String get devicesEmpty => 'Sin datos todavía.';

  @override
  String get permissionsTitle => 'Permisos del teléfono';

  @override
  String get permissionsSubtitle => 'Para qué los usa la app';

  @override
  String get permOnUse => 'Se pide al usarlo';

  @override
  String get permOpenSettings => 'Abrir ajustes del teléfono';

  @override
  String get permissionsHint =>
      'Cada permiso se pide la primera vez que hace falta. Para cambiarlo después, abre los ajustes del teléfono.';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String aboutVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get aboutParagraph1 => 'La información contenida en esta aplicación está sujeta a cambios sin previo aviso.';

  @override
  String get aboutParagraph2 =>
      'Esta publicación se proporciona \'tal cual\' y no incluye ninguna garantía, expresa o implícita, o garantía de comerciabilidad, idoneidad para el propósito o ausencia de infracción. GELFENSTEIN FARM™ no es responsable por errores u omisiones de naturaleza técnica o editorial que pueda contener esta publicación, ni por daños directos, consecuentes, incidentales o de cualquier otro tipo que puedan resultar del suministro o uso de esta publicación, incluso cuando GELFENSTEIN FARM™ haya sido previamente advertido de la posibilidad de tales daños.';

  @override
  String get aboutParagraph3 =>
      'Esta publicación contiene información protegida por derechos de autor. Con la excepción de una copia para distribución interna, no se permite la fotocopia o reproducción de ninguna parte de esta publicación en ningún formato, sin la autorización previa por escrito de GELFENSTEIN FARM™.';

  @override
  String get aboutParagraph4 =>
      'La garantía exclusiva de los productos GELFENSTEIN FARM™, cuando exista, se describe en la documentación que acompaña a cada producto. GELFENSTEIN FARM™ no ofrece garantía para productos distintos de los suyos. Los nombres de productos mencionados aquí pueden ser marcas comerciales o marcas comerciales registradas de sus respectivos fabricantes.';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String aboutCopyright(String year) {
    return '© $year Gelfenstein Farm';
  }

  @override
  String get devicesRelease => 'Liberar';

  @override
  String devicesReleaseTitle(String device) {
    return 'Liberar $device';
  }

  @override
  String get devicesReleaseHint =>
      'Ese aparato pierde la sesión y deja de recibir avisos. Escribe tu clave para confirmar.';

  @override
  String get devicesReleased => 'Aparato liberado.';

  @override
  String get loginsHint => 'Los del último mes.';

  @override
  String get moreSectionChronometer => 'Cronómetro';

  @override
  String get moreChronometer => 'Preferencias del cronómetro';

  @override
  String get moreChronometerHint => 'Superficie, colores, sonidos y botones';

  @override
  String get moreSupport => 'Soporte y sugerencias';

  @override
  String get helpMore =>
      'Aquí están tu perfil, tu clave, tus aparatos, las preferencias del cronómetro, la apariencia, el idioma y la información de la app. Abajo, cerrar sesión y borrar la cuenta.';

  @override
  String get profileEmailReadOnly =>
      'El correo es con lo que entras y no se cambia aquí. Si lo necesitas, escríbenos desde «Soporte y sugerencias».';

  @override
  String get deleteAccountHint =>
      'Se borran tu perfil, tus caballos que nadie más usa, tus trabajos y tus aparatos. Lo que compartiste con otros se queda para ellos. No se puede deshacer.';

  @override
  String get signOutPendingTitle => 'Hay cambios sin subir';

  @override
  String get signOutPendingBody =>
      'Tus preferencias del cronómetro aún no llegan a tu cuenta porque no hay conexión. Se quedan en este teléfono y suben cuando vuelvas a entrar con esta cuenta. Si entra otra cuenta, se usarán las de esa cuenta.';

  @override
  String get errorStorageUnavailable => 'Todavía no se pueden subir fotos. Prueba más adelante.';

  @override
  String get aboutWhat =>
      'Equitime Cronómetro registra los trabajos de tus caballos: tiempos por lapso, velocidad, recorrido, clima, notas, fotos y videos, y los comparte con tu equipo.';

  @override
  String get permNotifications => 'Notificaciones';

  @override
  String get permNotificationsWhy => 'Trabajos agendados y compartidos';

  @override
  String get permCamera => 'Cámara';

  @override
  String get permCameraWhy => 'Tu foto y las fotos y videos del trabajo';

  @override
  String get permMicrophone => 'Micrófono';

  @override
  String get permMicrophoneWhy => 'Notas de voz y el sonido de los videos';

  @override
  String get permPhotos => 'Fotos';

  @override
  String get permPhotosWhy => 'Elegir fotos y guardar videos';

  @override
  String get permLocation => 'Ubicación';

  @override
  String get permLocationWhy => 'El clima del trabajo';

  @override
  String get permAlarms => 'Alarmas y recordatorios';

  @override
  String get permAlarmsWhy => 'Los avisos de los trabajos agendados';

  @override
  String get supportTitle => 'Soporte';

  @override
  String get supportSubtitle => 'Cuéntanos qué pasó o qué te gustaría ver';

  @override
  String get supportHint => 'Escribe tu mensaje (10 a 1000 caracteres)';

  @override
  String get supportTooShort => 'Escribe al menos 10 caracteres.';

  @override
  String supportReplyTo(String email) {
    return 'Te respondemos a $email.';
  }

  @override
  String supportSent(String number) {
    return 'Mensaje enviado. Te llegó una copia al correo con la solicitud n.º $number.';
  }

  @override
  String get supportSend => 'Enviar';

  @override
  String get prefSubtitle => 'Se guardan en este teléfono y en tu cuenta';

  @override
  String get prefPending => 'Guardadas en este teléfono. Suben a tu cuenta cuando vuelva la conexión.';

  @override
  String get prefSaved => 'Preferencias guardadas.';

  @override
  String get prefSurface => 'Superficie';

  @override
  String get surfaceDirt => 'Arena';

  @override
  String get surfaceTurf => 'Grama';

  @override
  String get surfaceArtificial => 'Sintética';

  @override
  String get prefUnassignedCoat => 'Caballo sin asignar';

  @override
  String get coatUnassigned => 'Sin asignar';

  @override
  String get coatBlack => 'Negro';

  @override
  String get coatChestnut => 'Alazán';

  @override
  String get coatBrown => 'Castaño';

  @override
  String get coatGrey => 'Tordillo';

  @override
  String get coatWhite => 'Blanco';

  @override
  String get prefColors => 'Colores';

  @override
  String get prefColorHint => 'Toca un color para usarlo.';

  @override
  String get prefWorkoutColor => 'Recorrido del trabajo';

  @override
  String get prefLapColor => 'Lapso';

  @override
  String get prefPartialColor => 'Tiempo parcial';

  @override
  String get prefTotalColor => 'Tiempo total';

  @override
  String get prefSpeedColor => 'Velocidad';

  @override
  String get prefSounds => 'Sonidos y controles';

  @override
  String get prefFirstCall => 'Primera llamada';

  @override
  String get prefPaddock => 'Desfile';

  @override
  String get prefHorseRunning => 'Caballo corriendo';

  @override
  String get prefSaveOnStop => 'Guardar el trabajo al detener';

  @override
  String get prefVolumeButtons => 'Usar los botones de volumen';

  @override
  String get prefVolumeButtonsHint => 'Arriba: inicia o marca lapso. Abajo: detiene o guarda.';
}
