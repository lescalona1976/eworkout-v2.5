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
}
