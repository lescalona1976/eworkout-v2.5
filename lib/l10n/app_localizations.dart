import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es')];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'EQUITIME CRONÓMETRO'**
  String get appName;

  /// No description provided for @navChronometer.
  ///
  /// In es, this message translates to:
  /// **'Cronómetro'**
  String get navChronometer;

  /// No description provided for @navHorses.
  ///
  /// In es, this message translates to:
  /// **'Caballos'**
  String get navHorses;

  /// No description provided for @navTrends.
  ///
  /// In es, this message translates to:
  /// **'Tendencias'**
  String get navTrends;

  /// No description provided for @navCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get navCalendar;

  /// No description provided for @navMore.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get navMore;

  /// No description provided for @navComingSoon.
  ///
  /// In es, this message translates to:
  /// **'En construcción'**
  String get navComingSoon;

  /// No description provided for @chronometerTitle.
  ///
  /// In es, this message translates to:
  /// **'Cronómetro'**
  String get chronometerTitle;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @networkOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet'**
  String get networkOffline;

  /// No description provided for @networkServerDown.
  ///
  /// In es, this message translates to:
  /// **'No hay comunicación con el servidor. Reintentando…'**
  String get networkServerDown;

  /// No description provided for @networkBack.
  ///
  /// In es, this message translates to:
  /// **'Conexión restablecida'**
  String get networkBack;

  /// No description provided for @stateOfflineTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get stateOfflineTitle;

  /// No description provided for @stateOfflineBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando vuelva la conexión, esto se carga solo.'**
  String get stateOfflineBody;

  /// No description provided for @stateServerDownTitle.
  ///
  /// In es, this message translates to:
  /// **'El servidor no responde'**
  String get stateServerDownTitle;

  /// No description provided for @stateErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorBody.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Vuelve a intentar.'**
  String get stateErrorBody;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @errorNoConnection.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu internet y vuelve a intentar.'**
  String get errorNoConnection;

  /// No description provided for @errorTimeout.
  ///
  /// In es, this message translates to:
  /// **'El servidor tardó demasiado. Vuelve a intentar.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In es, this message translates to:
  /// **'El servidor no responde ahora. Intenta en unos minutos.'**
  String get errorServer;

  /// No description provided for @errorGeneric.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Vuelve a intentar.'**
  String get errorGeneric;

  /// No description provided for @tagline.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a Equitime Cronómetro'**
  String get tagline;

  /// No description provided for @languageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @welcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'BIENVENIDA'**
  String get welcomeTitle;

  /// No description provided for @showOnStartup.
  ///
  /// In es, this message translates to:
  /// **'Mostrar al iniciar'**
  String get showOnStartup;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get getStarted;

  /// No description provided for @pageCount.
  ///
  /// In es, this message translates to:
  /// **'{current} / {total}'**
  String pageCount(int current, int total);

  /// No description provided for @videoUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el video.'**
  String get videoUnavailable;

  /// No description provided for @signInTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signInTitle;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Clave'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Ver la clave'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar la clave'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu clave?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get signIn;

  /// No description provided for @or.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get or;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccount;

  /// No description provided for @help.
  ///
  /// In es, this message translates to:
  /// **'Ayuda'**
  String get help;

  /// No description provided for @helpLogin.
  ///
  /// In es, this message translates to:
  /// **'Escribe el correo y la clave de tu cuenta de Equitime Cronómetro y toca «Entrar». Si es tu primera vez, toca «Crear cuenta». Si no recuerdas la clave, toca «¿Olvidaste tu clave?» y te mandamos una temporal.'**
  String get helpLogin;

  /// No description provided for @helpForgot.
  ///
  /// In es, this message translates to:
  /// **'Escribe el correo de tu cuenta. Te mandamos una clave temporal que vale 24 horas; entra con ella y cámbiala cuando quieras.'**
  String get helpForgot;

  /// No description provided for @helpRegister.
  ///
  /// In es, this message translates to:
  /// **'Llena tus datos y acepta los términos. Te mandamos un código de 6 cifras para verificar tu correo antes de entrar.'**
  String get helpRegister;

  /// No description provided for @helpVerify.
  ///
  /// In es, this message translates to:
  /// **'Abre el correo que te mandamos y escribe aquí el código de 6 cifras. Si no llega, revisa el correo no deseado o pide otro código.'**
  String get helpVerify;

  /// No description provided for @helpVideosSoon.
  ///
  /// In es, this message translates to:
  /// **'Pronto: el video de ayuda de cada pantalla.'**
  String get helpVideosSoon;

  /// No description provided for @biometricFace.
  ///
  /// In es, this message translates to:
  /// **'Face ID'**
  String get biometricFace;

  /// No description provided for @biometricTouch.
  ///
  /// In es, this message translates to:
  /// **'Touch ID'**
  String get biometricTouch;

  /// No description provided for @biometricFingerprint.
  ///
  /// In es, this message translates to:
  /// **'la huella'**
  String get biometricFingerprint;

  /// No description provided for @biometricReason.
  ///
  /// In es, this message translates to:
  /// **'Confirma que eres tú para entrar'**
  String get biometricReason;

  /// No description provided for @biometricEnableReason.
  ///
  /// In es, this message translates to:
  /// **'Confirma que eres tú para activar el acceso rápido'**
  String get biometricEnableReason;

  /// No description provided for @biometricEnabledHint.
  ///
  /// In es, this message translates to:
  /// **'Listo: la próxima vez entrarás con {method}. Esta vez, con tu clave.'**
  String biometricEnabledHint(String method);

  /// No description provided for @sessionLocked.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión está guardada. Usa {method} para entrar, o escribe tu clave.'**
  String sessionLocked(String method);

  /// No description provided for @biometricNextTime.
  ///
  /// In es, this message translates to:
  /// **'Entrar con {method} la próxima vez'**
  String biometricNextTime(String method);

  /// No description provided for @deviceLimitTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta ya está abierta en otro teléfono'**
  String get deviceLimitTitle;

  /// No description provided for @deviceLimitBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Puedes usarla en 1 teléfono a la vez.} other{Puedes usarla en {count} teléfonos a la vez.}} Libera uno para entrar en este. Lo guardado en el otro teléfono no se pierde.'**
  String deviceLimitBody(int count);

  /// No description provided for @deviceLastUsed.
  ///
  /// In es, this message translates to:
  /// **'Último uso: {date}'**
  String deviceLastUsed(String date);

  /// No description provided for @deviceUnknown.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get deviceUnknown;

  /// No description provided for @releaseAndSignIn.
  ///
  /// In es, this message translates to:
  /// **'Liberar y entrar aquí'**
  String get releaseAndSignIn;

  /// No description provided for @registerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con tu cuenta, tus trabajos se respaldan en la nube y pasan a tu próximo teléfono.'**
  String get registerSubtitle;

  /// No description provided for @firstName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In es, this message translates to:
  /// **'Apellido'**
  String get lastName;

  /// No description provided for @passwordWithRule.
  ///
  /// In es, this message translates to:
  /// **'Clave (mínimo 6 caracteres)'**
  String get passwordWithRule;

  /// No description provided for @phoneOptional.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (opcional)'**
  String get phoneOptional;

  /// No description provided for @acceptTermsPrefix.
  ///
  /// In es, this message translates to:
  /// **'Acepto los '**
  String get acceptTermsPrefix;

  /// No description provided for @termsLink.
  ///
  /// In es, this message translates to:
  /// **'términos y condiciones'**
  String get termsLink;

  /// No description provided for @acceptTermsMiddle.
  ///
  /// In es, this message translates to:
  /// **' y la '**
  String get acceptTermsMiddle;

  /// No description provided for @privacyLink.
  ///
  /// In es, this message translates to:
  /// **'política de privacidad'**
  String get privacyLink;

  /// No description provided for @registerCodeNote.
  ///
  /// In es, this message translates to:
  /// **'Al crearla te mandamos un código de 6 cifras para verificar el correo.'**
  String get registerCodeNote;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get alreadyHaveAccount;

  /// No description provided for @signInLink.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get signInLink;

  /// No description provided for @forgotBody.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo y te mandamos una clave temporal, válida por 24 horas.'**
  String get forgotBody;

  /// No description provided for @send.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @forgotSent.
  ///
  /// In es, this message translates to:
  /// **'Si {email} tiene cuenta, en unos minutos le llega la clave temporal. Revisa también el correo no deseado.'**
  String forgotSent(String email);

  /// No description provided for @backToSignIn.
  ///
  /// In es, this message translates to:
  /// **'Volver a iniciar sesión'**
  String get backToSignIn;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @verifyTitle.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu correo'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código de 6 cifras que mandamos a {email}. Vence en 15 minutos.'**
  String verifyBody(String email);

  /// No description provided for @verifyCodeLabel.
  ///
  /// In es, this message translates to:
  /// **'Código de 6 cifras'**
  String get verifyCodeLabel;

  /// No description provided for @verify.
  ///
  /// In es, this message translates to:
  /// **'Verificar'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código ({time})'**
  String resendCodeIn(String time);

  /// No description provided for @codeResent.
  ///
  /// In es, this message translates to:
  /// **'Te mandamos un código nuevo.'**
  String get codeResent;

  /// No description provided for @wrongEmail.
  ///
  /// In es, this message translates to:
  /// **'¿Correo equivocado?'**
  String get wrongEmail;

  /// No description provided for @changeEmailLink.
  ///
  /// In es, this message translates to:
  /// **'Cámbialo'**
  String get changeEmailLink;

  /// No description provided for @changeEmailTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el correo'**
  String get changeEmailTitle;

  /// No description provided for @changeEmailBody.
  ///
  /// In es, this message translates to:
  /// **'Escribe el correo correcto y tu clave. Te mandamos ahí un código nuevo.'**
  String get changeEmailBody;

  /// No description provided for @newEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo nuevo'**
  String get newEmail;

  /// No description provided for @change.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get change;

  /// No description provided for @verifyNote.
  ///
  /// In es, this message translates to:
  /// **'Si no llega, revisa el correo no deseado. Tus datos no se pierden: la cuenta queda creada y puedes verificarla cuando vuelvas.'**
  String get verifyNote;

  /// No description provided for @verifyAttemptsLeft.
  ///
  /// In es, this message translates to:
  /// **'El código no es correcto. Te quedan {count} intentos.'**
  String verifyAttemptsLeft(int count);

  /// No description provided for @requiredField.
  ///
  /// In es, this message translates to:
  /// **'Este dato es obligatorio.'**
  String get requiredField;

  /// No description provided for @invalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido.'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La clave debe tener 6 caracteres o más.'**
  String get passwordTooShort;

  /// No description provided for @acceptTermsRequired.
  ///
  /// In es, this message translates to:
  /// **'Acepta los términos y la política de privacidad para continuar.'**
  String get acceptTermsRequired;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'El correo o la clave no coinciden.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAccountDisabled.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta está desactivada. Escríbenos si crees que es un error.'**
  String get errorAccountDisabled;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera unos minutos y vuelve a probar.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorEmailNotFound.
  ///
  /// In es, this message translates to:
  /// **'No hay una cuenta con ese correo. Revisa que esté bien escrito.'**
  String get errorEmailNotFound;

  /// No description provided for @errorEmailAlreadyUsed.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con ese correo. Inicia sesión o recupera tu clave.'**
  String get errorEmailAlreadyUsed;

  /// No description provided for @errorEmailAlreadyVerified.
  ///
  /// In es, this message translates to:
  /// **'Este correo ya está verificado. Inicia sesión.'**
  String get errorEmailAlreadyVerified;

  /// No description provided for @errorSameEmail.
  ///
  /// In es, this message translates to:
  /// **'El correo nuevo es igual al de ahora.'**
  String get errorSameEmail;

  /// No description provided for @errorInvalidCode.
  ///
  /// In es, this message translates to:
  /// **'El código no es correcto.'**
  String get errorInvalidCode;

  /// No description provided for @errorCodeExpired.
  ///
  /// In es, this message translates to:
  /// **'El código venció. Pide uno nuevo.'**
  String get errorCodeExpired;

  /// No description provided for @errorResendTooSoon.
  ///
  /// In es, this message translates to:
  /// **'Espera un poco antes de pedir otro código.'**
  String get errorResendTooSoon;

  /// No description provided for @errorResendDailyLimit.
  ///
  /// In es, this message translates to:
  /// **'Pediste demasiados códigos hoy. Prueba mañana.'**
  String get errorResendDailyLimit;

  /// No description provided for @errorMailUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No pudimos mandar el correo ahora. Prueba más tarde.'**
  String get errorMailUnavailable;

  /// No description provided for @errorValidation.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos y vuelve a probar.'**
  String get errorValidation;

  /// No description provided for @errorFirstSignInOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Para entrar la primera vez hace falta señal; lo que escribiste no se borra.'**
  String get errorFirstSignInOffline;

  /// No description provided for @updateTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualización necesaria'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In es, this message translates to:
  /// **'Esta versión de Equitime Cronómetro ya no funciona. Actualízala para seguir.'**
  String get updateBody;

  /// No description provided for @updateAction.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get updateAction;

  /// No description provided for @kickedTitle.
  ///
  /// In es, this message translates to:
  /// **'Sesión cerrada desde otro teléfono'**
  String get kickedTitle;

  /// No description provided for @kickedBody.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta entró en otro teléfono y esta sesión se cerró. Lo guardado aquí no se pierde. Inicia sesión de nuevo para seguir.'**
  String get kickedBody;

  /// No description provided for @notNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get notNow;

  /// Solo fuera de producción: el API manda el código en la respuesta (devCode).
  ///
  /// In es, this message translates to:
  /// **'Código de prueba (solo en desarrollo): {code}'**
  String devCodeHint(String code);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
