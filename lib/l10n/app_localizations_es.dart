// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'EQUITIME CHRONOMETER';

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
  String get stateActionOfflineBody => 'Revisa tu internet y vuelve a intentar.';

  @override
  String get stateActionServerDownBody => 'Intenta en unos minutos.';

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
  String get tagline => 'Bienvenido a Equitime Chronometer';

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
  String helpCount(int index, int total) {
    return 'Ayuda · $index de $total';
  }

  @override
  String get helpLoading => 'Buscando las ayudas…';

  @override
  String get helpPrevious => 'Anterior';

  @override
  String get helpNext => 'Siguiente';

  @override
  String get helpAll => 'Todas';

  @override
  String get helpIndexTitle => 'Todas las ayudas';

  @override
  String get helpIndexHint => 'Toca una para verla';

  @override
  String get helpWatching => 'viendo';

  @override
  String get helpReplay => 'Ver otra vez';

  @override
  String get helpNeedsInternet =>
      'El video necesita internet. Cuando vuelva la señal, toca «Reintentar». La lista de ayudas sí está en el teléfono.';

  @override
  String get helpListFailed => 'No se pudieron traer las ayudas. Revisa la señal y toca «Reintentar».';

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
  String get updateBody => 'Esta versión de Equitime Chronometer ya no funciona. Actualízala para seguir.';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get kickedTitle => 'Sesión cerrada desde otro teléfono';

  @override
  String get kickedBody =>
      'Tu cuenta entró en otro teléfono y esta sesión se cerró. Lo guardado aquí no se pierde. Inicia sesión de nuevo para seguir.';

  @override
  String get accountDeletedTitle => 'Tu cuenta se borró';

  @override
  String get accountDeletedBody => 'Esta cuenta ya no existe. Sus datos también se quitaron de este teléfono.';

  @override
  String get accountDeletedAction => 'Entendido';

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
  String get horsePhoto => 'Foto del caballo';

  @override
  String get horsePhotoHint => 'Se ve en su ficha, en la lista y al compartirlo.';

  @override
  String get horsePhotoAdd => 'Agregar foto';

  @override
  String get horsePhotoChange => 'Cambiar la foto';

  @override
  String get photoSaved => 'Foto guardada. Sube sola.';

  @override
  String get photoRemoved => 'Foto quitada.';

  @override
  String get photoUploading => 'Subiendo…';

  @override
  String get photoNotUploaded => 'Sin subir · sube sola con señal';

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
  String get profileEmailReadOnly =>
      'El correo es con lo que entras y no se cambia aquí. Si lo necesitas, escríbenos desde «Soporte y sugerencias».';

  @override
  String get deleteAccountHint =>
      'Se borran tu perfil, tus caballos que nadie más usa, tus trabajos y tus aparatos. Lo que compartiste con otros se queda para ellos. También se borra la copia de este teléfono, con lo que falte por subir. No se puede deshacer.';

  @override
  String get signOutPendingTitle => 'Hay cambios sin subir';

  @override
  String get signOutPendingBody =>
      'Tienes cambios que aún no llegan a tu cuenta porque no hay conexión: preferencias del cronómetro o caballos. Se quedan en este teléfono y suben cuando vuelvas a entrar con esta cuenta. Si entra otra cuenta, las preferencias serán las de esa cuenta, y tus caballos sin subir se guardan aparte, sin mezclarse.';

  @override
  String get errorStorageUnavailable => 'Todavía no se pueden subir fotos. Prueba más adelante.';

  @override
  String get aboutWhat =>
      'Equitime Chronometer registra los trabajos de tus caballos: tiempos por lapso, velocidad, recorrido, clima, notas, fotos y videos, y los comparte con tu equipo.';

  @override
  String get permNotifications => 'Notificaciones';

  @override
  String get permNotificationsWhy => 'Los recordatorios y los avisos de tus caballos';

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

  @override
  String get horsesSearchHint => 'Nombre, registro, padre, madre';

  @override
  String get horsesSort => 'Ordenar';

  @override
  String horsesSortedBy(String sort) {
    return 'Orden: $sort';
  }

  @override
  String get horseSortName => 'Nombre';

  @override
  String get horseSortNameHint => 'De la A a la Z';

  @override
  String get horseSortRegistered => 'Fecha de registro';

  @override
  String get horseSortRegisteredHint => 'Los más recientes primero';

  @override
  String get horseSortBirth => 'Fecha de nacimiento';

  @override
  String get horseSortBirthHint => 'Los más jóvenes primero; sin fecha, al final';

  @override
  String get horsesAdd => 'Agregar';

  @override
  String horsesFilterAll(int count) {
    return 'Todos $count';
  }

  @override
  String horsesFilterFavorites(int count) {
    return 'Favoritos $count';
  }

  @override
  String horsesFilterNew(int count) {
    return 'Nuevos $count';
  }

  @override
  String horsesPendingChip(int count) {
    return '$count por subir';
  }

  @override
  String get horsesOfflineNote => 'Sin conexión. Tus cambios se guardan en el teléfono.';

  @override
  String get horsesEmptyTitle => 'Todavía no tienes caballos';

  @override
  String get horsesEmptyBody => 'Agrega el primero, o pide a su dueño que te comparta el enlace.';

  @override
  String get horsesAddFirst => 'Agregar caballo';

  @override
  String horsesNoResults(String query) {
    return 'Ningún caballo coincide con «$query».';
  }

  @override
  String get horsesNoFavorites => 'Todavía no tienes favoritos. Toca la estrella de un caballo.';

  @override
  String get horsesNoNew => 'No hay caballos nuevos.';

  @override
  String get horsesLoading => 'Cargando tus caballos…';

  @override
  String get genderUnassigned => 'Sin asignar';

  @override
  String get genderStallion => 'Semental';

  @override
  String get genderMare => 'Yegua';

  @override
  String get genderGelding => 'Castrado';

  @override
  String get genderColt => 'Potro';

  @override
  String get genderFilly => 'Potranca';

  @override
  String get accessOwner => 'Owner';

  @override
  String get accessTrainer => 'Trainer';

  @override
  String get accessGuest => 'Guest';

  @override
  String get accessBlocked => 'Bloqueado';

  @override
  String get accessOwnerHint => 'Hace todo: entrena, edita, comparte y maneja usuarios.';

  @override
  String get accessTrainerHint => 'Entrena y edita los datos.';

  @override
  String get accessGuestHint => 'Solo ve la ficha y los trabajos desde que se lo compartieron.';

  @override
  String get accessBlockedHint => 'No ve el caballo; solo puede quitarlo de su lista.';

  @override
  String horseAge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
      zero: 'Menos de 1 año',
    );
    return '$_temp0';
  }

  @override
  String horsePedigree(String sire, String dame) {
    return 'Hijo de $sire y $dame';
  }

  @override
  String horsePedigreeSire(String sire) {
    return 'Hijo de $sire';
  }

  @override
  String horsePedigreeDame(String dame) {
    return 'De la madre $dame';
  }

  @override
  String get horseUnnamed => 'Sin nombre';

  @override
  String get horseNewBadge => 'NUEVO';

  @override
  String get horsePendingBadge => 'Por subir';

  @override
  String horseGuestSince(String date) {
    return 'Ves sus trabajos desde el $date, cuando te lo compartieron';
  }

  @override
  String horseBlockedSince(String date) {
    return 'Bloqueado desde $date';
  }

  @override
  String get horseTrain => 'Entrenar';

  @override
  String get horseTrainHint => 'Un toque: sus trabajos, o entrenar si no tiene. Dos toques: entrenar.';

  @override
  String get horseEdit => 'Editar';

  @override
  String get horseTrends => 'Tendencias';

  @override
  String get horseWorkouts => 'Trabajos';

  @override
  String get horseUsers => 'Usuarios';

  @override
  String get horseShare => 'Compartir';

  @override
  String get horseMoreActions => 'Más acciones';

  @override
  String get horseSchedule => 'Agendar';

  @override
  String get horseComingWithCalendar => 'Llega con el calendario';

  @override
  String get horseRemove => 'Quitar de mi lista';

  @override
  String get horseRemoveHint => 'Los demás lo siguen teniendo';

  @override
  String get horseDeleteAll => 'Borrar para todos';

  @override
  String get horseDeleteAllHint => 'Solo el Owner';

  @override
  String get horseFavoriteAdd => 'Marcar como favorito';

  @override
  String get horseFavoriteRemove => 'Quitar de favoritos';

  @override
  String get horseFavoriteAdded => 'Agregado a favoritos.';

  @override
  String get horseFavoriteRemoved => 'Quitado de favoritos.';

  @override
  String horseRemoveTitle(String name) {
    return '¿Quitar $name de tu lista?';
  }

  @override
  String get horseRemoveMessage => 'Los demás lo siguen teniendo. Si te lo vuelven a compartir, vuelve a tu lista.';

  @override
  String get horseRemoveConfirm => 'Quitar';

  @override
  String horseRemoved(String name) {
    return '$name salió de tu lista';
  }

  @override
  String get horseLastOwner => 'Eres el último Owner: bórralo para todos o da Owner a otro en Usuarios.';

  @override
  String get horseTabData => 'Datos';

  @override
  String get horseFieldGender => 'Sexo';

  @override
  String get horseFieldBirth => 'Nacimiento';

  @override
  String get horseFieldCoat => 'Pelaje';

  @override
  String get horseFieldRegistration => 'Registro';

  @override
  String get horseFieldSire => 'Padre';

  @override
  String get horseFieldDame => 'Madre';

  @override
  String get horseFieldBreed => 'Raza';

  @override
  String get horseFieldWeightHeight => 'Peso · Alzada';

  @override
  String horseWeightValue(String kg) {
    return '$kg kg';
  }

  @override
  String horseHeightValue(String hands) {
    return '$hands manos';
  }

  @override
  String horseBirthValue(String date, String age) {
    return '$date ($age)';
  }

  @override
  String horseGuestNotice(String date) {
    return 'Ves los trabajos desde el $date, cuando te lo compartieron. Los anteriores no se muestran.';
  }

  @override
  String get horseGone => 'Este caballo ya no está en tu lista.';

  @override
  String get horseDetailTitle => 'Caballo';

  @override
  String get horseNewTitle => 'Nuevo caballo';

  @override
  String get horseEditTitle => 'Editar caballo';

  @override
  String get horseFormSubtitle => 'Los datos de tu caballo';

  @override
  String get horseName => 'Nombre *';

  @override
  String get horseNameRequired => 'Escribe el nombre, con al menos 2 letras.';

  @override
  String get horseNameTaken => 'Ya tienes un caballo con ese nombre. Puedes guardarlo igual.';

  @override
  String get horseGender => 'Sexo *';

  @override
  String get horseCoat => 'Pelaje *';

  @override
  String get horseCoatHint => 'Colorea las iniciales cuando no hay foto';

  @override
  String get horseBirth => 'Nacimiento';

  @override
  String get horseOptional => 'Opcional';

  @override
  String get horseRegistration => 'Registro';

  @override
  String get horseSire => 'Padre';

  @override
  String get horseDame => 'Madre';

  @override
  String get horseMoreData => 'Más datos: peso y alzada';

  @override
  String get horseWeight => 'Peso (kg)';

  @override
  String get horseHeight => 'Alzada (manos)';

  @override
  String get horseWeightInvalid => 'Escribe un peso entre 0 y 9999,99.';

  @override
  String get horseHeightInvalid => 'Escribe una alzada entre 0 y 99,99.';

  @override
  String get horseSave => 'Guardar';

  @override
  String get horseSaved => 'Cambios guardados.';

  @override
  String horseCreated(String name) {
    return '$name está en tu lista.';
  }

  @override
  String get horsePickDate => 'Elegir';

  @override
  String get horseClearDate => 'Sin fecha';

  @override
  String get horseUsersTitle => 'Usuarios';

  @override
  String get horseUsersYou => 'Tú';

  @override
  String horseUsersSince(String date) {
    return 'Desde $date';
  }

  @override
  String horseUsersAccessTitle(String name) {
    return 'Acceso de $name';
  }

  @override
  String get horseUsersAccessHint => 'Nunca queda sin Owner: el servidor lo cuida.';

  @override
  String get horseUsersRemove => 'Quitar acceso';

  @override
  String horseUsersRemoveTitle(String horse, String name) {
    return '¿Quitarle $horse a $name?';
  }

  @override
  String get horseUsersRemoveMessage => 'Deja de verlo en su lista. Se lo puedes volver a compartir.';

  @override
  String get horseUsersChanged => 'Acceso cambiado';

  @override
  String get horseUsersRemoved => 'Acceso quitado';

  @override
  String get horseUsersEmpty => 'Sin usuarios.';

  @override
  String horseShareTitle(String name) {
    return 'Compartir $name';
  }

  @override
  String get horseShareMessage => 'Quien abra el enlace lo verá en su lista, después de aceptar';

  @override
  String get horseShareLevels => 'Guest solo ve. Trainer entrena y edita los datos. Owner hace todo.';

  @override
  String get horseShareCreate => 'Generar enlace';

  @override
  String horseShareExpires(String date) {
    return 'Vence el $date. Sirve para varias personas hasta entonces.';
  }

  @override
  String get horseShareCopy => 'Copiar';

  @override
  String get horseShareSend => 'Compartir';

  @override
  String get horseShareCopied => 'Enlace copiado';

  @override
  String horseShareText(String name, String level, String url) {
    return '$name en EQUITIME CHRONOMETER ($level): $url';
  }

  @override
  String get shareReceiveTitle => 'Te compartieron un caballo';

  @override
  String shareReceiveFrom(String name) {
    return 'De $name';
  }

  @override
  String shareReceiveAs(String level) {
    return 'Como $level';
  }

  @override
  String get shareReceiveAccept => 'Aceptar';

  @override
  String get shareReceiveLater => 'Ahora no';

  @override
  String get linkSignInToReceive => 'Te compartieron un caballo. Entra con tu cuenta y lo verás para aceptarlo.';

  @override
  String shareAccepted(String name) {
    return '$name está en tu lista';
  }

  @override
  String shareUpgraded(String level, String name) {
    return 'Ahora eres $level de $name';
  }

  @override
  String shareSame(String name) {
    return 'Ya tenías $name con ese acceso o uno mayor: no cambia nada.';
  }

  @override
  String shareUpgradeNotice(String name, String current, String level) {
    return 'Ya tienes a $name como $current. Al aceptar, pasas a $level.';
  }

  @override
  String shareSameNotice(String name, String current) {
    return 'Ya tienes a $name como $current: este enlace no cambia nada.';
  }

  @override
  String get shareViewHorse => 'Ver caballo';

  @override
  String get shareBlocked => 'Estás bloqueado en este caballo: el enlace no cambia eso.';

  @override
  String get shareExpired => 'El enlace venció. Pide uno nuevo a su dueño.';

  @override
  String get shareNotFound => 'El enlace no existe o ya no sirve.';

  @override
  String horseDeleteTitle(String name) {
    return '¿Borrar $name para todos?';
  }

  @override
  String horseDeleteImpact(int users, int workouts) {
    String _temp0 = intl.Intl.pluralLogic(users, locale: localeName, other: '$users usuarios', one: '1 usuario');
    String _temp1 = intl.Intl.pluralLogic(
      workouts,
      locale: localeName,
      other: '$workouts trabajos',
      one: '1 trabajo',
      zero: 'ningún trabajo',
    );
    return 'Lo pierden $_temp0, con $_temp1. No se puede deshacer.';
  }

  @override
  String get horseDeleteHint => 'Si solo quieres dejar de verlo, usa «Quitar de mi lista».';

  @override
  String get horseDeleteConfirm => 'Borrar';

  @override
  String horseDeleted(String name) {
    return '$name se borró para todos';
  }

  @override
  String get pendingTitle => 'Por subir';

  @override
  String get pendingSubtitle => 'Se sube solo cuando vuelve la señal';

  @override
  String get pendingEmpty => 'Todo está subido.';

  @override
  String get pendingRetry => 'Reintentar ahora';

  @override
  String get pendingRetried => 'Se intenta de nuevo';

  @override
  String get pendingDiscard => 'Descartar';

  @override
  String get pendingDiscardTitle => '¿Descartar este cambio?';

  @override
  String get pendingDiscardMessage => 'Se pierde lo que cambiaste en este teléfono y vuelve la copia de la nube.';

  @override
  String get pendingDiscarded => 'Cambio descartado';

  @override
  String get pendingNewHorse => 'Nuevo caballo';

  @override
  String get pendingEdit => 'Edición';

  @override
  String get pendingMark => 'Favorito o nuevo';

  @override
  String get pendingRemove => 'Quitar de mi lista';

  @override
  String get pendingNewWorkout => 'Nuevo trabajo';

  @override
  String get pendingWorkoutEdit => 'Edición del trabajo';

  @override
  String get pendingWorkoutDelete => 'Borrar el trabajo';

  @override
  String get pendingComment => 'Comentario';

  @override
  String get workoutNoHorse => 'Sin caballo';

  @override
  String get pendingWaiting => 'Esperando red';

  @override
  String get syncReasonForbidden => 'El dueño te quitó el permiso para editarlo.';

  @override
  String get syncReasonBlocked => 'Te bloquearon en este caballo.';

  @override
  String get syncReasonNotFound => 'El caballo ya no existe o ya no tienes acceso.';

  @override
  String get syncReasonLastOwner => 'Eres el último Owner: bórralo para todos o da Owner a otro.';

  @override
  String get syncReasonAccessRemoved => 'Te quitaron este caballo; el cambio no se subió.';

  @override
  String get syncReasonHorseDeleted => 'Lo borraron para todos; el cambio no se subió.';

  @override
  String get syncReasonInvalid => 'El servidor no aceptó los datos. Revísalos.';

  @override
  String get syncReasonWorkoutDeleted => 'Lo borraron para todos; el cambio no se subió.';

  @override
  String get syncReasonWorkoutNotFound => 'El trabajo ya no existe o ya no lo ves.';

  @override
  String get syncReasonHorseLocked => 'El trabajo ya tiene caballo.';

  @override
  String get syncReasonLapsLocked => 'Los lapsos ya no se pueden cambiar.';

  @override
  String syncReasonOther(String code) {
    return 'El servidor no lo aceptó ($code).';
  }

  @override
  String get chronoTrackGateA => 'Gate A';

  @override
  String get chronoTrackGateB => 'Gate B';

  @override
  String get chronoStartLabel => 'Salida';

  @override
  String get chronoStartHint => 'Toca la pista para moverla';

  @override
  String get chronoGestureStart => 'Comenzar';

  @override
  String get chronoGestureLap => 'Lapso';

  @override
  String get chronoGestureStop => 'Detener';

  @override
  String get chronoGestureSave => 'Guardar';

  @override
  String get chronoGestureTap => 'toca la pantalla';

  @override
  String get chronoGestureSwipeUp => 'desliza arriba';

  @override
  String get chronoGestureSwipeDown => 'desliza abajo';

  @override
  String get chronoGestureVolumeUp => 'o sube el volumen';

  @override
  String get chronoGestureVolumeDown => 'o baja el volumen';

  @override
  String chronoLapsToWire(int laps) {
    String _temp0 = intl.Intl.pluralLogic(
      laps,
      locale: localeName,
      other: '$laps lapsos hasta la raya',
      one: '1 lapso hasta la raya',
      zero: 'en la raya',
    );
    return '$_temp0';
  }

  @override
  String chronoLapsMax(int laps) {
    return 'hasta $laps lapsos';
  }

  @override
  String chronoLapOf(int lap, int max) {
    return 'Lapso $lap de $max';
  }

  @override
  String chronoStoppedAt(String time) {
    return 'Detenido en $time';
  }

  @override
  String get chronoStopped => 'Detenido';

  @override
  String get chronoFinished => 'Terminado';

  @override
  String get chronoTraceLabel => 'Trazado';

  @override
  String get chronoPickColorTitle => 'El color del trazado';

  @override
  String get chronoPickSurfaceTitle => 'La superficie';

  @override
  String get chronoHorsesTitle => 'Caballos del trabajo';

  @override
  String chronoHorsesHint(int max) {
    return 'Hasta $max · un trabajo por caballo';
  }

  @override
  String get chronoNoHorseHint => 'Solo lo ves tú; se le asigna después';

  @override
  String chronoHorsesDone(int count) {
    return 'Listo · $count';
  }

  @override
  String chronoHorsesMax(int max) {
    return 'Máximo $max caballos por trabajo';
  }

  @override
  String get chronoDistanceTitle => '¿Qué distancia hizo?';

  @override
  String chronoDistanceHint(int laps, int expected) {
    String _temp0 = intl.Intl.pluralLogic(laps, locale: localeName, other: '$laps lapsos', one: '1 lapso');
    return 'Tomaste $_temp0; la salida pide $expected.';
  }

  @override
  String chronoDistanceOption(int furlongs) {
    String _temp0 = intl.Intl.pluralLogic(furlongs, locale: localeName, other: '$furlongs furlongs', one: '1 furlong');
    return '$_temp0';
  }

  @override
  String get chronoDistanceStart => 'la de la salida';

  @override
  String get chronoDistancePerLap => 'un furlong por lapso';

  @override
  String chronoWorkoutSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos guardados',
      one: 'Trabajo guardado',
    );
    return '$_temp0';
  }

  @override
  String get chronoView => 'Ver';

  @override
  String legacyRecovered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recuperamos $count trabajos de este teléfono',
      one: 'Recuperamos 1 trabajo de este teléfono',
    );
    return '$_temp0';
  }

  @override
  String get chronoExitTitle => '¿Guardar el trabajo?';

  @override
  String get chronoExitBody => 'Si sales sin guardar, estos tiempos se pierden.';

  @override
  String get chronoExitSave => 'Guardar y salir';

  @override
  String get chronoExitDiscard => 'Salir sin guardar';

  @override
  String chronoLapsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lapsos', one: '1 lapso');
    return '$_temp0';
  }

  @override
  String get chronoResumeTitle => 'Quedó un trabajo corriendo';

  @override
  String chronoResumeStartedAt(String time) {
    return 'arrancó a las $time';
  }

  @override
  String get chronoResumeBody => 'La app se cerró mientras cronometrabas. Los lapsos que marcaste están a salvo.';

  @override
  String get chronoResumeLate =>
      'Pasaron más de 10 minutos: ya no se puede retomar, pero puedes guardar lo que marcaste.';

  @override
  String get chronoResume => 'Retomar';

  @override
  String chronoResumeSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar los $count lapsos',
      one: 'Guardar el lapso',
    );
    return '$_temp0';
  }

  @override
  String get chronoResumeDiscard => 'Descartar';

  @override
  String get chronoResumeDiscarded => 'Trabajo descartado';

  @override
  String get chronoStartAtWire => 'En la raya';

  @override
  String get chronoTrackWire => 'Raya';

  @override
  String chronoWeatherCondition(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'thunderstorm': 'tormenta eléctrica',
      'drizzle': 'llovizna',
      'lightRain': 'lluvia ligera',
      'sleet': 'aguanieve',
      'rain': 'lluvia',
      'snow': 'nieve',
      'mist': 'neblina',
      'fog': 'niebla',
      'windy': 'ventoso',
      'clear': 'despejado',
      'partlyCloudy': 'parcialmente nublado',
      'cloudy': 'nublado',
      'overcast': 'cubierto',
      'other': 'sin dato',
    });
    return '$_temp0';
  }

  @override
  String chronoWindDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'N': 'N',
      'NE': 'NE',
      'E': 'E',
      'SE': 'SE',
      'S': 'S',
      'SW': 'SO',
      'W': 'O',
      'NW': 'NO',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get workoutsTitle => 'Trabajos';

  @override
  String get workoutsFilters => 'Filtros';

  @override
  String get workoutsHelp => 'Ayuda de Trabajos';

  @override
  String get workoutsEmpty => 'Todavía no hay trabajos';

  @override
  String get workoutsEmptyBody => 'Los trabajos que cronometres aparecen aquí, del más nuevo al más viejo.';

  @override
  String get workoutsEmptyFiltered => 'Ningún trabajo con estos filtros';

  @override
  String get workoutsClearFilters => 'Limpiar filtros';

  @override
  String get workoutTabWork => 'Trabajo';

  @override
  String workoutTabGallery(int count) {
    return 'Galería · $count';
  }

  @override
  String get workoutTabData => 'Datos';

  @override
  String get galleryOpenFailed => 'No se pudo abrir el archivo.';

  @override
  String workoutDistanceValue(String start) {
    return 'Distancia $start';
  }

  @override
  String workoutLapsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lapsos', one: '1 lapso');
    return '$_temp0';
  }

  @override
  String get workoutNoLaps => 'Este trabajo no tiene lapsos.';

  @override
  String get lapsHeaderLap => 'Lapso';

  @override
  String get lapsHeaderPartial => 'Parcial';

  @override
  String get lapsHeaderTotal => 'Total';

  @override
  String get lapsHeaderMph => 'mph';

  @override
  String get pagerPrevious => 'Anterior';

  @override
  String get pagerNext => 'Siguiente';

  @override
  String pagerCount(int index, int total) {
    return '$index de $total';
  }

  @override
  String get workoutToday => 'Hoy';

  @override
  String get workoutYesterday => 'Ayer';

  @override
  String workoutDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get workoutShare => 'Compartir el trabajo';

  @override
  String get workoutAssign => 'Asignar';

  @override
  String workoutOpenHorse(String name) {
    return 'Abrir la ficha de $name';
  }

  @override
  String get workoutFavorite => 'Favorito';

  @override
  String get workoutPendingBadge => 'Por subir';

  @override
  String workoutSession(int count) {
    return 'Sesión · $count caballos';
  }

  @override
  String workoutSessionTitle(int count) {
    return 'Sesión compartida ($count)';
  }

  @override
  String workoutSessionBody(String date) {
    return 'Cronometrados juntos · $date';
  }

  @override
  String workoutBlockedSince(String date) {
    return 'Bloqueado desde el $date: ves los trabajos hasta esa fecha, sin cambios.';
  }

  @override
  String get galleryAdd => 'Agregar';

  @override
  String get galleryAddTitle => 'Agregar a la galería';

  @override
  String get galleryAddHint => 'Se guarda primero en el teléfono y sube solo.';

  @override
  String get galleryTakePhoto => 'Tomar foto';

  @override
  String get galleryRecordVideo => 'Grabar video';

  @override
  String get galleryFromPhone => 'Elegir del teléfono';

  @override
  String get galleryWhoSees => '¿QUIÉN LO VE?';

  @override
  String get galleryAudienceHint =>
      'Equipo: quienes tienen acceso al caballo. Público: además, quien reciba el enlace del trabajo.';

  @override
  String galleryAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos agregados. Suben solos.',
      one: 'Archivo agregado. Sube solo.',
    );
    return '$_temp0';
  }

  @override
  String galleryRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no se agregaron: no son fotos ni videos, o pasan del tope (fotos 25 MB, videos 500 MB).',
      one: 'Un archivo no se agregó: no es foto ni video, o pasa del tope (fotos 25 MB, videos 500 MB).',
    );
    return '$_temp0';
  }

  @override
  String get galleryDeleteTitle => '¿Quitar este archivo?';

  @override
  String get galleryDeleteBody => 'Se quita de la galería del trabajo para todos.';

  @override
  String get galleryDelete => 'Quitar';

  @override
  String get galleryRemoved => 'Archivo quitado.';

  @override
  String get galleryUploading => 'Subiendo';

  @override
  String get galleryNotUploaded => 'Sin subir';

  @override
  String get galleryNotUploadedHint => 'sube solo con señal';

  @override
  String galleryWaitWifi(String size) {
    return '$size · espera el Wi-Fi';
  }

  @override
  String get galleryUploadNow => 'Subir ahora';

  @override
  String galleryQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos por subir',
      one: '1 archivo por subir',
    );
    return '$_temp0';
  }

  @override
  String galleryQueueWifi(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperan el Wi-Fi',
      one: '1 espera el Wi-Fi',
    );
    return '$_temp0';
  }

  @override
  String get galleryGrid => 'Cuadrícula';

  @override
  String get galleryList => 'Lista';

  @override
  String galleryAll(int count) {
    return 'Todo $count';
  }

  @override
  String galleryPhotos(int count) {
    return 'Fotos $count';
  }

  @override
  String galleryVideos(int count) {
    return 'Videos $count';
  }

  @override
  String galleryAudios(int count) {
    return 'Audios $count';
  }

  @override
  String get galleryEmpty => 'Este trabajo no tiene archivos.';

  @override
  String get galleryAudioDuring => 'Durante el trabajo';

  @override
  String get galleryAudioAfter => 'Después del trabajo';

  @override
  String galleryVoiceNote(int index) {
    return 'Nota $index';
  }

  @override
  String get galleryOpen => 'Abrir el archivo';

  @override
  String get audiencePublic => 'Público';

  @override
  String get audienceTeam => 'Equipo';

  @override
  String get audiencePrivate => 'Privado';

  @override
  String get weatherTitle => 'Clima al tomarlo';

  @override
  String get weatherNone => 'Este trabajo no tiene datos del clima.';

  @override
  String get weatherTemperature => 'Temperatura';

  @override
  String get weatherHumidity => 'Humedad';

  @override
  String get weatherWind => 'Viento';

  @override
  String get weatherTime => 'Hora';

  @override
  String get workoutFieldDistance => 'Distancia';

  @override
  String get workoutFieldSurface => 'Superficie';

  @override
  String get workoutFieldCondition => 'Condición';

  @override
  String get workoutFieldType => 'Tipo';

  @override
  String get workoutFieldColor => 'Color del trazo';

  @override
  String get workoutFieldTrainer => 'Entrenador';

  @override
  String get workoutFieldJockey => 'Jinete';

  @override
  String get workoutFieldRacecourse => 'Hipódromo';

  @override
  String get workoutColorHint => 'El color de la ruta en la pista.';

  @override
  String get workoutSaved => 'Guardado';

  @override
  String get workoutSavedPending => 'Guardado en el teléfono; se sube al volver la señal';

  @override
  String get commentsTitle => 'Comentarios';

  @override
  String get commentYours => 'Tu comentario';

  @override
  String get commentOnlyMe => 'Solo yo';

  @override
  String get commentVisible => 'Visible';

  @override
  String get commentVisibleSwitch => 'Visible para todos';

  @override
  String get commentVisibleHint => 'Apagado: solo tú lo ves';

  @override
  String get commentAdd => 'Escribir un comentario';

  @override
  String get commentField => 'Comentario';

  @override
  String get commentSave => 'Guardar';

  @override
  String get commentDelete => 'Borrar mi comentario';

  @override
  String get commentSaved => 'Comentario guardado';

  @override
  String get commentDeleted => 'Comentario borrado';

  @override
  String get workoutDelete => 'Eliminar trabajo';

  @override
  String get workoutDeleteTitle => '¿Eliminar este trabajo?';

  @override
  String get workoutDeleteMessage => 'Se borra en tus equipos y en la nube, con sus lapsos y archivos.';

  @override
  String get workoutDeleteConfirm => 'Eliminar';

  @override
  String get workoutDeleted => 'Trabajo eliminado';

  @override
  String get shareBasic => 'Información básica';

  @override
  String get shareBasicHint => 'Caballo, tiempos, lapsos y pista';

  @override
  String get shareMore => 'Más información';

  @override
  String get shareMoreHint => 'Entrenador, jinete, tipo e hipódromo';

  @override
  String sharePhotos(int count) {
    return 'Fotos públicas ($count)';
  }

  @override
  String shareVideos(int count) {
    return 'Videos públicos ($count)';
  }

  @override
  String shareAudios(int count) {
    return 'Notas de voz públicas ($count)';
  }

  @override
  String get shareNote => 'Lo de equipo y lo privado nunca va por el enlace. El enlace se reutiliza.';

  @override
  String get shareCopy => 'Copiar';

  @override
  String get shareSend => 'Enviar';

  @override
  String get shareCopied => 'Enlace copiado';

  @override
  String get shareNeedsNetwork => 'Compartir necesita conexión.';

  @override
  String shareWorkoutText(String horse, String date, String time) {
    return '$horse · $date · $time';
  }

  @override
  String get filterTitle => 'Filtrar trabajos';

  @override
  String get filterHint => 'Se combinan entre sí';

  @override
  String get filterHorse => 'Caballo';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterAllFem => 'Todas';

  @override
  String get filterPick => 'Elegir…';

  @override
  String get filterDistance => 'Distancia';

  @override
  String get filterShort => 'Corta 1-3F';

  @override
  String get filterMiddle => 'Media 4-6F';

  @override
  String get filterGates => 'Gate A/B';

  @override
  String get filterDate => 'Fecha';

  @override
  String get filterAlways => 'Siempre';

  @override
  String filterDays(int count) {
    return '$count días';
  }

  @override
  String get filterClear => 'Limpiar';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count trabajos',
      one: 'Ver 1 trabajo',
      zero: 'Ningún trabajo',
    );
    return '$_temp0';
  }

  @override
  String get assignTitle => 'Asignar caballo';

  @override
  String get assignHint => 'Tus caballos donde puedes cronometrar';

  @override
  String get assignSearch => 'Buscar caballo';

  @override
  String get assignCreate => 'Crear caballo';

  @override
  String get assignNone => 'No tienes caballos donde cronometrar.';

  @override
  String get assignDone => 'Caballo asignado';

  @override
  String get assignCreatedDone => 'Caballo creado y asignado';

  @override
  String get workoutFieldHorse => 'Caballo';

  @override
  String get assignCurrent => 'Actual';

  @override
  String get changeHorseTitle => 'Cambiar caballo';

  @override
  String changeHorseConfirmTitle(String horse) {
    return '¿Pasar el trabajo a $horse?';
  }

  @override
  String changeHorseNow(String horse) {
    return 'hoy en $horse';
  }

  @override
  String get changeHorseLosingLabel => 'Dejarán de verlo:';

  @override
  String changeHorseLosingNames(String names, String from, String to) {
    return '$names. Están en $from y no en $to.';
  }

  @override
  String changeHorseLosingCount(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usuarios de $from que no están en $to.',
      one: '1 usuario de $from que no está en $to.',
    );
    return '$_temp0';
  }

  @override
  String changeHorseLosingGeneral(String from, String to) {
    return 'los usuarios de $from que no están en $to.';
  }

  @override
  String changeHorseLosingNone(String from, String to) {
    return 'nadie: todos los de $from están en $to.';
  }

  @override
  String get changeHorseGainingLabel => 'Lo verán';

  @override
  String changeHorseGaining(String horse) {
    return 'los usuarios de $horse.';
  }

  @override
  String get changeHorseTravels => 'Sus lapsos, comentarios y archivos van con el trabajo.';

  @override
  String get changeHorseOffline => 'Sin señal: se guarda en el teléfono y sube solo.';

  @override
  String changeHorseDone(String horse) {
    return 'Caballo cambiado: $horse';
  }

  @override
  String namesAnd(String first, String last) {
    return '$first y $last';
  }

  @override
  String namesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count más', one: '1 más');
    return '$_temp0';
  }

  @override
  String get workoutsOpen => 'Trabajos';

  @override
  String get horseSeeWorkouts => 'Ver sus trabajos';

  @override
  String get videoExitFullScreen => 'Salir de pantalla completa';

  @override
  String get videoFullScreen => 'Pantalla completa';

  @override
  String get videoLoadFailed => 'No se pudo reproducir el video.';

  @override
  String get videoMute => 'Sin sonido';

  @override
  String get videoUnmute => 'Con sonido';

  @override
  String get videoPause => 'Pausa';

  @override
  String get videoPlay => 'Reproducir';

  @override
  String get videoPosition => 'Posición del video';

  @override
  String get videoRetry => 'Reintentar';

  @override
  String get videoSpeed => 'Velocidad';

  @override
  String get videoSpeedHint => 'Más lento para ver cada paso.';

  @override
  String get videoSpeedNormal => 'Normal';

  @override
  String get videoStepBack => 'Atrás un instante';

  @override
  String get videoStepForward => 'Adelante un instante';

  @override
  String get videoUnsupported => 'Este video está en un formato que el teléfono no reproduce.';

  @override
  String get checkCurrent => 'actual';

  @override
  String get docOpenInBrowser => 'Abrir en el navegador';

  @override
  String get viewerShareFailed => 'No se pudo compartir el archivo.';

  @override
  String get voicePlayFailed => 'No se pudo reproducir este audio.';

  @override
  String get galleryRecordVoice => 'Grabar nota de voz';

  @override
  String get voiceRecording => 'Grabando';

  @override
  String get voiceRecordingHint =>
      'Toca el botón o «Listo» para terminar. Si entra una llamada, se guarda lo grabado hasta ahí.';

  @override
  String get voiceStop => 'Terminar de grabar';

  @override
  String get voiceDiscard => 'Descartar';

  @override
  String get voiceDone => 'Listo';

  @override
  String voiceOfMax(String max) {
    return 'de $max';
  }

  @override
  String get voiceMicTitle => 'Falta el micrófono';

  @override
  String get voiceMicHint =>
      'Para grabar notas de voz, Equitime Chronometer necesita usar el micrófono. Puedes darle permiso en los ajustes del teléfono.';

  @override
  String get voiceOpenSettings => 'Abrir ajustes';

  @override
  String get voiceStartFailed => 'No se pudo empezar a grabar. Prueba de nuevo.';

  @override
  String get voiceLimitReached => 'La nota llegó a 10 minutos y se guardó.';

  @override
  String get voiceSaved => 'Nota de voz guardada.';

  @override
  String get voiceDiscarded => 'Nota de voz descartada.';

  @override
  String get viewerShare => 'Compartir';

  @override
  String get filterHorses => 'Caballos';

  @override
  String get filterHorsesHint => 'Marca los que quieres ver. Pasan los trabajos de cualquiera de ellos.';

  @override
  String filterHorsesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Listo ($count)', zero: 'Listo');
    return '$_temp0';
  }

  @override
  String get galleryPhoto => 'Foto';

  @override
  String get galleryVideo => 'Video';

  @override
  String get errorWorkoutNotFound =>
      'Este trabajo todavía no está en la nube, o ya no existe. Si lo acabas de hacer, espera a que suba.';

  @override
  String get errorForbidden => 'No tienes permiso para hacer esto con este trabajo.';

  @override
  String get errorAccessBlocked => 'Tu acceso a este caballo está bloqueado.';

  @override
  String get errorSessionCheck => 'No se pudo confirmar tu sesión con la nube. Intenta otra vez en un momento.';

  @override
  String get horseStatWorkouts => 'Trabajos';

  @override
  String get horseStatLast => 'Último trabajo';

  @override
  String horseStatBest(String distance) {
    return 'Mejor $distance';
  }

  @override
  String get horseStatNone => '—';

  @override
  String get horseGroupIdentity => 'Identidad';

  @override
  String get horseGroupPedigree => 'Pedigrí';

  @override
  String get horseGroupMeasures => 'Medidas';

  @override
  String get horseFieldWeight => 'Peso';

  @override
  String get horseFieldHeight => 'Alzada';

  @override
  String horseBirthAge(String date, String age) {
    return '$date · $age';
  }

  @override
  String horseWorkoutsAll(int count) {
    return 'Todos · $count';
  }

  @override
  String horseWorkoutsWithMedia(int count) {
    return 'Con archivos · $count';
  }

  @override
  String get horseWorkoutsNoMedia => 'Ningún trabajo de este caballo tiene archivos.';

  @override
  String horseScheduledTitle(String when) {
    return 'Agendado · $when';
  }

  @override
  String get horseWorkoutsEmptyTitle => 'Todavía no tiene trabajos';

  @override
  String get horseWorkoutsEmptyBody => 'Cronometra su primer trabajo y aparecerá aquí.';

  @override
  String get horseWorkoutsEmptyGuestTitle => 'Todavía no hay trabajos para ver';

  @override
  String get horseWorkoutsEmptyGuestBody => 'Aparecerán aquí cuando su Owner o su Trainer los cronometren.';

  @override
  String get horseWorkoutAdd => 'Agregar trabajo';

  @override
  String get horseWorkoutTotal => 'Total';

  @override
  String get horseWorkoutNew => 'Nuevo';

  @override
  String horseWorkoutOpen(String when) {
    return 'Abrir el trabajo del $when';
  }

  @override
  String get galleryAudio => 'Audio';

  @override
  String workoutPlaceAndHere(String place, String here) {
    return '$place, hora del lugar ($here aquí)';
  }

  @override
  String get horseSortLast => 'Último trabajo';

  @override
  String get horseSortLastHint => 'El más reciente primero; sin trabajos, al final';

  @override
  String horseCardLast(String summary) {
    return 'Último trabajo: $summary';
  }

  @override
  String get menuOpen => 'Abrir el menú';

  @override
  String get menuBrand => 'EQUITIME';

  @override
  String get menuViewProfile => 'Ver mi perfil';

  @override
  String get chronometerToolCamera => 'Cámara';

  @override
  String get chronometerToolNote => 'Nota';

  @override
  String get chronometerToolComment => 'Comentario';

  @override
  String get chronometerToolSettings => 'Ajustes';

  @override
  String get chronometerToolSoon => 'Llega con el cronómetro';

  @override
  String get menuBrandLine => 'CHRONOMETER';

  @override
  String get menuSectionTiming => 'Cronometrar';

  @override
  String get menuSectionStable => 'Tu cuadra';

  @override
  String get menuHintChronometer => 'Tomar un trabajo';

  @override
  String get menuHintWorkouts => 'Lo cronometrado, del más reciente';

  @override
  String get menuHintHorses => 'Fichas y accesos';

  @override
  String get menuHintTrends => 'Cómo van tus caballos';

  @override
  String get menuHintCalendar => 'Lo programado';

  @override
  String get menuHintMore => 'Perfil, aparatos y ajustes';

  @override
  String get chronoWeatherLoading => 'Buscando el clima…';

  @override
  String chronoWeatherLine(String temperature, String condition, String wind, String direction, String humidity) {
    return '$temperature °F · $condition · viento $wind mph $direction · humedad $humidity %';
  }

  @override
  String get chronoWeatherDenied => 'Sin clima: falta el permiso de ubicación. Toca para darlo.';

  @override
  String get chronoWeatherServiceOff => 'Sin clima: la ubicación del teléfono está apagada. Toca para encenderla.';

  @override
  String get chronoWeatherOffline => 'Sin red: el clima se toma al volver la señal.';

  @override
  String get chronoWeatherUnavailable => 'Clima no disponible por ahora.';

  @override
  String get locationAskTitle => 'El clima de cada trabajo';

  @override
  String get locationAskSubtitle => 'Con tu ubicación aproximada';

  @override
  String get locationAskBody =>
      'Para guardar con cada trabajo la temperatura, el viento y la humedad de la pista, la app necesita saber más o menos dónde estás (en un radio de 1 km). Tu ubicación no se guarda: solo el clima.';

  @override
  String get locationAskAllow => 'Permitir ubicación';

  @override
  String get locationAskLater => 'Ahora no';

  @override
  String get permGranted => 'Permitido';

  @override
  String get permDenied => 'Negado';

  @override
  String get chronoNoteStop => 'Detener nota';

  @override
  String chronoNoteRecording(String time) {
    return 'Grabando nota · $time';
  }

  @override
  String get chronoNoteKept => 'Nota lista: se guarda con el trabajo.';

  @override
  String get chronoNoteDiscarded => 'Nota descartada.';

  @override
  String get chronoNoteMicMissing => 'Falta el permiso del micrófono.';

  @override
  String chronoCommentWith(String horses) {
    return '$horses · se guarda con el trabajo';
  }

  @override
  String get chronoCommentSave => 'Guardar comentario';

  @override
  String get chronoCommentRemove => 'Quitar comentario';

  @override
  String get chronoCommentKept => 'Comentario listo: se guarda con el trabajo.';

  @override
  String get chronoCommentRemoved => 'Comentario quitado.';

  @override
  String chronoNotesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count notas', one: '1 nota');
    return '$_temp0';
  }

  @override
  String get chronoWithComment => 'con comentario';

  @override
  String chronoMediaN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos y videos',
      one: '1 foto o video',
    );
    return '$_temp0';
  }

  @override
  String get chronoRecordStop => 'Detener la grabación';

  @override
  String get chronoCameraClose => 'Cerrar la cámara';

  @override
  String get chronoRecord => 'Grabar video';

  @override
  String get chronoCameraPhoto => 'Tomar foto';

  @override
  String get chronoRecordAudioOn => 'Con tu voz';

  @override
  String get chronoRecordAudioOff => 'Sin tu voz';

  @override
  String get chronoZoomPrecise => 'Preciso';

  @override
  String get chronoZoomPowerful => 'Potente';

  @override
  String get chronoVideoSaving => 'Guardando el video…';

  @override
  String get chronoCameraIntroTitle => 'Usar la cámara';

  @override
  String get chronoCameraIntroBody =>
      'Para fotografiar y filmar el trabajo con el cronómetro encima. A continuación el teléfono te pedirá permiso para usar la cámara y, en Android, el audio, para que los sonidos del cronómetro queden en el video.';

  @override
  String get chronoCameraContinue => 'Continuar';

  @override
  String get chronoCameraUnavailable => 'No se pudo abrir la cámara.';

  @override
  String get chronoCameraDeniedTitle => 'Sin acceso a la cámara';

  @override
  String get chronoCameraDeniedBody =>
      'Para usarla, permite la cámara a Equitime Chronometer en los ajustes del teléfono.';

  @override
  String get chronoCameraOpenSettings => 'Abrir ajustes';

  @override
  String get chronoRecordDeclined => 'No se grabó: no se aceptó el permiso para grabar la pantalla.';

  @override
  String get chronoRecordFailed => 'No se pudo grabar la pantalla.';

  @override
  String get chronoVideoFailed => 'No se pudo guardar el video.';

  @override
  String get chronoPhotoFailed => 'No se pudo tomar la foto.';

  @override
  String get chronoPhotoKept => 'Foto guardada en tu teléfono y con el trabajo.';

  @override
  String get chronoVideoKept => 'Video guardado en tu teléfono y con el trabajo.';

  @override
  String get chronoRecordTipTitle => 'Para no perder la salida';

  @override
  String get chronoRecordTipBody =>
      'La próxima vez toca Grabar antes de que salga el caballo: el video empieza y el reloj espera tu toque.';

  @override
  String get chronoRecordTipOk => 'Entendido';

  @override
  String chronoRecordTipCount(int shown, int times) {
    return '$shown de $times';
  }

  @override
  String get chronoPhoneCopyFailed => 'Quedó con el trabajo, pero no se pudo guardar en las fotos del teléfono.';

  @override
  String get chronoBigFileTitle => 'Archivo grande';

  @override
  String chronoBigFileBody(String size) {
    return 'Este video pesa $size y estás con datos móviles. Subirlo puede tardar varios minutos y fallar si la señal es débil. Con Wi-Fi sube solo.';
  }

  @override
  String get chronoBigFileUpload => 'Subir ahora';

  @override
  String get chronoBigFileLater => 'Dejar sin subir';

  @override
  String get chronoBigFileHint => 'Puedes cambiarlo en Más → Preferencias del cronómetro.';

  @override
  String get prefVideos => 'Videos';

  @override
  String get prefBigVideo => 'Videos grandes con datos móviles';

  @override
  String get prefBigVideoSubtitle => 'Más de 25 MB, sin Wi-Fi. Solo en este teléfono';

  @override
  String get prefBigVideoHint =>
      'Qué hacer con un video de más de 25 MB cuando no hay Wi-Fi. Vale solo para este teléfono, porque el plan de datos es de cada teléfono.';

  @override
  String get prefBigVideoAsk => 'Preguntar';

  @override
  String get prefBigVideoAlways => 'Subir siempre';

  @override
  String get prefBigVideoWifi => 'Solo con Wi-Fi';

  @override
  String get prefSavedPhone => 'Guardado en este teléfono.';

  @override
  String chronoCameraCaption(String horse, String start) {
    return '$horse · $start';
  }

  @override
  String get calendarPrevious => 'Anterior';

  @override
  String get calendarNext => 'Siguiente';

  @override
  String get calendarToday => 'Hoy';

  @override
  String get calendarMonth => 'Mes';

  @override
  String get calendarWeek => 'Semana';

  @override
  String calendarDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hechos', one: '1 hecho');
    return '$_temp0';
  }

  @override
  String calendarScheduledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count agendados', one: '1 agendado');
    return '$_temp0';
  }

  @override
  String calendarFilterAll(int count) {
    return 'Todos · $count';
  }

  @override
  String calendarFilterDone(int count) {
    return 'Hechos · $count';
  }

  @override
  String calendarFilterScheduled(int count) {
    return 'Agendados · $count';
  }

  @override
  String calendarDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos',
      one: '1 trabajo',
      zero: 'Nada aún',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmpty => 'No hay trabajos este día.';

  @override
  String get calendarScheduleDay => 'Agendar este día';

  @override
  String get calendarLongPressHint => 'También: mantén presionado un día de hoy en adelante.';

  @override
  String get scheduleTitle => 'Agendar un trabajo';

  @override
  String get scheduleMenuHint => 'Elige día, hora, caballos y distancia';

  @override
  String get scheduleWhen => 'Cuándo';

  @override
  String get scheduleHour => 'Hora';

  @override
  String get scheduleTomorrow => 'Mañana';

  @override
  String get scheduleHorses => 'Caballos';

  @override
  String scheduleHorsesCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String get scheduleAddHorse => 'Agregar caballo';

  @override
  String scheduleRemoveHorse(String horse) {
    return 'Quitar $horse';
  }

  @override
  String get scheduleDistance => 'Distancia';

  @override
  String get scheduleComment => 'Comentario (opcional)';

  @override
  String get scheduleCommentHint => 'Por ejemplo: con el jinete nuevo, suave al inicio.';

  @override
  String get scheduleAction => 'Agendar';

  @override
  String scheduleDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trabajo agendado para $count caballos.',
      one: 'Trabajo agendado.',
    );
    return '$_temp0';
  }

  @override
  String get schedulePickTitle => '¿Cuándo?';

  @override
  String scheduleHoursFor(String day) {
    return 'Hora · $day';
  }

  @override
  String get scheduleOtherHour => 'Otra hora';

  @override
  String get scheduleReady => 'Listo';

  @override
  String get scheduleNeedHorse => 'Elige al menos un caballo.';

  @override
  String get schedulePast => 'Esa hora ya pasó: elige una más adelante.';

  @override
  String get scheduleNoHorses => 'No tienes caballos que puedas cronometrar.';

  @override
  String get scheduledLabel => 'Agendado';

  @override
  String scheduledBy(String name) {
    return 'por $name';
  }

  @override
  String get scheduledMissed => 'No se hizo';

  @override
  String get scheduledRun => 'Abrir en el cronómetro';

  @override
  String get scheduledRunTitle => '¿Lo cronometras tú?';

  @override
  String scheduledRunBy(String name) {
    return 'Lo agendó $name.';
  }

  @override
  String scheduledWaits(String name, String time) {
    return 'Lo cronometra $name. Desde las $time podrás hacerlo tú.';
  }

  @override
  String scheduledLate(String name) {
    return 'Ya pasó la hora y $name no lo ha cronometrado.';
  }

  @override
  String get scheduledSomeone => 'quien lo agendó';

  @override
  String get scheduledRunYours => 'El trabajo quedará a tu nombre.';

  @override
  String get scheduledRunConfirm => 'Sí, cronometrar';

  @override
  String get scheduledDeleteTitle => '¿Borrar el agendado?';

  @override
  String scheduledDeleteBody(String when, String horses) {
    return '$when · $horses. Se borra para todos los que lo ven.';
  }

  @override
  String get scheduledDeleted => 'Agendado borrado.';

  @override
  String chronoScheduledFor(String when) {
    return 'Agendado: $when';
  }

  @override
  String chronoScheduledForToday(String time) {
    return 'Agendado: hoy $time';
  }

  @override
  String get chronoScheduledBandHint => 'Al guardar, queda hecho';

  @override
  String get chronoScheduledDrop => 'No usar el agendado';

  @override
  String get chronoTodayScheduled => 'Agendados de hoy';

  @override
  String chronoTodayScheduledCount(int count) {
    return 'Agendados de hoy: $count';
  }

  @override
  String get chronoTodayPickHint => 'Toca uno para cronometrarlo.';

  @override
  String get chronoTodayDeleteHint => 'Deslízalo a la izquierda para borrarlo.';

  @override
  String get chronoBusy => 'Termina el trabajo en curso.';

  @override
  String get reminderSoonTitle => 'Trabajo en 5 minutos';

  @override
  String get reminderNowTitle => 'Es hora del trabajo';

  @override
  String get reminderChannel => 'Avisos de Equitime';

  @override
  String get reminderChannelHint => 'Los recordatorios de los agendados y los avisos de tus caballos';

  @override
  String get reminderOpen => 'Abrir';

  @override
  String get reminderAskTitle => '¿Te avisamos?';

  @override
  String get reminderAskBody =>
      'Te avisamos 5 minutos antes y a la hora de cada trabajo agendado, y cuando alguien agenda o termina un trabajo de tus caballos. Sin publicidad.';

  @override
  String get reminderAskOption => 'Avisos de Equitime';

  @override
  String get reminderAskOptionHint => 'Puedes cambiarlo cuando quieras en los ajustes del teléfono.';

  @override
  String get reminderAskLater => 'Ahora no';

  @override
  String get reminderAskAllow => 'Permitir';

  @override
  String get reminderExactTitle => '¿Avisos en el minuto justo?';

  @override
  String get reminderExactBody =>
      'Android puede atrasar los avisos unos minutos. Con «Alarmas y recordatorios» encendido, el de 5 minutos antes y el de la hora llegan a tiempo.';

  @override
  String get reminderExactOpen => 'Abrir el ajuste';

  @override
  String pushScheduledBy(String name) {
    return '$name agendó un trabajo';
  }

  @override
  String pushExecutedBy(String name) {
    return '$name terminó un trabajo';
  }

  @override
  String get pushSomeone => 'Alguien';

  @override
  String get moreSectionNotices => 'Avisos';

  @override
  String get notifTitle => 'Notificaciones';

  @override
  String get notifRowHint => 'Lo que agendan y terminan en tus caballos';

  @override
  String notifUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin leer',
      one: '1 sin leer',
      zero: 'Todo leído',
    );
    return '$_temp0';
  }

  @override
  String get notifActive => 'Activas';

  @override
  String get notifArchivedTab => 'Archivadas';

  @override
  String get notifReadAll => 'Marcar todas como leídas';

  @override
  String get notifAllRead => 'Todas marcadas como leídas.';

  @override
  String get notifArchive => 'Archivar';

  @override
  String get notifArchivedDone => 'Notificación archivada.';

  @override
  String get notifUndo => 'Deshacer';

  @override
  String get notifRestore => 'Recuperar';

  @override
  String get notifRestored => 'Notificación recuperada.';

  @override
  String get notifEmpty => 'No tienes notificaciones.';

  @override
  String get notifEmptyArchived => 'No tienes notificaciones archivadas.';

  @override
  String get notifTypeGeneral => 'Aviso';

  @override
  String get notifUnreadOne => 'Sin leer';

  @override
  String get notifYesterday => 'ayer';

  @override
  String get errorNotificationNotFound => 'Esta notificación ya no existe.';

  @override
  String get liveButton => 'EN VIVO';

  @override
  String get liveButtonOff => 'Transmitir en vivo';

  @override
  String liveWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mirando',
      one: '1 mirando',
      zero: 'Nadie mirando',
    );
    return '$_temp0';
  }

  @override
  String liveWithWatching(int count) {
    return 'EN VIVO · $count mirando';
  }

  @override
  String liveStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estás en vivo. Avisamos a $count personas.',
      one: 'Estás en vivo. Avisamos a 1 persona.',
      zero: 'Estás en vivo.',
    );
    return '$_temp0';
  }

  @override
  String get liveOffline => 'Sin conexión. Saldrás en vivo cuando vuelva la señal.';

  @override
  String get liveLost => 'Se detuvo la transmisión. El cronómetro sigue igual.';

  @override
  String get liveNoAudienceTitle => 'Nadie más ve este caballo';

  @override
  String get liveNoAudienceBody =>
      'En vivo lo ven las personas que tienen acceso al caballo. Por ahora solo lo tienes tú.';

  @override
  String get liveNoAudienceShare => 'Compartir el caballo';

  @override
  String get liveNoAudienceAsk => 'Pide a su dueño que lo comparta.';

  @override
  String get liveNoHorseTitle => 'Elige un caballo para transmitir';

  @override
  String get liveNoHorseBody => 'En vivo lo ven las personas que tienen acceso al caballo del trabajo.';

  @override
  String get liveNoHorsePick => 'Elegir caballo';

  @override
  String get liveStopTitle => '¿Dejar de transmitir?';

  @override
  String liveStopWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas están mirando',
      one: '1 persona está mirando',
      zero: 'Nadie está mirando ahora',
    );
    return '$_temp0';
  }

  @override
  String get liveStopBody => 'El cronómetro sigue corriendo. Verán el trabajo cuando lo guardes.';

  @override
  String get liveStopBodyReady => 'Puedes volver a transmitir cuando quieras.';

  @override
  String get liveStopConfirm => 'Dejar de transmitir';

  @override
  String get liveStopKeep => 'Seguir en vivo';

  @override
  String get liveTitle => 'En vivo';

  @override
  String get liveNowTitle => 'En vivo ahora';

  @override
  String liveNowCount(int count) {
    return 'En vivo ahora: $count';
  }

  @override
  String get liveNowHint => 'Toca uno para verlo.';

  @override
  String liveTimedBy(String name) {
    return 'Cronometra $name';
  }

  @override
  String get liveEndedBadge => 'TERMINÓ';

  @override
  String get liveWaitingStart => 'Esperando la salida';

  @override
  String liveLastLap(int lap) {
    String _temp0 = intl.Intl.pluralLogic(
      lap,
      locale: localeName,
      other: 'Último lapso recibido: $lap',
      zero: 'Todavía sin lapsos',
    );
    return '$_temp0';
  }

  @override
  String liveNoSignal(String time, String name) {
    return 'Sin señal en la pista desde las $time. Esperando a $name…';
  }

  @override
  String liveNewPhoto(String name) {
    return 'Foto nueva de $name';
  }

  @override
  String liveNewNote(String name) {
    return 'Nota de voz nueva de $name';
  }

  @override
  String get liveSee => 'Ver';

  @override
  String get liveNewTag => 'NUEVA';

  @override
  String get liveComment => 'Comentario';

  @override
  String liveNotes(int count) {
    return 'Notas de voz ($count)';
  }

  @override
  String livePhotos(int count) {
    return 'Fotos ($count)';
  }

  @override
  String get liveOpenWorkout => 'Ver el trabajo';

  @override
  String get liveVideoLater => 'Si grabó un video, aparecerá en el trabajo cuando termine de subir.';

  @override
  String liveSavingWorkout(String name) {
    return '$name está guardando el trabajo…';
  }

  @override
  String liveStoppedBody(String name) {
    return '$name dejó de transmitir. Verás el trabajo cuando lo guarde.';
  }

  @override
  String liveDiscardedBody(String name) {
    return '$name descartó este trabajo.';
  }

  @override
  String get liveTimeoutBody => 'Se perdió la señal de la pista. Si vuelve, sigue aquí.';

  @override
  String get liveGoneTitle => 'Esta transmisión ya no está disponible.';

  @override
  String livePushReady(String name) {
    return '$name está por cronometrar';
  }

  @override
  String livePushRunning(String name) {
    return '$name está cronometrando';
  }

  @override
  String get trendsSummary => 'Resumen';

  @override
  String get trendsHorses => 'Caballos';

  @override
  String get trendsWorkouts => 'Trabajos';

  @override
  String get trendsScheduled => 'Agendados';

  @override
  String get trendsActive => 'Activos en 30 días';

  @override
  String get trendsPeriod7 => '7 días';

  @override
  String get trendsPeriod30 => '30 días';

  @override
  String get trendsPeriod90 => '90 días';

  @override
  String get trendsPeriodYear => '1 año';

  @override
  String get trendsPeriodAll => 'Todo';

  @override
  String get trendsBestTimes => 'Mejores tiempos';

  @override
  String trendsWorkoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count trabajos', one: '1 trabajo');
    return '$_temp0';
  }

  @override
  String get trendsFirst => 'Primeros';

  @override
  String get trendsLast => 'Últimos, hasta la raya';

  @override
  String get trendsAfter => 'Después de la raya';

  @override
  String get trends200 => '200 m';

  @override
  String get trends400 => '400 m';

  @override
  String get trendsNoTime => 'Sin tiempos';

  @override
  String trendsIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos no cuentan en los mejores tiempos',
      one: '1 trabajo no cuenta en los mejores tiempos',
    );
    return '$_temp0';
  }

  @override
  String get trendsWhy => 'Ver por qué';

  @override
  String get trendsWhyTitle => 'Qué trabajos cuentan';

  @override
  String get trendsWhyLapTitle => 'Lapsos de 9 segundos o más';

  @override
  String get trendsWhyLapBody =>
      'Ningún caballo recorre 200 metros en menos. Un lapso más corto suele ser un toque de más, y ese trabajo no cuenta.';

  @override
  String get trendsWhyWireTitle => 'Hasta la raya';

  @override
  String get trendsWhyWireBody =>
      'El mejor por distancia usa el tiempo hasta la raya. Si el trabajo no llegó, no entra.';

  @override
  String get trendsWhyCompleteTitle => 'Con todos sus lapsos';

  @override
  String get trendsWhyCompleteBody => 'Si falta un lapso o no se sabe la distancia, ese trabajo no cuenta.';

  @override
  String get trendsWhyKeptTitle => 'No se borra nada';

  @override
  String get trendsWhyKeptBody => 'Todos tus trabajos siguen en Trabajos.';

  @override
  String get trendsGotIt => 'Entendido';

  @override
  String get trendsByDistance => 'Mejor por distancia';

  @override
  String get trendsToWire => 'hasta la raya';

  @override
  String get trendsSurfaces => 'Trabajos por superficie';

  @override
  String get trendsDistances => 'Trabajos por distancia';

  @override
  String get trendsUnknown => 'Sin dato';

  @override
  String trendsEmptyDays(int days) {
    return 'Sin trabajos en los últimos $days días';
  }

  @override
  String get trendsEmptyYear => 'Sin trabajos en el último año';

  @override
  String get trendsEmptyBody => 'Elige otro periodo, o mira todos los trabajos.';

  @override
  String get trendsSeeAll => 'Ver todo';

  @override
  String get trendsNewTitle => 'Aquí verás cómo van tus caballos';

  @override
  String get trendsNewBody => 'Cronometra el primer trabajo y aparecerán sus mejores tiempos.';

  @override
  String get trendsChronometer => 'Cronómetro';

  @override
  String get trendsHorseNewTitle => 'Aquí verás cómo va este caballo';

  @override
  String get trendsHorseNewBody => 'Cuando tenga trabajos aparecerán sus mejores tiempos.';

  @override
  String trendsDistanceChip(String distance, int count) {
    return '$distance · $count';
  }

  @override
  String trendsBestOf(String distance) {
    return 'Mejor $distance';
  }

  @override
  String trendsBestOfOn(String distance, String day) {
    return 'Mejor $distance\n$day';
  }

  @override
  String trendsAverageOf(String distance) {
    return 'Promedio $distance';
  }

  @override
  String trendsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count días', one: '1 día');
    return '$_temp0';
  }

  @override
  String get trendsBetween => 'Entre trabajos';

  @override
  String trendsLastOf(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Últimos $count de $distance',
      one: 'Un trabajo de $distance',
    );
    return '$_temp0';
  }

  @override
  String get trendsLapSeconds => 'segundos por lapso';

  @override
  String get trendsLegendToWire => 'Hasta la raya';

  @override
  String get trendsBestTag => 'Mejor';

  @override
  String trendsLapsLabel(String laps) {
    return 'Lapsos: $laps';
  }

  @override
  String get trendsLegendLow => 'Menos de 9 segundos';

  @override
  String get trendsTagIgnored => 'No cuenta';

  @override
  String get trendsTagShort => 'No llegó a la raya';

  @override
  String trendsNotice(String distance) {
    return 'Este caballo todavía no tiene mejor tiempo en $distance';
  }

  @override
  String trendsNoticeOne(String day, String reason) {
    return 'Su trabajo del $day no cuenta. $reason';
  }

  @override
  String trendsNoticeOneShort(String day, String reason) {
    return 'Su trabajo del $day no llegó a la raya. $reason';
  }

  @override
  String trendsNoticeMany(int count, String distance) {
    return 'Ninguno de sus $count trabajos de $distance en este periodo sirve para el mejor tiempo. Abajo dice por qué, en cada uno.';
  }

  @override
  String trendsReasonLap(int lap, String time) {
    return 'El lapso $lap duró $time segundos (mínimo 9).';
  }

  @override
  String trendsReasonLaps(int count) {
    return '$count lapsos de menos de 9 segundos.';
  }

  @override
  String get trendsReasonUnmeasured => 'Falta un lapso, o no coinciden con la distancia.';

  @override
  String trendsReasonShort(int laps, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      laps,
      locale: localeName,
      other: 'Tiene $laps de los $total lapsos hasta la raya.',
      one: 'Tiene 1 de los $total lapsos hasta la raya.',
    );
    return '$_temp0';
  }

  @override
  String get trendsAllDistances => 'todas las distancias';

  @override
  String get workoutReceiveTitle => 'Te compartieron un trabajo';

  @override
  String workoutReceiveSummary(String date, String distance, String time) {
    return '$date · $distance en $time';
  }

  @override
  String get workoutReceiveSee => 'Lo verás en Trabajos con la marca «Compartido».';

  @override
  String workoutReceiveChose(String name, String list) {
    return 'Ves lo que $name eligió compartir: $list.';
  }

  @override
  String get workoutReceiveLaps => 'parciales';

  @override
  String get workoutReceiveDetails => '«Más información»';

  @override
  String get workoutReceivePhotos => 'fotos';

  @override
  String get workoutReceiveVideos => 'videos';

  @override
  String get workoutReceiveAudios => 'audios';

  @override
  String get workoutReceiveAnd => 'y';

  @override
  String get workoutReceiveReadOnly => 'Solo lectura: no comentas ni ves comentarios.';

  @override
  String get workoutReceiveNoAccess => 'No te da acceso al caballo.';

  @override
  String workoutReceiveBefore(String horse) {
    return 'Tienes a $horse como Guest y este trabajo es de antes de que entraras. Lo agregas como compartido.';
  }

  @override
  String workoutReceiveBlocked(String horse) {
    return 'Estás bloqueado en $horse: este enlace no cambia eso.';
  }

  @override
  String get workoutReceiveAdd => 'Agregar';

  @override
  String get workoutReceiveAdded => 'Agregado a tus trabajos';

  @override
  String get workoutReceiveNotFound => 'No encontramos este trabajo';

  @override
  String get workoutReceiveNotFoundBody => 'Puede que lo hayan borrado o que ya no se pueda compartir.';

  @override
  String workoutReceivedPill(String name) {
    return 'Compartido · $name';
  }

  @override
  String get workoutReceivedPillNoName => 'Compartido';

  @override
  String get workoutReceivedRemove => 'Quitar de mi cuenta';

  @override
  String get workoutReceivedRemoved => 'Se quitó de tu cuenta';

  @override
  String get workoutReceivedMenu => 'Más opciones del trabajo';

  @override
  String get linkSignInToReceiveWorkout => 'Te compartieron un trabajo. Entra con tu cuenta y lo verás.';

  @override
  String get workoutReceivedRemoveHint => 'No lo borra para nadie más.';
}
