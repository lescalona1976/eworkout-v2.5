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
  /// **'EQUITIME CHRONOMETER'**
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

  /// No description provided for @stateActionOfflineBody.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu internet y vuelve a intentar.'**
  String get stateActionOfflineBody;

  /// No description provided for @stateActionServerDownBody.
  ///
  /// In es, this message translates to:
  /// **'Intenta en unos minutos.'**
  String get stateActionServerDownBody;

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
  /// **'Bienvenido a Equitime Chronometer'**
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

  /// No description provided for @helpCount.
  ///
  /// In es, this message translates to:
  /// **'Ayuda · {index} de {total}'**
  String helpCount(int index, int total);

  /// No description provided for @helpLoading.
  ///
  /// In es, this message translates to:
  /// **'Buscando las ayudas…'**
  String get helpLoading;

  /// No description provided for @helpPrevious.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get helpPrevious;

  /// No description provided for @helpNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get helpNext;

  /// No description provided for @helpAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get helpAll;

  /// No description provided for @helpIndexTitle.
  ///
  /// In es, this message translates to:
  /// **'Todas las ayudas'**
  String get helpIndexTitle;

  /// No description provided for @helpIndexHint.
  ///
  /// In es, this message translates to:
  /// **'Toca una para verla'**
  String get helpIndexHint;

  /// No description provided for @helpWatching.
  ///
  /// In es, this message translates to:
  /// **'viendo'**
  String get helpWatching;

  /// No description provided for @helpReplay.
  ///
  /// In es, this message translates to:
  /// **'Ver otra vez'**
  String get helpReplay;

  /// No description provided for @helpNeedsInternet.
  ///
  /// In es, this message translates to:
  /// **'El video necesita internet. Cuando vuelva la señal, toca «Reintentar». La lista de ayudas sí está en el teléfono.'**
  String get helpNeedsInternet;

  /// No description provided for @helpListFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron traer las ayudas. Revisa la señal y toca «Reintentar».'**
  String get helpListFailed;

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
  /// **'Esta versión de Equitime Chronometer ya no funciona. Actualízala para seguir.'**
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

  /// No description provided for @accountDeletedTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta se borró'**
  String get accountDeletedTitle;

  /// No description provided for @accountDeletedBody.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta ya no existe. Sus datos también se quitaron de este teléfono.'**
  String get accountDeletedBody;

  /// No description provided for @accountDeletedAction.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get accountDeletedAction;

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

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @moreAppearanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get moreAppearanceTitle;

  /// No description provided for @moreAppearanceHint.
  ///
  /// In es, this message translates to:
  /// **'Clara, oscura o como el teléfono.'**
  String get moreAppearanceHint;

  /// No description provided for @moreAppearanceSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get moreAppearanceSystem;

  /// No description provided for @moreAppearanceLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get moreAppearanceLight;

  /// No description provided for @moreAppearanceDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get moreAppearanceDark;

  /// No description provided for @moreLanguageHint.
  ///
  /// In es, this message translates to:
  /// **'La app cambia al instante; se guarda en este teléfono.'**
  String get moreLanguageHint;

  /// No description provided for @moreSectionAccount.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta'**
  String get moreSectionAccount;

  /// No description provided for @moreSectionApp.
  ///
  /// In es, this message translates to:
  /// **'La app'**
  String get moreSectionApp;

  /// No description provided for @moreSectionInfo.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get moreSectionInfo;

  /// No description provided for @moreChangePassword.
  ///
  /// In es, this message translates to:
  /// **'Cambiar clave'**
  String get moreChangePassword;

  /// No description provided for @moreDevices.
  ///
  /// In es, this message translates to:
  /// **'Mis aparatos y accesos'**
  String get moreDevices;

  /// No description provided for @moreDevicesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 aparato} other{{count} aparatos}}'**
  String moreDevicesCount(int count);

  /// No description provided for @morePermissions.
  ///
  /// In es, this message translates to:
  /// **'Permisos del teléfono'**
  String get morePermissions;

  /// No description provided for @moreWelcome.
  ///
  /// In es, this message translates to:
  /// **'Bienvenida al abrir'**
  String get moreWelcome;

  /// No description provided for @moreAbout.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get moreAbout;

  /// No description provided for @morePrivacy.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get morePrivacy;

  /// No description provided for @moreTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos'**
  String get moreTerms;

  /// No description provided for @moreClearCache.
  ///
  /// In es, this message translates to:
  /// **'Limpiar caché'**
  String get moreClearCache;

  /// No description provided for @moreCacheCleared.
  ///
  /// In es, this message translates to:
  /// **'Caché limpia: se liberaron {size}.'**
  String moreCacheCleared(String size);

  /// No description provided for @moreDeleteAccount.
  ///
  /// In es, this message translates to:
  /// **'Borrar cuenta'**
  String get moreDeleteAccount;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tus datos'**
  String get profileSubtitle;

  /// No description provided for @profileFirstName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get profileFirstName;

  /// No description provided for @profileLastName.
  ///
  /// In es, this message translates to:
  /// **'Apellido'**
  String get profileLastName;

  /// No description provided for @profilePhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (opcional)'**
  String get profilePhone;

  /// No description provided for @profileSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In es, this message translates to:
  /// **'Perfil guardado.'**
  String get profileSaved;

  /// No description provided for @profilePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tu foto'**
  String get profilePhoto;

  /// No description provided for @profilePhotoHint.
  ///
  /// In es, this message translates to:
  /// **'Se ve en tu perfil y en lo que compartes.'**
  String get profilePhotoHint;

  /// No description provided for @profilePhotoCamera.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get profilePhotoCamera;

  /// No description provided for @profilePhotoGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de tus fotos'**
  String get profilePhotoGallery;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar la foto'**
  String get profilePhotoRemove;

  /// No description provided for @horsePhoto.
  ///
  /// In es, this message translates to:
  /// **'Foto del caballo'**
  String get horsePhoto;

  /// No description provided for @horsePhotoHint.
  ///
  /// In es, this message translates to:
  /// **'Se ve en su ficha, en la lista y al compartirlo.'**
  String get horsePhotoHint;

  /// No description provided for @horsePhotoAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar foto'**
  String get horsePhotoAdd;

  /// No description provided for @horsePhotoChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la foto'**
  String get horsePhotoChange;

  /// No description provided for @photoSaved.
  ///
  /// In es, this message translates to:
  /// **'Foto guardada. Sube sola.'**
  String get photoSaved;

  /// No description provided for @photoRemoved.
  ///
  /// In es, this message translates to:
  /// **'Foto quitada.'**
  String get photoRemoved;

  /// No description provided for @photoUploading.
  ///
  /// In es, this message translates to:
  /// **'Subiendo…'**
  String get photoUploading;

  /// No description provided for @photoNotUploaded.
  ///
  /// In es, this message translates to:
  /// **'Sin subir · sube sola con señal'**
  String get photoNotUploaded;

  /// No description provided for @profileBiometric.
  ///
  /// In es, this message translates to:
  /// **'Entrar con {method}'**
  String profileBiometric(String method);

  /// No description provided for @passwordChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar clave'**
  String get passwordChangeTitle;

  /// No description provided for @passwordChangeHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu clave actual y la nueva, de 6 caracteres o más. Los demás aparatos deberán entrar con la nueva.'**
  String get passwordChangeHint;

  /// No description provided for @passwordCurrent.
  ///
  /// In es, this message translates to:
  /// **'Clave actual'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In es, this message translates to:
  /// **'Clave nueva'**
  String get passwordNew;

  /// No description provided for @passwordRepeat.
  ///
  /// In es, this message translates to:
  /// **'Repite la clave nueva'**
  String get passwordRepeat;

  /// No description provided for @passwordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las claves no coinciden.'**
  String get passwordMismatch;

  /// No description provided for @passwordChangeAction.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get passwordChangeAction;

  /// No description provided for @passwordChanged.
  ///
  /// In es, this message translates to:
  /// **'Clave cambiada.'**
  String get passwordChanged;

  /// No description provided for @passwordWrong.
  ///
  /// In es, this message translates to:
  /// **'La clave actual no es correcta.'**
  String get passwordWrong;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar tu cuenta'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu clave para confirmar'**
  String get deleteAccountPassword;

  /// No description provided for @deleteAccountAction.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountDone.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta se borró.'**
  String get deleteAccountDone;

  /// No description provided for @devicesTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis aparatos y accesos'**
  String get devicesTitle;

  /// No description provided for @devicesSection.
  ///
  /// In es, this message translates to:
  /// **'Aparatos con sesión'**
  String get devicesSection;

  /// No description provided for @devicesThis.
  ///
  /// In es, this message translates to:
  /// **'Este aparato'**
  String get devicesThis;

  /// No description provided for @devicesHint.
  ///
  /// In es, this message translates to:
  /// **'Para liberar un aparato, cierra la sesión desde ese teléfono, o entra desde otro y elige cuál liberar.'**
  String get devicesHint;

  /// No description provided for @loginsSection.
  ///
  /// In es, this message translates to:
  /// **'Últimos accesos'**
  String get loginsSection;

  /// No description provided for @devicesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin datos todavía.'**
  String get devicesEmpty;

  /// No description provided for @permissionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Permisos del teléfono'**
  String get permissionsTitle;

  /// No description provided for @permissionsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Para qué los usa la app'**
  String get permissionsSubtitle;

  /// No description provided for @permOnUse.
  ///
  /// In es, this message translates to:
  /// **'Se pide al usarlo'**
  String get permOnUse;

  /// No description provided for @permOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes del teléfono'**
  String get permOpenSettings;

  /// No description provided for @permissionsHint.
  ///
  /// In es, this message translates to:
  /// **'Cada permiso se pide la primera vez que hace falta. Para cambiarlo después, abre los ajustes del teléfono.'**
  String get permissionsHint;

  /// No description provided for @aboutTitle.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutParagraph1.
  ///
  /// In es, this message translates to:
  /// **'La información contenida en esta aplicación está sujeta a cambios sin previo aviso.'**
  String get aboutParagraph1;

  /// No description provided for @aboutParagraph2.
  ///
  /// In es, this message translates to:
  /// **'Esta publicación se proporciona \'tal cual\' y no incluye ninguna garantía, expresa o implícita, o garantía de comerciabilidad, idoneidad para el propósito o ausencia de infracción. GELFENSTEIN FARM™ no es responsable por errores u omisiones de naturaleza técnica o editorial que pueda contener esta publicación, ni por daños directos, consecuentes, incidentales o de cualquier otro tipo que puedan resultar del suministro o uso de esta publicación, incluso cuando GELFENSTEIN FARM™ haya sido previamente advertido de la posibilidad de tales daños.'**
  String get aboutParagraph2;

  /// No description provided for @aboutParagraph3.
  ///
  /// In es, this message translates to:
  /// **'Esta publicación contiene información protegida por derechos de autor. Con la excepción de una copia para distribución interna, no se permite la fotocopia o reproducción de ninguna parte de esta publicación en ningún formato, sin la autorización previa por escrito de GELFENSTEIN FARM™.'**
  String get aboutParagraph3;

  /// No description provided for @aboutParagraph4.
  ///
  /// In es, this message translates to:
  /// **'La garantía exclusiva de los productos GELFENSTEIN FARM™, cuando exista, se describe en la documentación que acompaña a cada producto. GELFENSTEIN FARM™ no ofrece garantía para productos distintos de los suyos. Los nombres de productos mencionados aquí pueden ser marcas comerciales o marcas comerciales registradas de sus respectivos fabricantes.'**
  String get aboutParagraph4;

  /// No description provided for @aboutLicenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias de código abierto'**
  String get aboutLicenses;

  /// No description provided for @aboutCopyright.
  ///
  /// In es, this message translates to:
  /// **'© {year} Gelfenstein Farm'**
  String aboutCopyright(String year);

  /// No description provided for @devicesRelease.
  ///
  /// In es, this message translates to:
  /// **'Liberar'**
  String get devicesRelease;

  /// No description provided for @devicesReleaseTitle.
  ///
  /// In es, this message translates to:
  /// **'Liberar {device}'**
  String devicesReleaseTitle(String device);

  /// No description provided for @devicesReleaseHint.
  ///
  /// In es, this message translates to:
  /// **'Ese aparato pierde la sesión y deja de recibir avisos. Escribe tu clave para confirmar.'**
  String get devicesReleaseHint;

  /// No description provided for @devicesReleased.
  ///
  /// In es, this message translates to:
  /// **'Aparato liberado.'**
  String get devicesReleased;

  /// No description provided for @loginsHint.
  ///
  /// In es, this message translates to:
  /// **'Los del último mes.'**
  String get loginsHint;

  /// No description provided for @moreSectionChronometer.
  ///
  /// In es, this message translates to:
  /// **'Cronómetro'**
  String get moreSectionChronometer;

  /// No description provided for @moreChronometer.
  ///
  /// In es, this message translates to:
  /// **'Preferencias del cronómetro'**
  String get moreChronometer;

  /// No description provided for @moreChronometerHint.
  ///
  /// In es, this message translates to:
  /// **'Superficie, colores, sonidos y botones'**
  String get moreChronometerHint;

  /// No description provided for @moreSupport.
  ///
  /// In es, this message translates to:
  /// **'Soporte y sugerencias'**
  String get moreSupport;

  /// No description provided for @profileEmailReadOnly.
  ///
  /// In es, this message translates to:
  /// **'El correo es con lo que entras y no se cambia aquí. Si lo necesitas, escríbenos desde «Soporte y sugerencias».'**
  String get profileEmailReadOnly;

  /// No description provided for @deleteAccountHint.
  ///
  /// In es, this message translates to:
  /// **'Se borran tu perfil, tus caballos que nadie más usa, tus trabajos y tus aparatos. Lo que compartiste con otros se queda para ellos. También se borra la copia de este teléfono, con lo que falte por subir. No se puede deshacer.'**
  String get deleteAccountHint;

  /// No description provided for @signOutPendingTitle.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios sin subir'**
  String get signOutPendingTitle;

  /// No description provided for @signOutPendingBody.
  ///
  /// In es, this message translates to:
  /// **'Tienes cambios que aún no llegan a tu cuenta porque no hay conexión: preferencias del cronómetro o caballos. Se quedan en este teléfono y suben cuando vuelvas a entrar con esta cuenta. Si entra otra cuenta, las preferencias serán las de esa cuenta, y tus caballos sin subir se guardan aparte, sin mezclarse.'**
  String get signOutPendingBody;

  /// No description provided for @errorStorageUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Todavía no se pueden subir fotos. Prueba más adelante.'**
  String get errorStorageUnavailable;

  /// No description provided for @aboutWhat.
  ///
  /// In es, this message translates to:
  /// **'Equitime Chronometer registra los trabajos de tus caballos: tiempos por lapso, velocidad, recorrido, clima, notas, fotos y videos, y los comparte con tu equipo.'**
  String get aboutWhat;

  /// No description provided for @permNotifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get permNotifications;

  /// No description provided for @permNotificationsWhy.
  ///
  /// In es, this message translates to:
  /// **'Los recordatorios y los avisos de tus caballos'**
  String get permNotificationsWhy;

  /// No description provided for @permCamera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get permCamera;

  /// No description provided for @permCameraWhy.
  ///
  /// In es, this message translates to:
  /// **'Tu foto y las fotos y videos del trabajo'**
  String get permCameraWhy;

  /// No description provided for @permMicrophone.
  ///
  /// In es, this message translates to:
  /// **'Micrófono'**
  String get permMicrophone;

  /// No description provided for @permMicrophoneWhy.
  ///
  /// In es, this message translates to:
  /// **'Notas de voz y el sonido de los videos'**
  String get permMicrophoneWhy;

  /// No description provided for @permPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos'**
  String get permPhotos;

  /// No description provided for @permPhotosWhy.
  ///
  /// In es, this message translates to:
  /// **'Elegir fotos y guardar videos'**
  String get permPhotosWhy;

  /// No description provided for @permLocation.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get permLocation;

  /// No description provided for @permLocationWhy.
  ///
  /// In es, this message translates to:
  /// **'El clima del trabajo'**
  String get permLocationWhy;

  /// No description provided for @permAlarms.
  ///
  /// In es, this message translates to:
  /// **'Alarmas y recordatorios'**
  String get permAlarms;

  /// No description provided for @permAlarmsWhy.
  ///
  /// In es, this message translates to:
  /// **'Los avisos de los trabajos agendados'**
  String get permAlarmsWhy;

  /// No description provided for @supportTitle.
  ///
  /// In es, this message translates to:
  /// **'Soporte'**
  String get supportTitle;

  /// No description provided for @supportSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos qué pasó o qué te gustaría ver'**
  String get supportSubtitle;

  /// No description provided for @supportHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu mensaje (10 a 1000 caracteres)'**
  String get supportHint;

  /// No description provided for @supportTooShort.
  ///
  /// In es, this message translates to:
  /// **'Escribe al menos 10 caracteres.'**
  String get supportTooShort;

  /// No description provided for @supportReplyTo.
  ///
  /// In es, this message translates to:
  /// **'Te respondemos a {email}.'**
  String supportReplyTo(String email);

  /// No description provided for @supportSent.
  ///
  /// In es, this message translates to:
  /// **'Mensaje enviado. Te llegó una copia al correo con la solicitud n.º {number}.'**
  String supportSent(String number);

  /// No description provided for @supportSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get supportSend;

  /// No description provided for @prefSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se guardan en este teléfono y en tu cuenta'**
  String get prefSubtitle;

  /// No description provided for @prefPending.
  ///
  /// In es, this message translates to:
  /// **'Guardadas en este teléfono. Suben a tu cuenta cuando vuelva la conexión.'**
  String get prefPending;

  /// No description provided for @prefSaved.
  ///
  /// In es, this message translates to:
  /// **'Preferencias guardadas.'**
  String get prefSaved;

  /// No description provided for @prefSurface.
  ///
  /// In es, this message translates to:
  /// **'Superficie'**
  String get prefSurface;

  /// No description provided for @surfaceDirt.
  ///
  /// In es, this message translates to:
  /// **'Arena'**
  String get surfaceDirt;

  /// No description provided for @surfaceTurf.
  ///
  /// In es, this message translates to:
  /// **'Grama'**
  String get surfaceTurf;

  /// No description provided for @surfaceArtificial.
  ///
  /// In es, this message translates to:
  /// **'Sintética'**
  String get surfaceArtificial;

  /// No description provided for @prefUnassignedCoat.
  ///
  /// In es, this message translates to:
  /// **'Caballo sin asignar'**
  String get prefUnassignedCoat;

  /// No description provided for @coatUnassigned.
  ///
  /// In es, this message translates to:
  /// **'Sin asignar'**
  String get coatUnassigned;

  /// No description provided for @coatBlack.
  ///
  /// In es, this message translates to:
  /// **'Negro'**
  String get coatBlack;

  /// No description provided for @coatChestnut.
  ///
  /// In es, this message translates to:
  /// **'Alazán'**
  String get coatChestnut;

  /// No description provided for @coatBrown.
  ///
  /// In es, this message translates to:
  /// **'Castaño'**
  String get coatBrown;

  /// No description provided for @coatGrey.
  ///
  /// In es, this message translates to:
  /// **'Tordillo'**
  String get coatGrey;

  /// No description provided for @coatWhite.
  ///
  /// In es, this message translates to:
  /// **'Blanco'**
  String get coatWhite;

  /// No description provided for @prefColors.
  ///
  /// In es, this message translates to:
  /// **'Colores'**
  String get prefColors;

  /// No description provided for @prefColorHint.
  ///
  /// In es, this message translates to:
  /// **'Toca un color para usarlo.'**
  String get prefColorHint;

  /// No description provided for @prefWorkoutColor.
  ///
  /// In es, this message translates to:
  /// **'Recorrido del trabajo'**
  String get prefWorkoutColor;

  /// No description provided for @prefLapColor.
  ///
  /// In es, this message translates to:
  /// **'Lapso'**
  String get prefLapColor;

  /// No description provided for @prefPartialColor.
  ///
  /// In es, this message translates to:
  /// **'Tiempo parcial'**
  String get prefPartialColor;

  /// No description provided for @prefTotalColor.
  ///
  /// In es, this message translates to:
  /// **'Tiempo total'**
  String get prefTotalColor;

  /// No description provided for @prefSpeedColor.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get prefSpeedColor;

  /// No description provided for @prefSounds.
  ///
  /// In es, this message translates to:
  /// **'Sonidos y controles'**
  String get prefSounds;

  /// No description provided for @prefFirstCall.
  ///
  /// In es, this message translates to:
  /// **'Primera llamada'**
  String get prefFirstCall;

  /// No description provided for @prefPaddock.
  ///
  /// In es, this message translates to:
  /// **'Desfile'**
  String get prefPaddock;

  /// No description provided for @prefHorseRunning.
  ///
  /// In es, this message translates to:
  /// **'Caballo corriendo'**
  String get prefHorseRunning;

  /// No description provided for @prefSaveOnStop.
  ///
  /// In es, this message translates to:
  /// **'Guardar el trabajo al detener'**
  String get prefSaveOnStop;

  /// No description provided for @prefVolumeButtons.
  ///
  /// In es, this message translates to:
  /// **'Usar los botones de volumen'**
  String get prefVolumeButtons;

  /// No description provided for @prefVolumeButtonsHint.
  ///
  /// In es, this message translates to:
  /// **'Arriba: inicia o marca lapso. Abajo: detiene o guarda.'**
  String get prefVolumeButtonsHint;

  /// No description provided for @horsesSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre, registro, padre, madre'**
  String get horsesSearchHint;

  /// No description provided for @horsesSort.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get horsesSort;

  /// No description provided for @horsesSortedBy.
  ///
  /// In es, this message translates to:
  /// **'Orden: {sort}'**
  String horsesSortedBy(String sort);

  /// No description provided for @horseSortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get horseSortName;

  /// No description provided for @horseSortNameHint.
  ///
  /// In es, this message translates to:
  /// **'De la A a la Z'**
  String get horseSortNameHint;

  /// No description provided for @horseSortRegistered.
  ///
  /// In es, this message translates to:
  /// **'Fecha de registro'**
  String get horseSortRegistered;

  /// No description provided for @horseSortRegisteredHint.
  ///
  /// In es, this message translates to:
  /// **'Los más recientes primero'**
  String get horseSortRegisteredHint;

  /// No description provided for @horseSortBirth.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get horseSortBirth;

  /// No description provided for @horseSortBirthHint.
  ///
  /// In es, this message translates to:
  /// **'Los más jóvenes primero; sin fecha, al final'**
  String get horseSortBirthHint;

  /// No description provided for @horsesAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get horsesAdd;

  /// No description provided for @horsesFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos {count}'**
  String horsesFilterAll(int count);

  /// No description provided for @horsesFilterFavorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos {count}'**
  String horsesFilterFavorites(int count);

  /// No description provided for @horsesFilterNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevos {count}'**
  String horsesFilterNew(int count);

  /// No description provided for @horsesPendingChip.
  ///
  /// In es, this message translates to:
  /// **'{count} por subir'**
  String horsesPendingChip(int count);

  /// No description provided for @horsesOfflineNote.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Tus cambios se guardan en el teléfono.'**
  String get horsesOfflineNote;

  /// No description provided for @horsesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes caballos'**
  String get horsesEmptyTitle;

  /// No description provided for @horsesEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega el primero, o pide a su dueño que te comparta el enlace.'**
  String get horsesEmptyBody;

  /// No description provided for @horsesAddFirst.
  ///
  /// In es, this message translates to:
  /// **'Agregar caballo'**
  String get horsesAddFirst;

  /// No description provided for @horsesNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún caballo coincide con «{query}».'**
  String horsesNoResults(String query);

  /// No description provided for @horsesNoFavorites.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes favoritos. Toca la estrella de un caballo.'**
  String get horsesNoFavorites;

  /// No description provided for @horsesNoNew.
  ///
  /// In es, this message translates to:
  /// **'No hay caballos nuevos.'**
  String get horsesNoNew;

  /// No description provided for @horsesLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando tus caballos…'**
  String get horsesLoading;

  /// No description provided for @genderUnassigned.
  ///
  /// In es, this message translates to:
  /// **'Sin asignar'**
  String get genderUnassigned;

  /// No description provided for @genderStallion.
  ///
  /// In es, this message translates to:
  /// **'Semental'**
  String get genderStallion;

  /// No description provided for @genderMare.
  ///
  /// In es, this message translates to:
  /// **'Yegua'**
  String get genderMare;

  /// No description provided for @genderGelding.
  ///
  /// In es, this message translates to:
  /// **'Castrado'**
  String get genderGelding;

  /// No description provided for @genderColt.
  ///
  /// In es, this message translates to:
  /// **'Potro'**
  String get genderColt;

  /// No description provided for @genderFilly.
  ///
  /// In es, this message translates to:
  /// **'Potranca'**
  String get genderFilly;

  /// No description provided for @accessOwner.
  ///
  /// In es, this message translates to:
  /// **'Owner'**
  String get accessOwner;

  /// No description provided for @accessTrainer.
  ///
  /// In es, this message translates to:
  /// **'Trainer'**
  String get accessTrainer;

  /// No description provided for @accessGuest.
  ///
  /// In es, this message translates to:
  /// **'Guest'**
  String get accessGuest;

  /// No description provided for @accessBlocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get accessBlocked;

  /// No description provided for @accessOwnerHint.
  ///
  /// In es, this message translates to:
  /// **'Hace todo: entrena, edita, comparte y maneja usuarios.'**
  String get accessOwnerHint;

  /// No description provided for @accessTrainerHint.
  ///
  /// In es, this message translates to:
  /// **'Entrena y edita los datos.'**
  String get accessTrainerHint;

  /// No description provided for @accessGuestHint.
  ///
  /// In es, this message translates to:
  /// **'Solo ve la ficha y los trabajos desde que se lo compartieron.'**
  String get accessGuestHint;

  /// No description provided for @accessBlockedHint.
  ///
  /// In es, this message translates to:
  /// **'No ve el caballo; solo puede quitarlo de su lista.'**
  String get accessBlockedHint;

  /// No description provided for @horseAge.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Menos de 1 año} =1{1 año} other{{count} años}}'**
  String horseAge(int count);

  /// No description provided for @horsePedigree.
  ///
  /// In es, this message translates to:
  /// **'Hijo de {sire} y {dame}'**
  String horsePedigree(String sire, String dame);

  /// No description provided for @horsePedigreeSire.
  ///
  /// In es, this message translates to:
  /// **'Hijo de {sire}'**
  String horsePedigreeSire(String sire);

  /// No description provided for @horsePedigreeDame.
  ///
  /// In es, this message translates to:
  /// **'De la madre {dame}'**
  String horsePedigreeDame(String dame);

  /// No description provided for @horseUnnamed.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get horseUnnamed;

  /// No description provided for @horseNewBadge.
  ///
  /// In es, this message translates to:
  /// **'NUEVO'**
  String get horseNewBadge;

  /// No description provided for @horsePendingBadge.
  ///
  /// In es, this message translates to:
  /// **'Por subir'**
  String get horsePendingBadge;

  /// No description provided for @horseGuestSince.
  ///
  /// In es, this message translates to:
  /// **'Ves sus trabajos desde el {date}, cuando te lo compartieron'**
  String horseGuestSince(String date);

  /// No description provided for @horseBlockedSince.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado desde {date}'**
  String horseBlockedSince(String date);

  /// No description provided for @horseTrain.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get horseTrain;

  /// No description provided for @horseTrainHint.
  ///
  /// In es, this message translates to:
  /// **'Un toque: sus trabajos, o entrenar si no tiene. Dos toques: entrenar.'**
  String get horseTrainHint;

  /// No description provided for @horseEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get horseEdit;

  /// No description provided for @horseTrends.
  ///
  /// In es, this message translates to:
  /// **'Tendencias'**
  String get horseTrends;

  /// No description provided for @horseWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Trabajos'**
  String get horseWorkouts;

  /// No description provided for @horseUsers.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get horseUsers;

  /// No description provided for @horseShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get horseShare;

  /// No description provided for @horseMoreActions.
  ///
  /// In es, this message translates to:
  /// **'Más acciones'**
  String get horseMoreActions;

  /// No description provided for @horseSchedule.
  ///
  /// In es, this message translates to:
  /// **'Agendar'**
  String get horseSchedule;

  /// No description provided for @horseComingWithCalendar.
  ///
  /// In es, this message translates to:
  /// **'Llega con el calendario'**
  String get horseComingWithCalendar;

  /// No description provided for @horseRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de mi lista'**
  String get horseRemove;

  /// No description provided for @horseRemoveHint.
  ///
  /// In es, this message translates to:
  /// **'Los demás lo siguen teniendo'**
  String get horseRemoveHint;

  /// No description provided for @horseDeleteAll.
  ///
  /// In es, this message translates to:
  /// **'Borrar para todos'**
  String get horseDeleteAll;

  /// No description provided for @horseDeleteAllHint.
  ///
  /// In es, this message translates to:
  /// **'Solo el Owner'**
  String get horseDeleteAllHint;

  /// No description provided for @horseFavoriteAdd.
  ///
  /// In es, this message translates to:
  /// **'Marcar como favorito'**
  String get horseFavoriteAdd;

  /// No description provided for @horseFavoriteRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get horseFavoriteRemove;

  /// No description provided for @horseFavoriteAdded.
  ///
  /// In es, this message translates to:
  /// **'Agregado a favoritos.'**
  String get horseFavoriteAdded;

  /// No description provided for @horseFavoriteRemoved.
  ///
  /// In es, this message translates to:
  /// **'Quitado de favoritos.'**
  String get horseFavoriteRemoved;

  /// No description provided for @horseRemoveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar {name} de tu lista?'**
  String horseRemoveTitle(String name);

  /// No description provided for @horseRemoveMessage.
  ///
  /// In es, this message translates to:
  /// **'Los demás lo siguen teniendo. Si te lo vuelven a compartir, vuelve a tu lista.'**
  String get horseRemoveMessage;

  /// No description provided for @horseRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get horseRemoveConfirm;

  /// No description provided for @horseRemoved.
  ///
  /// In es, this message translates to:
  /// **'{name} salió de tu lista'**
  String horseRemoved(String name);

  /// No description provided for @horseLastOwner.
  ///
  /// In es, this message translates to:
  /// **'Eres el último Owner: bórralo para todos o da Owner a otro en Usuarios.'**
  String get horseLastOwner;

  /// No description provided for @horseTabData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get horseTabData;

  /// No description provided for @horseFieldGender.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get horseFieldGender;

  /// No description provided for @horseFieldBirth.
  ///
  /// In es, this message translates to:
  /// **'Nacimiento'**
  String get horseFieldBirth;

  /// No description provided for @horseFieldCoat.
  ///
  /// In es, this message translates to:
  /// **'Pelaje'**
  String get horseFieldCoat;

  /// No description provided for @horseFieldRegistration.
  ///
  /// In es, this message translates to:
  /// **'Registro'**
  String get horseFieldRegistration;

  /// No description provided for @horseFieldSire.
  ///
  /// In es, this message translates to:
  /// **'Padre'**
  String get horseFieldSire;

  /// No description provided for @horseFieldDame.
  ///
  /// In es, this message translates to:
  /// **'Madre'**
  String get horseFieldDame;

  /// No description provided for @horseFieldBreed.
  ///
  /// In es, this message translates to:
  /// **'Raza'**
  String get horseFieldBreed;

  /// No description provided for @horseFieldWeightHeight.
  ///
  /// In es, this message translates to:
  /// **'Peso · Alzada'**
  String get horseFieldWeightHeight;

  /// No description provided for @horseWeightValue.
  ///
  /// In es, this message translates to:
  /// **'{kg} kg'**
  String horseWeightValue(String kg);

  /// No description provided for @horseHeightValue.
  ///
  /// In es, this message translates to:
  /// **'{hands} manos'**
  String horseHeightValue(String hands);

  /// No description provided for @horseBirthValue.
  ///
  /// In es, this message translates to:
  /// **'{date} ({age})'**
  String horseBirthValue(String date, String age);

  /// No description provided for @horseGuestNotice.
  ///
  /// In es, this message translates to:
  /// **'Ves los trabajos desde el {date}, cuando te lo compartieron. Los anteriores no se muestran.'**
  String horseGuestNotice(String date);

  /// No description provided for @horseGone.
  ///
  /// In es, this message translates to:
  /// **'Este caballo ya no está en tu lista.'**
  String get horseGone;

  /// No description provided for @horseDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Caballo'**
  String get horseDetailTitle;

  /// No description provided for @horseNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo caballo'**
  String get horseNewTitle;

  /// No description provided for @horseEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar caballo'**
  String get horseEditTitle;

  /// No description provided for @horseFormSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Los datos de tu caballo'**
  String get horseFormSubtitle;

  /// No description provided for @horseName.
  ///
  /// In es, this message translates to:
  /// **'Nombre *'**
  String get horseName;

  /// No description provided for @horseNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre, con al menos 2 letras.'**
  String get horseNameRequired;

  /// No description provided for @horseNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes un caballo con ese nombre. Puedes guardarlo igual.'**
  String get horseNameTaken;

  /// No description provided for @horseGender.
  ///
  /// In es, this message translates to:
  /// **'Sexo *'**
  String get horseGender;

  /// No description provided for @horseCoat.
  ///
  /// In es, this message translates to:
  /// **'Pelaje *'**
  String get horseCoat;

  /// No description provided for @horseCoatHint.
  ///
  /// In es, this message translates to:
  /// **'Colorea las iniciales cuando no hay foto'**
  String get horseCoatHint;

  /// No description provided for @horseBirth.
  ///
  /// In es, this message translates to:
  /// **'Nacimiento'**
  String get horseBirth;

  /// No description provided for @horseOptional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get horseOptional;

  /// No description provided for @horseRegistration.
  ///
  /// In es, this message translates to:
  /// **'Registro'**
  String get horseRegistration;

  /// No description provided for @horseSire.
  ///
  /// In es, this message translates to:
  /// **'Padre'**
  String get horseSire;

  /// No description provided for @horseDame.
  ///
  /// In es, this message translates to:
  /// **'Madre'**
  String get horseDame;

  /// No description provided for @horseMoreData.
  ///
  /// In es, this message translates to:
  /// **'Más datos: peso y alzada'**
  String get horseMoreData;

  /// No description provided for @horseWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso (kg)'**
  String get horseWeight;

  /// No description provided for @horseHeight.
  ///
  /// In es, this message translates to:
  /// **'Alzada (manos)'**
  String get horseHeight;

  /// No description provided for @horseWeightInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un peso entre 0 y 9999,99.'**
  String get horseWeightInvalid;

  /// No description provided for @horseHeightInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe una alzada entre 0 y 99,99.'**
  String get horseHeightInvalid;

  /// No description provided for @horseSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get horseSave;

  /// No description provided for @horseSaved.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados.'**
  String get horseSaved;

  /// No description provided for @horseCreated.
  ///
  /// In es, this message translates to:
  /// **'{name} está en tu lista.'**
  String horseCreated(String name);

  /// No description provided for @horsePickDate.
  ///
  /// In es, this message translates to:
  /// **'Elegir'**
  String get horsePickDate;

  /// No description provided for @horseClearDate.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get horseClearDate;

  /// No description provided for @horseUsersTitle.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get horseUsersTitle;

  /// No description provided for @horseUsersYou.
  ///
  /// In es, this message translates to:
  /// **'Tú'**
  String get horseUsersYou;

  /// No description provided for @horseUsersSince.
  ///
  /// In es, this message translates to:
  /// **'Desde {date}'**
  String horseUsersSince(String date);

  /// No description provided for @horseUsersAccessTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso de {name}'**
  String horseUsersAccessTitle(String name);

  /// No description provided for @horseUsersAccessHint.
  ///
  /// In es, this message translates to:
  /// **'Nunca queda sin Owner: el servidor lo cuida.'**
  String get horseUsersAccessHint;

  /// No description provided for @horseUsersRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar acceso'**
  String get horseUsersRemove;

  /// No description provided for @horseUsersRemoveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitarle {horse} a {name}?'**
  String horseUsersRemoveTitle(String horse, String name);

  /// No description provided for @horseUsersRemoveMessage.
  ///
  /// In es, this message translates to:
  /// **'Deja de verlo en su lista. Se lo puedes volver a compartir.'**
  String get horseUsersRemoveMessage;

  /// No description provided for @horseUsersChanged.
  ///
  /// In es, this message translates to:
  /// **'Acceso cambiado'**
  String get horseUsersChanged;

  /// No description provided for @horseUsersRemoved.
  ///
  /// In es, this message translates to:
  /// **'Acceso quitado'**
  String get horseUsersRemoved;

  /// No description provided for @horseUsersEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin usuarios.'**
  String get horseUsersEmpty;

  /// No description provided for @horseShareTitle.
  ///
  /// In es, this message translates to:
  /// **'Compartir {name}'**
  String horseShareTitle(String name);

  /// No description provided for @horseShareMessage.
  ///
  /// In es, this message translates to:
  /// **'Quien abra el enlace lo verá en su lista, después de aceptar'**
  String get horseShareMessage;

  /// No description provided for @horseShareLevels.
  ///
  /// In es, this message translates to:
  /// **'Guest solo ve. Trainer entrena y edita los datos. Owner hace todo.'**
  String get horseShareLevels;

  /// No description provided for @horseShareCreate.
  ///
  /// In es, this message translates to:
  /// **'Generar enlace'**
  String get horseShareCreate;

  /// No description provided for @horseShareExpires.
  ///
  /// In es, this message translates to:
  /// **'Vence el {date}. Sirve para varias personas hasta entonces.'**
  String horseShareExpires(String date);

  /// No description provided for @horseShareCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get horseShareCopy;

  /// No description provided for @horseShareSend.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get horseShareSend;

  /// No description provided for @horseShareCopied.
  ///
  /// In es, this message translates to:
  /// **'Enlace copiado'**
  String get horseShareCopied;

  /// No description provided for @horseShareText.
  ///
  /// In es, this message translates to:
  /// **'{name} en EQUITIME CHRONOMETER ({level}): {url}'**
  String horseShareText(String name, String level, String url);

  /// No description provided for @shareReceiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Te compartieron un caballo'**
  String get shareReceiveTitle;

  /// No description provided for @shareReceiveFrom.
  ///
  /// In es, this message translates to:
  /// **'De {name}'**
  String shareReceiveFrom(String name);

  /// No description provided for @shareReceiveAs.
  ///
  /// In es, this message translates to:
  /// **'Como {level}'**
  String shareReceiveAs(String level);

  /// No description provided for @shareReceiveAccept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get shareReceiveAccept;

  /// No description provided for @shareReceiveLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get shareReceiveLater;

  /// No description provided for @linkSignInToReceive.
  ///
  /// In es, this message translates to:
  /// **'Te compartieron un caballo. Entra con tu cuenta y lo verás para aceptarlo.'**
  String get linkSignInToReceive;

  /// No description provided for @shareAccepted.
  ///
  /// In es, this message translates to:
  /// **'{name} está en tu lista'**
  String shareAccepted(String name);

  /// No description provided for @shareUpgraded.
  ///
  /// In es, this message translates to:
  /// **'Ahora eres {level} de {name}'**
  String shareUpgraded(String level, String name);

  /// No description provided for @shareSame.
  ///
  /// In es, this message translates to:
  /// **'Ya tenías {name} con ese acceso o uno mayor: no cambia nada.'**
  String shareSame(String name);

  /// No description provided for @shareUpgradeNotice.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes a {name} como {current}. Al aceptar, pasas a {level}.'**
  String shareUpgradeNotice(String name, String current, String level);

  /// No description provided for @shareSameNotice.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes a {name} como {current}: este enlace no cambia nada.'**
  String shareSameNotice(String name, String current);

  /// No description provided for @shareViewHorse.
  ///
  /// In es, this message translates to:
  /// **'Ver caballo'**
  String get shareViewHorse;

  /// No description provided for @shareBlocked.
  ///
  /// In es, this message translates to:
  /// **'Estás bloqueado en este caballo: el enlace no cambia eso.'**
  String get shareBlocked;

  /// No description provided for @shareExpired.
  ///
  /// In es, this message translates to:
  /// **'El enlace venció. Pide uno nuevo a su dueño.'**
  String get shareExpired;

  /// No description provided for @shareNotFound.
  ///
  /// In es, this message translates to:
  /// **'El enlace no existe o ya no sirve.'**
  String get shareNotFound;

  /// No description provided for @horseDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar {name} para todos?'**
  String horseDeleteTitle(String name);

  /// No description provided for @horseDeleteImpact.
  ///
  /// In es, this message translates to:
  /// **'Lo pierden {users, plural, =1{1 usuario} other{{users} usuarios}}, con {workouts, plural, =0{ningún trabajo} =1{1 trabajo} other{{workouts} trabajos}}. No se puede deshacer.'**
  String horseDeleteImpact(int users, int workouts);

  /// No description provided for @horseDeleteHint.
  ///
  /// In es, this message translates to:
  /// **'Si solo quieres dejar de verlo, usa «Quitar de mi lista».'**
  String get horseDeleteHint;

  /// No description provided for @horseDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get horseDeleteConfirm;

  /// No description provided for @horseDeleted.
  ///
  /// In es, this message translates to:
  /// **'{name} se borró para todos'**
  String horseDeleted(String name);

  /// No description provided for @pendingTitle.
  ///
  /// In es, this message translates to:
  /// **'Por subir'**
  String get pendingTitle;

  /// No description provided for @pendingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se sube solo cuando vuelve la señal'**
  String get pendingSubtitle;

  /// No description provided for @pendingEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todo está subido.'**
  String get pendingEmpty;

  /// No description provided for @pendingRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar ahora'**
  String get pendingRetry;

  /// No description provided for @pendingRetried.
  ///
  /// In es, this message translates to:
  /// **'Se intenta de nuevo'**
  String get pendingRetried;

  /// No description provided for @pendingDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get pendingDiscard;

  /// No description provided for @pendingDiscardTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar este cambio?'**
  String get pendingDiscardTitle;

  /// No description provided for @pendingDiscardMessage.
  ///
  /// In es, this message translates to:
  /// **'Se pierde lo que cambiaste en este teléfono y vuelve la copia de la nube.'**
  String get pendingDiscardMessage;

  /// No description provided for @pendingDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Cambio descartado'**
  String get pendingDiscarded;

  /// No description provided for @pendingNewHorse.
  ///
  /// In es, this message translates to:
  /// **'Nuevo caballo'**
  String get pendingNewHorse;

  /// No description provided for @pendingEdit.
  ///
  /// In es, this message translates to:
  /// **'Edición'**
  String get pendingEdit;

  /// No description provided for @pendingMark.
  ///
  /// In es, this message translates to:
  /// **'Favorito o nuevo'**
  String get pendingMark;

  /// No description provided for @pendingRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de mi lista'**
  String get pendingRemove;

  /// No description provided for @pendingNewWorkout.
  ///
  /// In es, this message translates to:
  /// **'Nuevo trabajo'**
  String get pendingNewWorkout;

  /// No description provided for @pendingWorkoutEdit.
  ///
  /// In es, this message translates to:
  /// **'Edición del trabajo'**
  String get pendingWorkoutEdit;

  /// No description provided for @pendingWorkoutDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar el trabajo'**
  String get pendingWorkoutDelete;

  /// No description provided for @pendingComment.
  ///
  /// In es, this message translates to:
  /// **'Comentario'**
  String get pendingComment;

  /// No description provided for @workoutNoHorse.
  ///
  /// In es, this message translates to:
  /// **'Sin caballo'**
  String get workoutNoHorse;

  /// No description provided for @pendingWaiting.
  ///
  /// In es, this message translates to:
  /// **'Esperando red'**
  String get pendingWaiting;

  /// No description provided for @syncReasonForbidden.
  ///
  /// In es, this message translates to:
  /// **'El dueño te quitó el permiso para editarlo.'**
  String get syncReasonForbidden;

  /// No description provided for @syncReasonBlocked.
  ///
  /// In es, this message translates to:
  /// **'Te bloquearon en este caballo.'**
  String get syncReasonBlocked;

  /// No description provided for @syncReasonNotFound.
  ///
  /// In es, this message translates to:
  /// **'El caballo ya no existe o ya no tienes acceso.'**
  String get syncReasonNotFound;

  /// No description provided for @syncReasonLastOwner.
  ///
  /// In es, this message translates to:
  /// **'Eres el último Owner: bórralo para todos o da Owner a otro.'**
  String get syncReasonLastOwner;

  /// No description provided for @syncReasonAccessRemoved.
  ///
  /// In es, this message translates to:
  /// **'Te quitaron este caballo; el cambio no se subió.'**
  String get syncReasonAccessRemoved;

  /// No description provided for @syncReasonHorseDeleted.
  ///
  /// In es, this message translates to:
  /// **'Lo borraron para todos; el cambio no se subió.'**
  String get syncReasonHorseDeleted;

  /// No description provided for @syncReasonInvalid.
  ///
  /// In es, this message translates to:
  /// **'El servidor no aceptó los datos. Revísalos.'**
  String get syncReasonInvalid;

  /// No description provided for @syncReasonWorkoutDeleted.
  ///
  /// In es, this message translates to:
  /// **'Lo borraron para todos; el cambio no se subió.'**
  String get syncReasonWorkoutDeleted;

  /// No description provided for @syncReasonWorkoutNotFound.
  ///
  /// In es, this message translates to:
  /// **'El trabajo ya no existe o ya no lo ves.'**
  String get syncReasonWorkoutNotFound;

  /// No description provided for @syncReasonHorseLocked.
  ///
  /// In es, this message translates to:
  /// **'El trabajo ya tiene caballo.'**
  String get syncReasonHorseLocked;

  /// No description provided for @syncReasonLapsLocked.
  ///
  /// In es, this message translates to:
  /// **'Los lapsos ya no se pueden cambiar.'**
  String get syncReasonLapsLocked;

  /// No description provided for @syncReasonOther.
  ///
  /// In es, this message translates to:
  /// **'El servidor no lo aceptó ({code}).'**
  String syncReasonOther(String code);

  /// No description provided for @chronoTrackGateA.
  ///
  /// In es, this message translates to:
  /// **'Gate A'**
  String get chronoTrackGateA;

  /// No description provided for @chronoTrackGateB.
  ///
  /// In es, this message translates to:
  /// **'Gate B'**
  String get chronoTrackGateB;

  /// No description provided for @chronoStartLabel.
  ///
  /// In es, this message translates to:
  /// **'Salida'**
  String get chronoStartLabel;

  /// No description provided for @chronoStartHint.
  ///
  /// In es, this message translates to:
  /// **'Toca la pista para moverla'**
  String get chronoStartHint;

  /// No description provided for @chronoGestureStart.
  ///
  /// In es, this message translates to:
  /// **'Comenzar'**
  String get chronoGestureStart;

  /// No description provided for @chronoGestureLap.
  ///
  /// In es, this message translates to:
  /// **'Lapso'**
  String get chronoGestureLap;

  /// No description provided for @chronoGestureStop.
  ///
  /// In es, this message translates to:
  /// **'Detener'**
  String get chronoGestureStop;

  /// No description provided for @chronoGestureSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get chronoGestureSave;

  /// No description provided for @chronoGestureTap.
  ///
  /// In es, this message translates to:
  /// **'toca la pantalla'**
  String get chronoGestureTap;

  /// No description provided for @chronoGestureSwipeUp.
  ///
  /// In es, this message translates to:
  /// **'desliza arriba'**
  String get chronoGestureSwipeUp;

  /// No description provided for @chronoGestureSwipeDown.
  ///
  /// In es, this message translates to:
  /// **'desliza abajo'**
  String get chronoGestureSwipeDown;

  /// No description provided for @chronoGestureVolumeUp.
  ///
  /// In es, this message translates to:
  /// **'o sube el volumen'**
  String get chronoGestureVolumeUp;

  /// No description provided for @chronoGestureVolumeDown.
  ///
  /// In es, this message translates to:
  /// **'o baja el volumen'**
  String get chronoGestureVolumeDown;

  /// No description provided for @chronoLapsToWire.
  ///
  /// In es, this message translates to:
  /// **'{laps, plural, =0{en la raya} =1{1 lapso hasta la raya} other{{laps} lapsos hasta la raya}}'**
  String chronoLapsToWire(int laps);

  /// No description provided for @chronoLapsMax.
  ///
  /// In es, this message translates to:
  /// **'hasta {laps} lapsos'**
  String chronoLapsMax(int laps);

  /// No description provided for @chronoLapOf.
  ///
  /// In es, this message translates to:
  /// **'Lapso {lap} de {max}'**
  String chronoLapOf(int lap, int max);

  /// No description provided for @chronoStoppedAt.
  ///
  /// In es, this message translates to:
  /// **'Detenido en {time}'**
  String chronoStoppedAt(String time);

  /// No description provided for @chronoStopped.
  ///
  /// In es, this message translates to:
  /// **'Detenido'**
  String get chronoStopped;

  /// No description provided for @chronoFinished.
  ///
  /// In es, this message translates to:
  /// **'Terminado'**
  String get chronoFinished;

  /// No description provided for @chronoTraceLabel.
  ///
  /// In es, this message translates to:
  /// **'Trazado'**
  String get chronoTraceLabel;

  /// No description provided for @chronoPickColorTitle.
  ///
  /// In es, this message translates to:
  /// **'El color del trazado'**
  String get chronoPickColorTitle;

  /// No description provided for @chronoPickSurfaceTitle.
  ///
  /// In es, this message translates to:
  /// **'La superficie'**
  String get chronoPickSurfaceTitle;

  /// No description provided for @chronoHorsesTitle.
  ///
  /// In es, this message translates to:
  /// **'Caballos del trabajo'**
  String get chronoHorsesTitle;

  /// No description provided for @chronoHorsesHint.
  ///
  /// In es, this message translates to:
  /// **'Hasta {max} · un trabajo por caballo'**
  String chronoHorsesHint(int max);

  /// No description provided for @chronoNoHorseHint.
  ///
  /// In es, this message translates to:
  /// **'Solo lo ves tú; se le asigna después'**
  String get chronoNoHorseHint;

  /// No description provided for @chronoHorsesDone.
  ///
  /// In es, this message translates to:
  /// **'Listo · {count}'**
  String chronoHorsesDone(int count);

  /// No description provided for @chronoHorsesMax.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} caballos por trabajo'**
  String chronoHorsesMax(int max);

  /// No description provided for @chronoDistanceTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué distancia hizo?'**
  String get chronoDistanceTitle;

  /// No description provided for @chronoDistanceHint.
  ///
  /// In es, this message translates to:
  /// **'Tomaste {laps, plural, =1{1 lapso} other{{laps} lapsos}}; la salida pide {expected}.'**
  String chronoDistanceHint(int laps, int expected);

  /// No description provided for @chronoDistanceOption.
  ///
  /// In es, this message translates to:
  /// **'{furlongs, plural, =1{1 furlong} other{{furlongs} furlongs}}'**
  String chronoDistanceOption(int furlongs);

  /// No description provided for @chronoDistanceStart.
  ///
  /// In es, this message translates to:
  /// **'la de la salida'**
  String get chronoDistanceStart;

  /// No description provided for @chronoDistancePerLap.
  ///
  /// In es, this message translates to:
  /// **'un furlong por lapso'**
  String get chronoDistancePerLap;

  /// No description provided for @chronoWorkoutSaved.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Trabajo guardado} other{{count} trabajos guardados}}'**
  String chronoWorkoutSaved(int count);

  /// No description provided for @chronoView.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get chronoView;

  /// No description provided for @legacyRecovered.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Recuperamos 1 trabajo de este teléfono} other{Recuperamos {count} trabajos de este teléfono}}'**
  String legacyRecovered(int count);

  /// No description provided for @chronoExitTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Guardar el trabajo?'**
  String get chronoExitTitle;

  /// No description provided for @chronoExitBody.
  ///
  /// In es, this message translates to:
  /// **'Si sales sin guardar, estos tiempos se pierden.'**
  String get chronoExitBody;

  /// No description provided for @chronoExitSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar y salir'**
  String get chronoExitSave;

  /// No description provided for @chronoExitDiscard.
  ///
  /// In es, this message translates to:
  /// **'Salir sin guardar'**
  String get chronoExitDiscard;

  /// No description provided for @chronoLapsN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 lapso} other{{count} lapsos}}'**
  String chronoLapsN(int count);

  /// No description provided for @chronoResumeTitle.
  ///
  /// In es, this message translates to:
  /// **'Quedó un trabajo corriendo'**
  String get chronoResumeTitle;

  /// No description provided for @chronoResumeStartedAt.
  ///
  /// In es, this message translates to:
  /// **'arrancó a las {time}'**
  String chronoResumeStartedAt(String time);

  /// No description provided for @chronoResumeBody.
  ///
  /// In es, this message translates to:
  /// **'La app se cerró mientras cronometrabas. Los lapsos que marcaste están a salvo.'**
  String get chronoResumeBody;

  /// No description provided for @chronoResumeLate.
  ///
  /// In es, this message translates to:
  /// **'Pasaron más de 10 minutos: ya no se puede retomar, pero puedes guardar lo que marcaste.'**
  String get chronoResumeLate;

  /// No description provided for @chronoResume.
  ///
  /// In es, this message translates to:
  /// **'Retomar'**
  String get chronoResume;

  /// No description provided for @chronoResumeSave.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Guardar el lapso} other{Guardar los {count} lapsos}}'**
  String chronoResumeSave(int count);

  /// No description provided for @chronoResumeDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get chronoResumeDiscard;

  /// No description provided for @chronoResumeDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Trabajo descartado'**
  String get chronoResumeDiscarded;

  /// No description provided for @chronoStartAtWire.
  ///
  /// In es, this message translates to:
  /// **'En la raya'**
  String get chronoStartAtWire;

  /// No description provided for @chronoTrackWire.
  ///
  /// In es, this message translates to:
  /// **'Raya'**
  String get chronoTrackWire;

  /// El código de clima que manda el API (GET /weather), con la tabla de la 1.0.
  ///
  /// In es, this message translates to:
  /// **'{code, select, thunderstorm{tormenta eléctrica} drizzle{llovizna} lightRain{lluvia ligera} sleet{aguanieve} rain{lluvia} snow{nieve} mist{neblina} fog{niebla} windy{ventoso} clear{despejado} partlyCloudy{parcialmente nublado} cloudy{nublado} overcast{cubierto} other{sin dato}}'**
  String chronoWeatherCondition(String code);

  /// El rumbo del viento que manda el API, en 8 puntos.
  ///
  /// In es, this message translates to:
  /// **'{direction, select, N{N} NE{NE} E{E} SE{SE} S{S} SW{SO} W{O} NW{NO} other{—}}'**
  String chronoWindDirection(String direction);

  /// No description provided for @workoutsTitle.
  ///
  /// In es, this message translates to:
  /// **'Trabajos'**
  String get workoutsTitle;

  /// No description provided for @workoutsFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get workoutsFilters;

  /// No description provided for @workoutsHelp.
  ///
  /// In es, this message translates to:
  /// **'Ayuda de Trabajos'**
  String get workoutsHelp;

  /// No description provided for @workoutsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay trabajos'**
  String get workoutsEmpty;

  /// No description provided for @workoutsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Los trabajos que cronometres aparecen aquí, del más nuevo al más viejo.'**
  String get workoutsEmptyBody;

  /// No description provided for @workoutsEmptyFiltered.
  ///
  /// In es, this message translates to:
  /// **'Ningún trabajo con estos filtros'**
  String get workoutsEmptyFiltered;

  /// No description provided for @workoutsClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get workoutsClearFilters;

  /// No description provided for @workoutTabWork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get workoutTabWork;

  /// No description provided for @workoutTabGallery.
  ///
  /// In es, this message translates to:
  /// **'Galería · {count}'**
  String workoutTabGallery(int count);

  /// No description provided for @workoutTabData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get workoutTabData;

  /// No description provided for @galleryOpenFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el archivo.'**
  String get galleryOpenFailed;

  /// No description provided for @workoutDistanceValue.
  ///
  /// In es, this message translates to:
  /// **'Distancia {start}'**
  String workoutDistanceValue(String start);

  /// No description provided for @workoutLapsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 lapso} other{{count} lapsos}}'**
  String workoutLapsCount(int count);

  /// No description provided for @workoutNoLaps.
  ///
  /// In es, this message translates to:
  /// **'Este trabajo no tiene lapsos.'**
  String get workoutNoLaps;

  /// No description provided for @lapsHeaderLap.
  ///
  /// In es, this message translates to:
  /// **'Lapso'**
  String get lapsHeaderLap;

  /// No description provided for @lapsHeaderPartial.
  ///
  /// In es, this message translates to:
  /// **'Parcial'**
  String get lapsHeaderPartial;

  /// No description provided for @lapsHeaderTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get lapsHeaderTotal;

  /// No description provided for @lapsHeaderMph.
  ///
  /// In es, this message translates to:
  /// **'mph'**
  String get lapsHeaderMph;

  /// No description provided for @pagerPrevious.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get pagerPrevious;

  /// No description provided for @pagerNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get pagerNext;

  /// No description provided for @pagerCount.
  ///
  /// In es, this message translates to:
  /// **'{index} de {total}'**
  String pagerCount(int index, int total);

  /// No description provided for @workoutToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get workoutToday;

  /// No description provided for @workoutYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get workoutYesterday;

  /// No description provided for @workoutDateTime.
  ///
  /// In es, this message translates to:
  /// **'{date} · {time}'**
  String workoutDateTime(String date, String time);

  /// No description provided for @workoutShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir el trabajo'**
  String get workoutShare;

  /// No description provided for @workoutAssign.
  ///
  /// In es, this message translates to:
  /// **'Asignar'**
  String get workoutAssign;

  /// No description provided for @workoutOpenHorse.
  ///
  /// In es, this message translates to:
  /// **'Abrir la ficha de {name}'**
  String workoutOpenHorse(String name);

  /// No description provided for @workoutFavorite.
  ///
  /// In es, this message translates to:
  /// **'Favorito'**
  String get workoutFavorite;

  /// No description provided for @workoutPendingBadge.
  ///
  /// In es, this message translates to:
  /// **'Por subir'**
  String get workoutPendingBadge;

  /// No description provided for @workoutSession.
  ///
  /// In es, this message translates to:
  /// **'Sesión · {count} caballos'**
  String workoutSession(int count);

  /// No description provided for @workoutSessionTitle.
  ///
  /// In es, this message translates to:
  /// **'Sesión compartida ({count})'**
  String workoutSessionTitle(int count);

  /// No description provided for @workoutSessionBody.
  ///
  /// In es, this message translates to:
  /// **'Cronometrados juntos · {date}'**
  String workoutSessionBody(String date);

  /// No description provided for @workoutBlockedSince.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado desde el {date}: ves los trabajos hasta esa fecha, sin cambios.'**
  String workoutBlockedSince(String date);

  /// No description provided for @galleryAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get galleryAdd;

  /// No description provided for @galleryAddTitle.
  ///
  /// In es, this message translates to:
  /// **'Agregar a la galería'**
  String get galleryAddTitle;

  /// No description provided for @galleryAddHint.
  ///
  /// In es, this message translates to:
  /// **'Se guarda primero en el teléfono y sube solo.'**
  String get galleryAddHint;

  /// No description provided for @galleryTakePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get galleryTakePhoto;

  /// No description provided for @galleryRecordVideo.
  ///
  /// In es, this message translates to:
  /// **'Grabar video'**
  String get galleryRecordVideo;

  /// No description provided for @galleryFromPhone.
  ///
  /// In es, this message translates to:
  /// **'Elegir del teléfono'**
  String get galleryFromPhone;

  /// No description provided for @galleryWhoSees.
  ///
  /// In es, this message translates to:
  /// **'¿QUIÉN LO VE?'**
  String get galleryWhoSees;

  /// No description provided for @galleryAudienceHint.
  ///
  /// In es, this message translates to:
  /// **'Equipo: quienes tienen acceso al caballo. Público: además, quien reciba el enlace del trabajo.'**
  String get galleryAudienceHint;

  /// No description provided for @galleryAdded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Archivo agregado. Sube solo.} other{{count} archivos agregados. Suben solos.}}'**
  String galleryAdded(int count);

  /// No description provided for @galleryRejected.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Un archivo no se agregó: no es foto ni video, o pasa del tope (fotos 25 MB, videos 500 MB).} other{{count} archivos no se agregaron: no son fotos ni videos, o pasan del tope (fotos 25 MB, videos 500 MB).}}'**
  String galleryRejected(int count);

  /// No description provided for @galleryDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar este archivo?'**
  String get galleryDeleteTitle;

  /// No description provided for @galleryDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Se quita de la galería del trabajo para todos.'**
  String get galleryDeleteBody;

  /// No description provided for @galleryDelete.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get galleryDelete;

  /// No description provided for @galleryRemoved.
  ///
  /// In es, this message translates to:
  /// **'Archivo quitado.'**
  String get galleryRemoved;

  /// No description provided for @galleryUploading.
  ///
  /// In es, this message translates to:
  /// **'Subiendo'**
  String get galleryUploading;

  /// No description provided for @galleryNotUploaded.
  ///
  /// In es, this message translates to:
  /// **'Sin subir'**
  String get galleryNotUploaded;

  /// No description provided for @galleryNotUploadedHint.
  ///
  /// In es, this message translates to:
  /// **'sube solo con señal'**
  String get galleryNotUploadedHint;

  /// No description provided for @galleryWaitWifi.
  ///
  /// In es, this message translates to:
  /// **'{size} · espera el Wi-Fi'**
  String galleryWaitWifi(String size);

  /// No description provided for @galleryUploadNow.
  ///
  /// In es, this message translates to:
  /// **'Subir ahora'**
  String get galleryUploadNow;

  /// No description provided for @galleryQueue.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 archivo por subir} other{{count} archivos por subir}}'**
  String galleryQueue(int count);

  /// No description provided for @galleryQueueWifi.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 espera el Wi-Fi} other{{count} esperan el Wi-Fi}}'**
  String galleryQueueWifi(int count);

  /// No description provided for @galleryGrid.
  ///
  /// In es, this message translates to:
  /// **'Cuadrícula'**
  String get galleryGrid;

  /// No description provided for @galleryList.
  ///
  /// In es, this message translates to:
  /// **'Lista'**
  String get galleryList;

  /// No description provided for @galleryAll.
  ///
  /// In es, this message translates to:
  /// **'Todo {count}'**
  String galleryAll(int count);

  /// No description provided for @galleryPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos {count}'**
  String galleryPhotos(int count);

  /// No description provided for @galleryVideos.
  ///
  /// In es, this message translates to:
  /// **'Videos {count}'**
  String galleryVideos(int count);

  /// No description provided for @galleryAudios.
  ///
  /// In es, this message translates to:
  /// **'Audios {count}'**
  String galleryAudios(int count);

  /// No description provided for @galleryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Este trabajo no tiene archivos.'**
  String get galleryEmpty;

  /// No description provided for @galleryAudioDuring.
  ///
  /// In es, this message translates to:
  /// **'Durante el trabajo'**
  String get galleryAudioDuring;

  /// No description provided for @galleryAudioAfter.
  ///
  /// In es, this message translates to:
  /// **'Después del trabajo'**
  String get galleryAudioAfter;

  /// No description provided for @galleryVoiceNote.
  ///
  /// In es, this message translates to:
  /// **'Nota {index}'**
  String galleryVoiceNote(int index);

  /// No description provided for @galleryOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir el archivo'**
  String get galleryOpen;

  /// No description provided for @audiencePublic.
  ///
  /// In es, this message translates to:
  /// **'Público'**
  String get audiencePublic;

  /// No description provided for @audienceTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get audienceTeam;

  /// No description provided for @audiencePrivate.
  ///
  /// In es, this message translates to:
  /// **'Privado'**
  String get audiencePrivate;

  /// No description provided for @weatherTitle.
  ///
  /// In es, this message translates to:
  /// **'Clima al tomarlo'**
  String get weatherTitle;

  /// No description provided for @weatherNone.
  ///
  /// In es, this message translates to:
  /// **'Este trabajo no tiene datos del clima.'**
  String get weatherNone;

  /// No description provided for @weatherTemperature.
  ///
  /// In es, this message translates to:
  /// **'Temperatura'**
  String get weatherTemperature;

  /// No description provided for @weatherHumidity.
  ///
  /// In es, this message translates to:
  /// **'Humedad'**
  String get weatherHumidity;

  /// No description provided for @weatherWind.
  ///
  /// In es, this message translates to:
  /// **'Viento'**
  String get weatherWind;

  /// No description provided for @weatherTime.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get weatherTime;

  /// No description provided for @workoutFieldDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get workoutFieldDistance;

  /// No description provided for @workoutFieldSurface.
  ///
  /// In es, this message translates to:
  /// **'Superficie'**
  String get workoutFieldSurface;

  /// No description provided for @workoutFieldCondition.
  ///
  /// In es, this message translates to:
  /// **'Condición'**
  String get workoutFieldCondition;

  /// No description provided for @workoutFieldType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get workoutFieldType;

  /// No description provided for @workoutFieldColor.
  ///
  /// In es, this message translates to:
  /// **'Color del trazo'**
  String get workoutFieldColor;

  /// No description provided for @workoutFieldTrainer.
  ///
  /// In es, this message translates to:
  /// **'Entrenador'**
  String get workoutFieldTrainer;

  /// No description provided for @workoutFieldJockey.
  ///
  /// In es, this message translates to:
  /// **'Jinete'**
  String get workoutFieldJockey;

  /// No description provided for @workoutFieldRacecourse.
  ///
  /// In es, this message translates to:
  /// **'Hipódromo'**
  String get workoutFieldRacecourse;

  /// No description provided for @workoutColorHint.
  ///
  /// In es, this message translates to:
  /// **'El color de la ruta en la pista.'**
  String get workoutColorHint;

  /// No description provided for @workoutSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado'**
  String get workoutSaved;

  /// No description provided for @workoutSavedPending.
  ///
  /// In es, this message translates to:
  /// **'Guardado en el teléfono; se sube al volver la señal'**
  String get workoutSavedPending;

  /// No description provided for @commentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Comentarios'**
  String get commentsTitle;

  /// No description provided for @commentYours.
  ///
  /// In es, this message translates to:
  /// **'Tu comentario'**
  String get commentYours;

  /// No description provided for @commentOnlyMe.
  ///
  /// In es, this message translates to:
  /// **'Solo yo'**
  String get commentOnlyMe;

  /// No description provided for @commentVisible.
  ///
  /// In es, this message translates to:
  /// **'Visible'**
  String get commentVisible;

  /// No description provided for @commentVisibleSwitch.
  ///
  /// In es, this message translates to:
  /// **'Visible para todos'**
  String get commentVisibleSwitch;

  /// No description provided for @commentVisibleHint.
  ///
  /// In es, this message translates to:
  /// **'Apagado: solo tú lo ves'**
  String get commentVisibleHint;

  /// No description provided for @commentAdd.
  ///
  /// In es, this message translates to:
  /// **'Escribir un comentario'**
  String get commentAdd;

  /// No description provided for @commentField.
  ///
  /// In es, this message translates to:
  /// **'Comentario'**
  String get commentField;

  /// No description provided for @commentSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get commentSave;

  /// No description provided for @commentDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar mi comentario'**
  String get commentDelete;

  /// No description provided for @commentSaved.
  ///
  /// In es, this message translates to:
  /// **'Comentario guardado'**
  String get commentSaved;

  /// No description provided for @commentDeleted.
  ///
  /// In es, this message translates to:
  /// **'Comentario borrado'**
  String get commentDeleted;

  /// No description provided for @workoutDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar trabajo'**
  String get workoutDelete;

  /// No description provided for @workoutDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este trabajo?'**
  String get workoutDeleteTitle;

  /// No description provided for @workoutDeleteMessage.
  ///
  /// In es, this message translates to:
  /// **'Se borra en tus equipos y en la nube, con sus lapsos y archivos.'**
  String get workoutDeleteMessage;

  /// No description provided for @workoutDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get workoutDeleteConfirm;

  /// No description provided for @workoutDeleted.
  ///
  /// In es, this message translates to:
  /// **'Trabajo eliminado'**
  String get workoutDeleted;

  /// No description provided for @shareBasic.
  ///
  /// In es, this message translates to:
  /// **'Información básica'**
  String get shareBasic;

  /// No description provided for @shareBasicHint.
  ///
  /// In es, this message translates to:
  /// **'Caballo, tiempos, lapsos y pista'**
  String get shareBasicHint;

  /// No description provided for @shareMore.
  ///
  /// In es, this message translates to:
  /// **'Más información'**
  String get shareMore;

  /// No description provided for @shareMoreHint.
  ///
  /// In es, this message translates to:
  /// **'Entrenador, jinete, tipo e hipódromo'**
  String get shareMoreHint;

  /// No description provided for @sharePhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos públicas ({count})'**
  String sharePhotos(int count);

  /// No description provided for @shareVideos.
  ///
  /// In es, this message translates to:
  /// **'Videos públicos ({count})'**
  String shareVideos(int count);

  /// No description provided for @shareAudios.
  ///
  /// In es, this message translates to:
  /// **'Notas de voz públicas ({count})'**
  String shareAudios(int count);

  /// No description provided for @shareNote.
  ///
  /// In es, this message translates to:
  /// **'Lo de equipo y lo privado nunca va por el enlace. El enlace se reutiliza.'**
  String get shareNote;

  /// No description provided for @shareCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get shareCopy;

  /// No description provided for @shareSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get shareSend;

  /// No description provided for @shareCopied.
  ///
  /// In es, this message translates to:
  /// **'Enlace copiado'**
  String get shareCopied;

  /// No description provided for @shareNeedsNetwork.
  ///
  /// In es, this message translates to:
  /// **'Compartir necesita conexión.'**
  String get shareNeedsNetwork;

  /// No description provided for @shareWorkoutText.
  ///
  /// In es, this message translates to:
  /// **'{horse} · {date} · {time}'**
  String shareWorkoutText(String horse, String date, String time);

  /// No description provided for @filterTitle.
  ///
  /// In es, this message translates to:
  /// **'Filtrar trabajos'**
  String get filterTitle;

  /// No description provided for @filterHint.
  ///
  /// In es, this message translates to:
  /// **'Se combinan entre sí'**
  String get filterHint;

  /// No description provided for @filterHorse.
  ///
  /// In es, this message translates to:
  /// **'Caballo'**
  String get filterHorse;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterAll;

  /// No description provided for @filterAllFem.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filterAllFem;

  /// No description provided for @filterPick.
  ///
  /// In es, this message translates to:
  /// **'Elegir…'**
  String get filterPick;

  /// No description provided for @filterDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get filterDistance;

  /// No description provided for @filterShort.
  ///
  /// In es, this message translates to:
  /// **'Corta 1-3F'**
  String get filterShort;

  /// No description provided for @filterMiddle.
  ///
  /// In es, this message translates to:
  /// **'Media 4-6F'**
  String get filterMiddle;

  /// No description provided for @filterGates.
  ///
  /// In es, this message translates to:
  /// **'Gate A/B'**
  String get filterGates;

  /// No description provided for @filterDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get filterDate;

  /// No description provided for @filterAlways.
  ///
  /// In es, this message translates to:
  /// **'Siempre'**
  String get filterAlways;

  /// No description provided for @filterDays.
  ///
  /// In es, this message translates to:
  /// **'{count} días'**
  String filterDays(int count);

  /// No description provided for @filterClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get filterClear;

  /// No description provided for @filterApply.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ningún trabajo} =1{Ver 1 trabajo} other{Ver {count} trabajos}}'**
  String filterApply(int count);

  /// No description provided for @assignTitle.
  ///
  /// In es, this message translates to:
  /// **'Asignar caballo'**
  String get assignTitle;

  /// No description provided for @assignHint.
  ///
  /// In es, this message translates to:
  /// **'Tus caballos donde puedes cronometrar'**
  String get assignHint;

  /// No description provided for @assignSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar caballo'**
  String get assignSearch;

  /// No description provided for @assignCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear caballo'**
  String get assignCreate;

  /// No description provided for @assignNone.
  ///
  /// In es, this message translates to:
  /// **'No tienes caballos donde cronometrar.'**
  String get assignNone;

  /// No description provided for @assignDone.
  ///
  /// In es, this message translates to:
  /// **'Caballo asignado'**
  String get assignDone;

  /// No description provided for @assignCreatedDone.
  ///
  /// In es, this message translates to:
  /// **'Caballo creado y asignado'**
  String get assignCreatedDone;

  /// No description provided for @workoutFieldHorse.
  ///
  /// In es, this message translates to:
  /// **'Caballo'**
  String get workoutFieldHorse;

  /// No description provided for @assignCurrent.
  ///
  /// In es, this message translates to:
  /// **'Actual'**
  String get assignCurrent;

  /// No description provided for @changeHorseTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar caballo'**
  String get changeHorseTitle;

  /// No description provided for @changeHorseConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Pasar el trabajo a {horse}?'**
  String changeHorseConfirmTitle(String horse);

  /// No description provided for @changeHorseNow.
  ///
  /// In es, this message translates to:
  /// **'hoy en {horse}'**
  String changeHorseNow(String horse);

  /// No description provided for @changeHorseLosingLabel.
  ///
  /// In es, this message translates to:
  /// **'Dejarán de verlo:'**
  String get changeHorseLosingLabel;

  /// No description provided for @changeHorseLosingNames.
  ///
  /// In es, this message translates to:
  /// **'{names}. Están en {from} y no en {to}.'**
  String changeHorseLosingNames(String names, String from, String to);

  /// No description provided for @changeHorseLosingCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 usuario de {from} que no está en {to}.} other{{count} usuarios de {from} que no están en {to}.}}'**
  String changeHorseLosingCount(int count, String from, String to);

  /// No description provided for @changeHorseLosingGeneral.
  ///
  /// In es, this message translates to:
  /// **'los usuarios de {from} que no están en {to}.'**
  String changeHorseLosingGeneral(String from, String to);

  /// No description provided for @changeHorseLosingNone.
  ///
  /// In es, this message translates to:
  /// **'nadie: todos los de {from} están en {to}.'**
  String changeHorseLosingNone(String from, String to);

  /// No description provided for @changeHorseGainingLabel.
  ///
  /// In es, this message translates to:
  /// **'Lo verán'**
  String get changeHorseGainingLabel;

  /// No description provided for @changeHorseGaining.
  ///
  /// In es, this message translates to:
  /// **'los usuarios de {horse}.'**
  String changeHorseGaining(String horse);

  /// No description provided for @changeHorseTravels.
  ///
  /// In es, this message translates to:
  /// **'Sus lapsos, comentarios y archivos van con el trabajo.'**
  String get changeHorseTravels;

  /// No description provided for @changeHorseOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin señal: se guarda en el teléfono y sube solo.'**
  String get changeHorseOffline;

  /// No description provided for @changeHorseDone.
  ///
  /// In es, this message translates to:
  /// **'Caballo cambiado: {horse}'**
  String changeHorseDone(String horse);

  /// No description provided for @namesAnd.
  ///
  /// In es, this message translates to:
  /// **'{first} y {last}'**
  String namesAnd(String first, String last);

  /// No description provided for @namesMore.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 más} other{{count} más}}'**
  String namesMore(int count);

  /// No description provided for @workoutsOpen.
  ///
  /// In es, this message translates to:
  /// **'Trabajos'**
  String get workoutsOpen;

  /// No description provided for @horseSeeWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Ver sus trabajos'**
  String get horseSeeWorkouts;

  /// No description provided for @videoExitFullScreen.
  ///
  /// In es, this message translates to:
  /// **'Salir de pantalla completa'**
  String get videoExitFullScreen;

  /// No description provided for @videoFullScreen.
  ///
  /// In es, this message translates to:
  /// **'Pantalla completa'**
  String get videoFullScreen;

  /// No description provided for @videoLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reproducir el video.'**
  String get videoLoadFailed;

  /// No description provided for @videoMute.
  ///
  /// In es, this message translates to:
  /// **'Sin sonido'**
  String get videoMute;

  /// No description provided for @videoUnmute.
  ///
  /// In es, this message translates to:
  /// **'Con sonido'**
  String get videoUnmute;

  /// No description provided for @videoPause.
  ///
  /// In es, this message translates to:
  /// **'Pausa'**
  String get videoPause;

  /// No description provided for @videoPlay.
  ///
  /// In es, this message translates to:
  /// **'Reproducir'**
  String get videoPlay;

  /// No description provided for @videoPosition.
  ///
  /// In es, this message translates to:
  /// **'Posición del video'**
  String get videoPosition;

  /// No description provided for @videoRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get videoRetry;

  /// No description provided for @videoSpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get videoSpeed;

  /// No description provided for @videoSpeedHint.
  ///
  /// In es, this message translates to:
  /// **'Más lento para ver cada paso.'**
  String get videoSpeedHint;

  /// No description provided for @videoSpeedNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get videoSpeedNormal;

  /// No description provided for @videoStepBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás un instante'**
  String get videoStepBack;

  /// No description provided for @videoStepForward.
  ///
  /// In es, this message translates to:
  /// **'Adelante un instante'**
  String get videoStepForward;

  /// No description provided for @videoUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este video está en un formato que el teléfono no reproduce.'**
  String get videoUnsupported;

  /// No description provided for @checkCurrent.
  ///
  /// In es, this message translates to:
  /// **'actual'**
  String get checkCurrent;

  /// No description provided for @docOpenInBrowser.
  ///
  /// In es, this message translates to:
  /// **'Abrir en el navegador'**
  String get docOpenInBrowser;

  /// No description provided for @viewerShareFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo compartir el archivo.'**
  String get viewerShareFailed;

  /// No description provided for @voicePlayFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reproducir este audio.'**
  String get voicePlayFailed;

  /// No description provided for @galleryRecordVoice.
  ///
  /// In es, this message translates to:
  /// **'Grabar nota de voz'**
  String get galleryRecordVoice;

  /// No description provided for @voiceRecording.
  ///
  /// In es, this message translates to:
  /// **'Grabando'**
  String get voiceRecording;

  /// No description provided for @voiceRecordingHint.
  ///
  /// In es, this message translates to:
  /// **'Toca el botón o «Listo» para terminar. Si entra una llamada, se guarda lo grabado hasta ahí.'**
  String get voiceRecordingHint;

  /// No description provided for @voiceStop.
  ///
  /// In es, this message translates to:
  /// **'Terminar de grabar'**
  String get voiceStop;

  /// No description provided for @voiceDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get voiceDiscard;

  /// No description provided for @voiceDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get voiceDone;

  /// No description provided for @voiceOfMax.
  ///
  /// In es, this message translates to:
  /// **'de {max}'**
  String voiceOfMax(String max);

  /// No description provided for @voiceMicTitle.
  ///
  /// In es, this message translates to:
  /// **'Falta el micrófono'**
  String get voiceMicTitle;

  /// No description provided for @voiceMicHint.
  ///
  /// In es, this message translates to:
  /// **'Para grabar notas de voz, Equitime Chronometer necesita usar el micrófono. Puedes darle permiso en los ajustes del teléfono.'**
  String get voiceMicHint;

  /// No description provided for @voiceOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get voiceOpenSettings;

  /// No description provided for @voiceStartFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo empezar a grabar. Prueba de nuevo.'**
  String get voiceStartFailed;

  /// No description provided for @voiceLimitReached.
  ///
  /// In es, this message translates to:
  /// **'La nota llegó a 10 minutos y se guardó.'**
  String get voiceLimitReached;

  /// No description provided for @voiceSaved.
  ///
  /// In es, this message translates to:
  /// **'Nota de voz guardada.'**
  String get voiceSaved;

  /// No description provided for @voiceDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Nota de voz descartada.'**
  String get voiceDiscarded;

  /// No description provided for @viewerShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get viewerShare;

  /// No description provided for @filterHorses.
  ///
  /// In es, this message translates to:
  /// **'Caballos'**
  String get filterHorses;

  /// No description provided for @filterHorsesHint.
  ///
  /// In es, this message translates to:
  /// **'Marca los que quieres ver. Pasan los trabajos de cualquiera de ellos.'**
  String get filterHorsesHint;

  /// No description provided for @filterHorsesDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Listo} other{Listo ({count})}}'**
  String filterHorsesDone(int count);

  /// No description provided for @galleryPhoto.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get galleryPhoto;

  /// No description provided for @galleryVideo.
  ///
  /// In es, this message translates to:
  /// **'Video'**
  String get galleryVideo;

  /// No description provided for @errorWorkoutNotFound.
  ///
  /// In es, this message translates to:
  /// **'Este trabajo todavía no está en la nube, o ya no existe. Si lo acabas de hacer, espera a que suba.'**
  String get errorWorkoutNotFound;

  /// No description provided for @errorForbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para hacer esto con este trabajo.'**
  String get errorForbidden;

  /// No description provided for @errorAccessBlocked.
  ///
  /// In es, this message translates to:
  /// **'Tu acceso a este caballo está bloqueado.'**
  String get errorAccessBlocked;

  /// No description provided for @errorSessionCheck.
  ///
  /// In es, this message translates to:
  /// **'No se pudo confirmar tu sesión con la nube. Intenta otra vez en un momento.'**
  String get errorSessionCheck;

  /// No description provided for @horseStatWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Trabajos'**
  String get horseStatWorkouts;

  /// No description provided for @horseStatLast.
  ///
  /// In es, this message translates to:
  /// **'Último trabajo'**
  String get horseStatLast;

  /// No description provided for @horseStatBest.
  ///
  /// In es, this message translates to:
  /// **'Mejor {distance}'**
  String horseStatBest(String distance);

  /// No description provided for @horseStatNone.
  ///
  /// In es, this message translates to:
  /// **'—'**
  String get horseStatNone;

  /// No description provided for @horseGroupIdentity.
  ///
  /// In es, this message translates to:
  /// **'Identidad'**
  String get horseGroupIdentity;

  /// No description provided for @horseGroupPedigree.
  ///
  /// In es, this message translates to:
  /// **'Pedigrí'**
  String get horseGroupPedigree;

  /// No description provided for @horseGroupMeasures.
  ///
  /// In es, this message translates to:
  /// **'Medidas'**
  String get horseGroupMeasures;

  /// No description provided for @horseFieldWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get horseFieldWeight;

  /// No description provided for @horseFieldHeight.
  ///
  /// In es, this message translates to:
  /// **'Alzada'**
  String get horseFieldHeight;

  /// No description provided for @horseBirthAge.
  ///
  /// In es, this message translates to:
  /// **'{date} · {age}'**
  String horseBirthAge(String date, String age);

  /// No description provided for @horseWorkoutsAll.
  ///
  /// In es, this message translates to:
  /// **'Todos · {count}'**
  String horseWorkoutsAll(int count);

  /// No description provided for @horseWorkoutsWithMedia.
  ///
  /// In es, this message translates to:
  /// **'Con archivos · {count}'**
  String horseWorkoutsWithMedia(int count);

  /// No description provided for @horseWorkoutsNoMedia.
  ///
  /// In es, this message translates to:
  /// **'Ningún trabajo de este caballo tiene archivos.'**
  String get horseWorkoutsNoMedia;

  /// No description provided for @horseScheduledTitle.
  ///
  /// In es, this message translates to:
  /// **'Agendado · {when}'**
  String horseScheduledTitle(String when);

  /// No description provided for @horseWorkoutsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tiene trabajos'**
  String get horseWorkoutsEmptyTitle;

  /// No description provided for @horseWorkoutsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Cronometra su primer trabajo y aparecerá aquí.'**
  String get horseWorkoutsEmptyBody;

  /// No description provided for @horseWorkoutsEmptyGuestTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay trabajos para ver'**
  String get horseWorkoutsEmptyGuestTitle;

  /// No description provided for @horseWorkoutsEmptyGuestBody.
  ///
  /// In es, this message translates to:
  /// **'Aparecerán aquí cuando su Owner o su Trainer los cronometren.'**
  String get horseWorkoutsEmptyGuestBody;

  /// No description provided for @horseWorkoutAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar trabajo'**
  String get horseWorkoutAdd;

  /// No description provided for @horseWorkoutTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get horseWorkoutTotal;

  /// No description provided for @horseWorkoutNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get horseWorkoutNew;

  /// No description provided for @horseWorkoutOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir el trabajo del {when}'**
  String horseWorkoutOpen(String when);

  /// No description provided for @galleryAudio.
  ///
  /// In es, this message translates to:
  /// **'Audio'**
  String get galleryAudio;

  /// No description provided for @workoutPlaceAndHere.
  ///
  /// In es, this message translates to:
  /// **'{place}, hora del lugar ({here} aquí)'**
  String workoutPlaceAndHere(String place, String here);

  /// No description provided for @horseSortLast.
  ///
  /// In es, this message translates to:
  /// **'Último trabajo'**
  String get horseSortLast;

  /// No description provided for @horseSortLastHint.
  ///
  /// In es, this message translates to:
  /// **'El más reciente primero; sin trabajos, al final'**
  String get horseSortLastHint;

  /// No description provided for @horseCardLast.
  ///
  /// In es, this message translates to:
  /// **'Último trabajo: {summary}'**
  String horseCardLast(String summary);

  /// No description provided for @menuOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir el menú'**
  String get menuOpen;

  /// No description provided for @menuBrand.
  ///
  /// In es, this message translates to:
  /// **'EQUITIME'**
  String get menuBrand;

  /// No description provided for @menuViewProfile.
  ///
  /// In es, this message translates to:
  /// **'Ver mi perfil'**
  String get menuViewProfile;

  /// No description provided for @chronometerToolCamera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get chronometerToolCamera;

  /// No description provided for @chronometerToolNote.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get chronometerToolNote;

  /// No description provided for @chronometerToolComment.
  ///
  /// In es, this message translates to:
  /// **'Comentario'**
  String get chronometerToolComment;

  /// No description provided for @chronometerToolSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get chronometerToolSettings;

  /// No description provided for @chronometerToolSoon.
  ///
  /// In es, this message translates to:
  /// **'Llega con el cronómetro'**
  String get chronometerToolSoon;

  /// No description provided for @menuBrandLine.
  ///
  /// In es, this message translates to:
  /// **'CHRONOMETER'**
  String get menuBrandLine;

  /// No description provided for @menuSectionTiming.
  ///
  /// In es, this message translates to:
  /// **'Cronometrar'**
  String get menuSectionTiming;

  /// No description provided for @menuSectionStable.
  ///
  /// In es, this message translates to:
  /// **'Tu cuadra'**
  String get menuSectionStable;

  /// No description provided for @menuHintChronometer.
  ///
  /// In es, this message translates to:
  /// **'Tomar un trabajo'**
  String get menuHintChronometer;

  /// No description provided for @menuHintWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Lo cronometrado, del más reciente'**
  String get menuHintWorkouts;

  /// No description provided for @menuHintHorses.
  ///
  /// In es, this message translates to:
  /// **'Fichas y accesos'**
  String get menuHintHorses;

  /// No description provided for @menuHintTrends.
  ///
  /// In es, this message translates to:
  /// **'Cómo van tus caballos'**
  String get menuHintTrends;

  /// No description provided for @menuHintCalendar.
  ///
  /// In es, this message translates to:
  /// **'Lo programado'**
  String get menuHintCalendar;

  /// No description provided for @menuHintMore.
  ///
  /// In es, this message translates to:
  /// **'Perfil, aparatos y ajustes'**
  String get menuHintMore;

  /// No description provided for @chronoWeatherLoading.
  ///
  /// In es, this message translates to:
  /// **'Buscando el clima…'**
  String get chronoWeatherLoading;

  /// El renglón del clima del cronómetro: se muestra en °F y mph (doc 01, 9-Dic).
  ///
  /// In es, this message translates to:
  /// **'{temperature} °F · {condition} · viento {wind} mph {direction} · humedad {humidity} %'**
  String chronoWeatherLine(String temperature, String condition, String wind, String direction, String humidity);

  /// No description provided for @chronoWeatherDenied.
  ///
  /// In es, this message translates to:
  /// **'Sin clima: falta el permiso de ubicación. Toca para darlo.'**
  String get chronoWeatherDenied;

  /// No description provided for @chronoWeatherServiceOff.
  ///
  /// In es, this message translates to:
  /// **'Sin clima: la ubicación del teléfono está apagada. Toca para encenderla.'**
  String get chronoWeatherServiceOff;

  /// No description provided for @chronoWeatherOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin red: el clima se toma al volver la señal.'**
  String get chronoWeatherOffline;

  /// No description provided for @chronoWeatherUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Clima no disponible por ahora.'**
  String get chronoWeatherUnavailable;

  /// No description provided for @locationAskTitle.
  ///
  /// In es, this message translates to:
  /// **'El clima de cada trabajo'**
  String get locationAskTitle;

  /// No description provided for @locationAskSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con tu ubicación aproximada'**
  String get locationAskSubtitle;

  /// No description provided for @locationAskBody.
  ///
  /// In es, this message translates to:
  /// **'Para guardar con cada trabajo la temperatura, el viento y la humedad de la pista, la app necesita saber más o menos dónde estás (en un radio de 1 km). Tu ubicación no se guarda: solo el clima.'**
  String get locationAskBody;

  /// No description provided for @locationAskAllow.
  ///
  /// In es, this message translates to:
  /// **'Permitir ubicación'**
  String get locationAskAllow;

  /// No description provided for @locationAskLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get locationAskLater;

  /// No description provided for @permGranted.
  ///
  /// In es, this message translates to:
  /// **'Permitido'**
  String get permGranted;

  /// No description provided for @permDenied.
  ///
  /// In es, this message translates to:
  /// **'Negado'**
  String get permDenied;

  /// No description provided for @chronoNoteStop.
  ///
  /// In es, this message translates to:
  /// **'Detener nota'**
  String get chronoNoteStop;

  /// No description provided for @chronoNoteRecording.
  ///
  /// In es, this message translates to:
  /// **'Grabando nota · {time}'**
  String chronoNoteRecording(String time);

  /// No description provided for @chronoNoteKept.
  ///
  /// In es, this message translates to:
  /// **'Nota lista: se guarda con el trabajo.'**
  String get chronoNoteKept;

  /// No description provided for @chronoNoteDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Nota descartada.'**
  String get chronoNoteDiscarded;

  /// No description provided for @chronoNoteMicMissing.
  ///
  /// In es, this message translates to:
  /// **'Falta el permiso del micrófono.'**
  String get chronoNoteMicMissing;

  /// No description provided for @chronoCommentWith.
  ///
  /// In es, this message translates to:
  /// **'{horses} · se guarda con el trabajo'**
  String chronoCommentWith(String horses);

  /// No description provided for @chronoCommentSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar comentario'**
  String get chronoCommentSave;

  /// No description provided for @chronoCommentRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar comentario'**
  String get chronoCommentRemove;

  /// No description provided for @chronoCommentKept.
  ///
  /// In es, this message translates to:
  /// **'Comentario listo: se guarda con el trabajo.'**
  String get chronoCommentKept;

  /// No description provided for @chronoCommentRemoved.
  ///
  /// In es, this message translates to:
  /// **'Comentario quitado.'**
  String get chronoCommentRemoved;

  /// No description provided for @chronoNotesN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 nota} other{{count} notas}}'**
  String chronoNotesN(int count);

  /// No description provided for @chronoWithComment.
  ///
  /// In es, this message translates to:
  /// **'con comentario'**
  String get chronoWithComment;

  /// No description provided for @chronoMediaN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 foto o video} other{{count} fotos y videos}}'**
  String chronoMediaN(int count);

  /// No description provided for @chronoRecordStop.
  ///
  /// In es, this message translates to:
  /// **'Detener la grabación'**
  String get chronoRecordStop;

  /// No description provided for @chronoCameraClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la cámara'**
  String get chronoCameraClose;

  /// No description provided for @chronoRecord.
  ///
  /// In es, this message translates to:
  /// **'Grabar video'**
  String get chronoRecord;

  /// No description provided for @chronoCameraPhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get chronoCameraPhoto;

  /// No description provided for @chronoRecordAudioOn.
  ///
  /// In es, this message translates to:
  /// **'Con tu voz'**
  String get chronoRecordAudioOn;

  /// No description provided for @chronoRecordAudioOff.
  ///
  /// In es, this message translates to:
  /// **'Sin tu voz'**
  String get chronoRecordAudioOff;

  /// No description provided for @chronoZoomPrecise.
  ///
  /// In es, this message translates to:
  /// **'Preciso'**
  String get chronoZoomPrecise;

  /// No description provided for @chronoZoomPowerful.
  ///
  /// In es, this message translates to:
  /// **'Potente'**
  String get chronoZoomPowerful;

  /// No description provided for @chronoVideoSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando el video…'**
  String get chronoVideoSaving;

  /// No description provided for @chronoCameraIntroTitle.
  ///
  /// In es, this message translates to:
  /// **'Usar la cámara'**
  String get chronoCameraIntroTitle;

  /// No description provided for @chronoCameraIntroBody.
  ///
  /// In es, this message translates to:
  /// **'Para fotografiar y filmar el trabajo con el cronómetro encima. A continuación el teléfono te pedirá permiso para usar la cámara y, en Android, el audio, para que los sonidos del cronómetro queden en el video.'**
  String get chronoCameraIntroBody;

  /// No description provided for @chronoCameraContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get chronoCameraContinue;

  /// No description provided for @chronoCameraUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la cámara.'**
  String get chronoCameraUnavailable;

  /// No description provided for @chronoCameraDeniedTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin acceso a la cámara'**
  String get chronoCameraDeniedTitle;

  /// No description provided for @chronoCameraDeniedBody.
  ///
  /// In es, this message translates to:
  /// **'Para usarla, permite la cámara a Equitime Chronometer en los ajustes del teléfono.'**
  String get chronoCameraDeniedBody;

  /// No description provided for @chronoCameraOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get chronoCameraOpenSettings;

  /// No description provided for @chronoRecordDeclined.
  ///
  /// In es, this message translates to:
  /// **'No se grabó: no se aceptó el permiso para grabar la pantalla.'**
  String get chronoRecordDeclined;

  /// No description provided for @chronoRecordFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo grabar la pantalla.'**
  String get chronoRecordFailed;

  /// No description provided for @chronoVideoFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el video.'**
  String get chronoVideoFailed;

  /// No description provided for @chronoPhotoFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo tomar la foto.'**
  String get chronoPhotoFailed;

  /// No description provided for @chronoPhotoKept.
  ///
  /// In es, this message translates to:
  /// **'Foto guardada en tu teléfono y con el trabajo.'**
  String get chronoPhotoKept;

  /// No description provided for @chronoVideoKept.
  ///
  /// In es, this message translates to:
  /// **'Video guardado en tu teléfono y con el trabajo.'**
  String get chronoVideoKept;

  /// No description provided for @chronoRecordTipTitle.
  ///
  /// In es, this message translates to:
  /// **'Para no perder la salida'**
  String get chronoRecordTipTitle;

  /// No description provided for @chronoRecordTipBody.
  ///
  /// In es, this message translates to:
  /// **'La próxima vez toca Grabar antes de que salga el caballo: el video empieza y el reloj espera tu toque.'**
  String get chronoRecordTipBody;

  /// No description provided for @chronoRecordTipOk.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get chronoRecordTipOk;

  /// No description provided for @chronoRecordTipCount.
  ///
  /// In es, this message translates to:
  /// **'{shown} de {times}'**
  String chronoRecordTipCount(int shown, int times);

  /// No description provided for @chronoPhoneCopyFailed.
  ///
  /// In es, this message translates to:
  /// **'Quedó con el trabajo, pero no se pudo guardar en las fotos del teléfono.'**
  String get chronoPhoneCopyFailed;

  /// No description provided for @chronoBigFileTitle.
  ///
  /// In es, this message translates to:
  /// **'Archivo grande'**
  String get chronoBigFileTitle;

  /// No description provided for @chronoBigFileBody.
  ///
  /// In es, this message translates to:
  /// **'Este video pesa {size} y estás con datos móviles. Subirlo puede tardar varios minutos y fallar si la señal es débil. Con Wi-Fi sube solo.'**
  String chronoBigFileBody(String size);

  /// No description provided for @chronoBigFileUpload.
  ///
  /// In es, this message translates to:
  /// **'Subir ahora'**
  String get chronoBigFileUpload;

  /// No description provided for @chronoBigFileLater.
  ///
  /// In es, this message translates to:
  /// **'Dejar sin subir'**
  String get chronoBigFileLater;

  /// No description provided for @chronoBigFileHint.
  ///
  /// In es, this message translates to:
  /// **'Puedes cambiarlo en Más → Preferencias del cronómetro.'**
  String get chronoBigFileHint;

  /// No description provided for @prefVideos.
  ///
  /// In es, this message translates to:
  /// **'Videos'**
  String get prefVideos;

  /// No description provided for @prefBigVideo.
  ///
  /// In es, this message translates to:
  /// **'Videos grandes con datos móviles'**
  String get prefBigVideo;

  /// No description provided for @prefBigVideoSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Más de 25 MB, sin Wi-Fi. Solo en este teléfono'**
  String get prefBigVideoSubtitle;

  /// No description provided for @prefBigVideoHint.
  ///
  /// In es, this message translates to:
  /// **'Qué hacer con un video de más de 25 MB cuando no hay Wi-Fi. Vale solo para este teléfono, porque el plan de datos es de cada teléfono.'**
  String get prefBigVideoHint;

  /// No description provided for @prefBigVideoAsk.
  ///
  /// In es, this message translates to:
  /// **'Preguntar'**
  String get prefBigVideoAsk;

  /// No description provided for @prefBigVideoAlways.
  ///
  /// In es, this message translates to:
  /// **'Subir siempre'**
  String get prefBigVideoAlways;

  /// No description provided for @prefBigVideoWifi.
  ///
  /// In es, this message translates to:
  /// **'Solo con Wi-Fi'**
  String get prefBigVideoWifi;

  /// No description provided for @prefSavedPhone.
  ///
  /// In es, this message translates to:
  /// **'Guardado en este teléfono.'**
  String get prefSavedPhone;

  /// No description provided for @chronoCameraCaption.
  ///
  /// In es, this message translates to:
  /// **'{horse} · {start}'**
  String chronoCameraCaption(String horse, String start);

  /// No description provided for @calendarPrevious.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get calendarPrevious;

  /// No description provided for @calendarNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get calendarNext;

  /// No description provided for @calendarToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get calendarToday;

  /// No description provided for @calendarMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get calendarMonth;

  /// No description provided for @calendarWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get calendarWeek;

  /// No description provided for @calendarDoneCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 hecho} other{{count} hechos}}'**
  String calendarDoneCount(int count);

  /// No description provided for @calendarScheduledCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 agendado} other{{count} agendados}}'**
  String calendarScheduledCount(int count);

  /// No description provided for @calendarFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos · {count}'**
  String calendarFilterAll(int count);

  /// No description provided for @calendarFilterDone.
  ///
  /// In es, this message translates to:
  /// **'Hechos · {count}'**
  String calendarFilterDone(int count);

  /// No description provided for @calendarFilterScheduled.
  ///
  /// In es, this message translates to:
  /// **'Agendados · {count}'**
  String calendarFilterScheduled(int count);

  /// No description provided for @calendarDayCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nada aún} =1{1 trabajo} other{{count} trabajos}}'**
  String calendarDayCount(int count);

  /// No description provided for @calendarEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay trabajos este día.'**
  String get calendarEmpty;

  /// No description provided for @calendarScheduleDay.
  ///
  /// In es, this message translates to:
  /// **'Agendar este día'**
  String get calendarScheduleDay;

  /// No description provided for @calendarLongPressHint.
  ///
  /// In es, this message translates to:
  /// **'También: mantén presionado un día de hoy en adelante.'**
  String get calendarLongPressHint;

  /// No description provided for @scheduleTitle.
  ///
  /// In es, this message translates to:
  /// **'Agendar un trabajo'**
  String get scheduleTitle;

  /// No description provided for @scheduleMenuHint.
  ///
  /// In es, this message translates to:
  /// **'Elige día, hora, caballos y distancia'**
  String get scheduleMenuHint;

  /// No description provided for @scheduleWhen.
  ///
  /// In es, this message translates to:
  /// **'Cuándo'**
  String get scheduleWhen;

  /// No description provided for @scheduleHour.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get scheduleHour;

  /// No description provided for @scheduleTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get scheduleTomorrow;

  /// No description provided for @scheduleHorses.
  ///
  /// In es, this message translates to:
  /// **'Caballos'**
  String get scheduleHorses;

  /// No description provided for @scheduleHorsesCount.
  ///
  /// In es, this message translates to:
  /// **'{count} de {max}'**
  String scheduleHorsesCount(int count, int max);

  /// No description provided for @scheduleAddHorse.
  ///
  /// In es, this message translates to:
  /// **'Agregar caballo'**
  String get scheduleAddHorse;

  /// No description provided for @scheduleRemoveHorse.
  ///
  /// In es, this message translates to:
  /// **'Quitar {horse}'**
  String scheduleRemoveHorse(String horse);

  /// No description provided for @scheduleDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get scheduleDistance;

  /// No description provided for @scheduleComment.
  ///
  /// In es, this message translates to:
  /// **'Comentario (opcional)'**
  String get scheduleComment;

  /// No description provided for @scheduleCommentHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo: con el jinete nuevo, suave al inicio.'**
  String get scheduleCommentHint;

  /// No description provided for @scheduleAction.
  ///
  /// In es, this message translates to:
  /// **'Agendar'**
  String get scheduleAction;

  /// No description provided for @scheduleDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Trabajo agendado.} other{Trabajo agendado para {count} caballos.}}'**
  String scheduleDone(int count);

  /// No description provided for @schedulePickTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo?'**
  String get schedulePickTitle;

  /// No description provided for @scheduleHoursFor.
  ///
  /// In es, this message translates to:
  /// **'Hora · {day}'**
  String scheduleHoursFor(String day);

  /// No description provided for @scheduleOtherHour.
  ///
  /// In es, this message translates to:
  /// **'Otra hora'**
  String get scheduleOtherHour;

  /// No description provided for @scheduleReady.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get scheduleReady;

  /// No description provided for @scheduleNeedHorse.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos un caballo.'**
  String get scheduleNeedHorse;

  /// No description provided for @schedulePast.
  ///
  /// In es, this message translates to:
  /// **'Esa hora ya pasó: elige una más adelante.'**
  String get schedulePast;

  /// No description provided for @scheduleNoHorses.
  ///
  /// In es, this message translates to:
  /// **'No tienes caballos que puedas cronometrar.'**
  String get scheduleNoHorses;

  /// No description provided for @scheduledLabel.
  ///
  /// In es, this message translates to:
  /// **'Agendado'**
  String get scheduledLabel;

  /// No description provided for @scheduledBy.
  ///
  /// In es, this message translates to:
  /// **'por {name}'**
  String scheduledBy(String name);

  /// No description provided for @scheduledMissed.
  ///
  /// In es, this message translates to:
  /// **'No se hizo'**
  String get scheduledMissed;

  /// No description provided for @scheduledRun.
  ///
  /// In es, this message translates to:
  /// **'Abrir en el cronómetro'**
  String get scheduledRun;

  /// No description provided for @scheduledRunTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Lo cronometras tú?'**
  String get scheduledRunTitle;

  /// No description provided for @scheduledRunBy.
  ///
  /// In es, this message translates to:
  /// **'Lo agendó {name}.'**
  String scheduledRunBy(String name);

  /// No description provided for @scheduledWaits.
  ///
  /// In es, this message translates to:
  /// **'Lo cronometra {name}. Desde las {time} podrás hacerlo tú.'**
  String scheduledWaits(String name, String time);

  /// No description provided for @scheduledLate.
  ///
  /// In es, this message translates to:
  /// **'Ya pasó la hora y {name} no lo ha cronometrado.'**
  String scheduledLate(String name);

  /// No description provided for @scheduledSomeone.
  ///
  /// In es, this message translates to:
  /// **'quien lo agendó'**
  String get scheduledSomeone;

  /// No description provided for @scheduledRunYours.
  ///
  /// In es, this message translates to:
  /// **'El trabajo quedará a tu nombre.'**
  String get scheduledRunYours;

  /// No description provided for @scheduledRunConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, cronometrar'**
  String get scheduledRunConfirm;

  /// No description provided for @scheduledDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el agendado?'**
  String get scheduledDeleteTitle;

  /// No description provided for @scheduledDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'{when} · {horses}. Se borra para todos los que lo ven.'**
  String scheduledDeleteBody(String when, String horses);

  /// No description provided for @scheduledDeleted.
  ///
  /// In es, this message translates to:
  /// **'Agendado borrado.'**
  String get scheduledDeleted;

  /// No description provided for @chronoScheduledFor.
  ///
  /// In es, this message translates to:
  /// **'Agendado: {when}'**
  String chronoScheduledFor(String when);

  /// No description provided for @chronoScheduledForToday.
  ///
  /// In es, this message translates to:
  /// **'Agendado: hoy {time}'**
  String chronoScheduledForToday(String time);

  /// No description provided for @chronoScheduledBandHint.
  ///
  /// In es, this message translates to:
  /// **'Al guardar, queda hecho'**
  String get chronoScheduledBandHint;

  /// No description provided for @chronoScheduledDrop.
  ///
  /// In es, this message translates to:
  /// **'No usar el agendado'**
  String get chronoScheduledDrop;

  /// No description provided for @chronoTodayScheduled.
  ///
  /// In es, this message translates to:
  /// **'Agendados de hoy'**
  String get chronoTodayScheduled;

  /// No description provided for @chronoTodayScheduledCount.
  ///
  /// In es, this message translates to:
  /// **'Agendados de hoy: {count}'**
  String chronoTodayScheduledCount(int count);

  /// No description provided for @chronoTodayPickHint.
  ///
  /// In es, this message translates to:
  /// **'Toca uno para cronometrarlo.'**
  String get chronoTodayPickHint;

  /// No description provided for @chronoTodayDeleteHint.
  ///
  /// In es, this message translates to:
  /// **'Deslízalo a la izquierda para borrarlo.'**
  String get chronoTodayDeleteHint;

  /// No description provided for @chronoBusy.
  ///
  /// In es, this message translates to:
  /// **'Termina el trabajo en curso.'**
  String get chronoBusy;

  /// No description provided for @reminderSoonTitle.
  ///
  /// In es, this message translates to:
  /// **'Trabajo en 5 minutos'**
  String get reminderSoonTitle;

  /// No description provided for @reminderNowTitle.
  ///
  /// In es, this message translates to:
  /// **'Es hora del trabajo'**
  String get reminderNowTitle;

  /// No description provided for @reminderChannel.
  ///
  /// In es, this message translates to:
  /// **'Avisos de Equitime'**
  String get reminderChannel;

  /// No description provided for @reminderChannelHint.
  ///
  /// In es, this message translates to:
  /// **'Los recordatorios de los agendados y los avisos de tus caballos'**
  String get reminderChannelHint;

  /// No description provided for @reminderOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get reminderOpen;

  /// No description provided for @reminderAskTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Te avisamos?'**
  String get reminderAskTitle;

  /// No description provided for @reminderAskBody.
  ///
  /// In es, this message translates to:
  /// **'Te avisamos 5 minutos antes y a la hora de cada trabajo agendado, y cuando alguien agenda o termina un trabajo de tus caballos. Sin publicidad.'**
  String get reminderAskBody;

  /// No description provided for @reminderAskOption.
  ///
  /// In es, this message translates to:
  /// **'Avisos de Equitime'**
  String get reminderAskOption;

  /// No description provided for @reminderAskOptionHint.
  ///
  /// In es, this message translates to:
  /// **'Puedes cambiarlo cuando quieras en los ajustes del teléfono.'**
  String get reminderAskOptionHint;

  /// No description provided for @reminderAskLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get reminderAskLater;

  /// No description provided for @reminderAskAllow.
  ///
  /// In es, this message translates to:
  /// **'Permitir'**
  String get reminderAskAllow;

  /// No description provided for @reminderExactTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Avisos en el minuto justo?'**
  String get reminderExactTitle;

  /// No description provided for @reminderExactBody.
  ///
  /// In es, this message translates to:
  /// **'Android puede atrasar los avisos unos minutos. Con «Alarmas y recordatorios» encendido, el de 5 minutos antes y el de la hora llegan a tiempo.'**
  String get reminderExactBody;

  /// No description provided for @reminderExactOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir el ajuste'**
  String get reminderExactOpen;

  /// No description provided for @pushScheduledBy.
  ///
  /// In es, this message translates to:
  /// **'{name} agendó un trabajo'**
  String pushScheduledBy(String name);

  /// No description provided for @pushExecutedBy.
  ///
  /// In es, this message translates to:
  /// **'{name} terminó un trabajo'**
  String pushExecutedBy(String name);

  /// No description provided for @pushSomeone.
  ///
  /// In es, this message translates to:
  /// **'Alguien'**
  String get pushSomeone;

  /// No description provided for @moreSectionNotices.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get moreSectionNotices;

  /// No description provided for @notifTitle.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notifTitle;

  /// No description provided for @notifRowHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que agendan y terminan en tus caballos'**
  String get notifRowHint;

  /// No description provided for @notifUnread.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Todo leído} =1{1 sin leer} other{{count} sin leer}}'**
  String notifUnread(int count);

  /// No description provided for @notifActive.
  ///
  /// In es, this message translates to:
  /// **'Activas'**
  String get notifActive;

  /// No description provided for @notifArchivedTab.
  ///
  /// In es, this message translates to:
  /// **'Archivadas'**
  String get notifArchivedTab;

  /// No description provided for @notifReadAll.
  ///
  /// In es, this message translates to:
  /// **'Marcar todas como leídas'**
  String get notifReadAll;

  /// No description provided for @notifAllRead.
  ///
  /// In es, this message translates to:
  /// **'Todas marcadas como leídas.'**
  String get notifAllRead;

  /// No description provided for @notifArchive.
  ///
  /// In es, this message translates to:
  /// **'Archivar'**
  String get notifArchive;

  /// No description provided for @notifArchivedDone.
  ///
  /// In es, this message translates to:
  /// **'Notificación archivada.'**
  String get notifArchivedDone;

  /// No description provided for @notifUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get notifUndo;

  /// No description provided for @notifRestore.
  ///
  /// In es, this message translates to:
  /// **'Recuperar'**
  String get notifRestore;

  /// No description provided for @notifRestored.
  ///
  /// In es, this message translates to:
  /// **'Notificación recuperada.'**
  String get notifRestored;

  /// No description provided for @notifEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes notificaciones.'**
  String get notifEmpty;

  /// No description provided for @notifEmptyArchived.
  ///
  /// In es, this message translates to:
  /// **'No tienes notificaciones archivadas.'**
  String get notifEmptyArchived;

  /// No description provided for @notifTypeGeneral.
  ///
  /// In es, this message translates to:
  /// **'Aviso'**
  String get notifTypeGeneral;

  /// No description provided for @notifUnreadOne.
  ///
  /// In es, this message translates to:
  /// **'Sin leer'**
  String get notifUnreadOne;

  /// No description provided for @notifYesterday.
  ///
  /// In es, this message translates to:
  /// **'ayer'**
  String get notifYesterday;

  /// No description provided for @errorNotificationNotFound.
  ///
  /// In es, this message translates to:
  /// **'Esta notificación ya no existe.'**
  String get errorNotificationNotFound;

  /// No description provided for @liveButton.
  ///
  /// In es, this message translates to:
  /// **'EN VIVO'**
  String get liveButton;

  /// No description provided for @liveButtonOff.
  ///
  /// In es, this message translates to:
  /// **'Transmitir en vivo'**
  String get liveButtonOff;

  /// No description provided for @liveWatching.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nadie mirando} =1{1 mirando} other{{count} mirando}}'**
  String liveWatching(int count);

  /// No description provided for @liveWithWatching.
  ///
  /// In es, this message translates to:
  /// **'EN VIVO · {count} mirando'**
  String liveWithWatching(int count);

  /// No description provided for @liveStarted.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Estás en vivo.} =1{Estás en vivo. Avisamos a 1 persona.} other{Estás en vivo. Avisamos a {count} personas.}}'**
  String liveStarted(int count);

  /// No description provided for @liveOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Saldrás en vivo cuando vuelva la señal.'**
  String get liveOffline;

  /// No description provided for @liveLost.
  ///
  /// In es, this message translates to:
  /// **'Se detuvo la transmisión. El cronómetro sigue igual.'**
  String get liveLost;

  /// No description provided for @liveNoAudienceTitle.
  ///
  /// In es, this message translates to:
  /// **'Nadie más ve este caballo'**
  String get liveNoAudienceTitle;

  /// No description provided for @liveNoAudienceBody.
  ///
  /// In es, this message translates to:
  /// **'En vivo lo ven las personas que tienen acceso al caballo. Por ahora solo lo tienes tú.'**
  String get liveNoAudienceBody;

  /// No description provided for @liveNoAudienceShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir el caballo'**
  String get liveNoAudienceShare;

  /// No description provided for @liveNoAudienceAsk.
  ///
  /// In es, this message translates to:
  /// **'Pide a su dueño que lo comparta.'**
  String get liveNoAudienceAsk;

  /// No description provided for @liveNoHorseTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige un caballo para transmitir'**
  String get liveNoHorseTitle;

  /// No description provided for @liveNoHorseBody.
  ///
  /// In es, this message translates to:
  /// **'En vivo lo ven las personas que tienen acceso al caballo del trabajo.'**
  String get liveNoHorseBody;

  /// No description provided for @liveNoHorsePick.
  ///
  /// In es, this message translates to:
  /// **'Elegir caballo'**
  String get liveNoHorsePick;

  /// No description provided for @liveStopTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Dejar de transmitir?'**
  String get liveStopTitle;

  /// No description provided for @liveStopWatching.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nadie está mirando ahora} =1{1 persona está mirando} other{{count} personas están mirando}}'**
  String liveStopWatching(int count);

  /// No description provided for @liveStopBody.
  ///
  /// In es, this message translates to:
  /// **'El cronómetro sigue corriendo. Verán el trabajo cuando lo guardes.'**
  String get liveStopBody;

  /// No description provided for @liveStopBodyReady.
  ///
  /// In es, this message translates to:
  /// **'Puedes volver a transmitir cuando quieras.'**
  String get liveStopBodyReady;

  /// No description provided for @liveStopConfirm.
  ///
  /// In es, this message translates to:
  /// **'Dejar de transmitir'**
  String get liveStopConfirm;

  /// No description provided for @liveStopKeep.
  ///
  /// In es, this message translates to:
  /// **'Seguir en vivo'**
  String get liveStopKeep;

  /// No description provided for @liveTitle.
  ///
  /// In es, this message translates to:
  /// **'En vivo'**
  String get liveTitle;

  /// No description provided for @liveNowTitle.
  ///
  /// In es, this message translates to:
  /// **'En vivo ahora'**
  String get liveNowTitle;

  /// No description provided for @liveNowCount.
  ///
  /// In es, this message translates to:
  /// **'En vivo ahora: {count}'**
  String liveNowCount(int count);

  /// No description provided for @liveNowHint.
  ///
  /// In es, this message translates to:
  /// **'Toca uno para verlo.'**
  String get liveNowHint;

  /// No description provided for @liveTimedBy.
  ///
  /// In es, this message translates to:
  /// **'Cronometra {name}'**
  String liveTimedBy(String name);

  /// No description provided for @liveEndedBadge.
  ///
  /// In es, this message translates to:
  /// **'TERMINÓ'**
  String get liveEndedBadge;

  /// No description provided for @liveWaitingStart.
  ///
  /// In es, this message translates to:
  /// **'Esperando la salida'**
  String get liveWaitingStart;

  /// No description provided for @liveLastLap.
  ///
  /// In es, this message translates to:
  /// **'{lap, plural, =0{Todavía sin lapsos} other{Último lapso recibido: {lap}}}'**
  String liveLastLap(int lap);

  /// No description provided for @liveNoSignal.
  ///
  /// In es, this message translates to:
  /// **'Sin señal en la pista desde las {time}. Esperando a {name}…'**
  String liveNoSignal(String time, String name);

  /// No description provided for @liveNewPhoto.
  ///
  /// In es, this message translates to:
  /// **'Foto nueva de {name}'**
  String liveNewPhoto(String name);

  /// No description provided for @liveNewNote.
  ///
  /// In es, this message translates to:
  /// **'Nota de voz nueva de {name}'**
  String liveNewNote(String name);

  /// No description provided for @liveSee.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get liveSee;

  /// No description provided for @liveNewTag.
  ///
  /// In es, this message translates to:
  /// **'NUEVA'**
  String get liveNewTag;

  /// No description provided for @liveComment.
  ///
  /// In es, this message translates to:
  /// **'Comentario'**
  String get liveComment;

  /// No description provided for @liveNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas de voz ({count})'**
  String liveNotes(int count);

  /// No description provided for @livePhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos ({count})'**
  String livePhotos(int count);

  /// No description provided for @liveOpenWorkout.
  ///
  /// In es, this message translates to:
  /// **'Ver el trabajo'**
  String get liveOpenWorkout;

  /// No description provided for @liveVideoLater.
  ///
  /// In es, this message translates to:
  /// **'Si grabó un video, aparecerá en el trabajo cuando termine de subir.'**
  String get liveVideoLater;

  /// No description provided for @liveSavingWorkout.
  ///
  /// In es, this message translates to:
  /// **'{name} está guardando el trabajo…'**
  String liveSavingWorkout(String name);

  /// No description provided for @liveStoppedBody.
  ///
  /// In es, this message translates to:
  /// **'{name} dejó de transmitir. Verás el trabajo cuando lo guarde.'**
  String liveStoppedBody(String name);

  /// No description provided for @liveDiscardedBody.
  ///
  /// In es, this message translates to:
  /// **'{name} descartó este trabajo.'**
  String liveDiscardedBody(String name);

  /// No description provided for @liveTimeoutBody.
  ///
  /// In es, this message translates to:
  /// **'Se perdió la señal de la pista. Si vuelve, sigue aquí.'**
  String get liveTimeoutBody;

  /// No description provided for @liveGoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Esta transmisión ya no está disponible.'**
  String get liveGoneTitle;

  /// No description provided for @livePushReady.
  ///
  /// In es, this message translates to:
  /// **'{name} está por cronometrar'**
  String livePushReady(String name);

  /// No description provided for @livePushRunning.
  ///
  /// In es, this message translates to:
  /// **'{name} está cronometrando'**
  String livePushRunning(String name);

  /// No description provided for @trendsSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get trendsSummary;

  /// No description provided for @trendsHorses.
  ///
  /// In es, this message translates to:
  /// **'Caballos'**
  String get trendsHorses;

  /// No description provided for @trendsWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Trabajos'**
  String get trendsWorkouts;

  /// No description provided for @trendsScheduled.
  ///
  /// In es, this message translates to:
  /// **'Agendados'**
  String get trendsScheduled;

  /// No description provided for @trendsActive.
  ///
  /// In es, this message translates to:
  /// **'Activos en 30 días'**
  String get trendsActive;

  /// No description provided for @trendsPeriod7.
  ///
  /// In es, this message translates to:
  /// **'7 días'**
  String get trendsPeriod7;

  /// No description provided for @trendsPeriod30.
  ///
  /// In es, this message translates to:
  /// **'30 días'**
  String get trendsPeriod30;

  /// No description provided for @trendsPeriod90.
  ///
  /// In es, this message translates to:
  /// **'90 días'**
  String get trendsPeriod90;

  /// No description provided for @trendsPeriodYear.
  ///
  /// In es, this message translates to:
  /// **'1 año'**
  String get trendsPeriodYear;

  /// No description provided for @trendsPeriodAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get trendsPeriodAll;

  /// No description provided for @trendsBestTimes.
  ///
  /// In es, this message translates to:
  /// **'Mejores tiempos'**
  String get trendsBestTimes;

  /// No description provided for @trendsWorkoutCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 trabajo} other{{count} trabajos}}'**
  String trendsWorkoutCount(int count);

  /// No description provided for @trendsFirst.
  ///
  /// In es, this message translates to:
  /// **'Primeros'**
  String get trendsFirst;

  /// No description provided for @trendsLast.
  ///
  /// In es, this message translates to:
  /// **'Últimos, hasta la raya'**
  String get trendsLast;

  /// No description provided for @trendsAfter.
  ///
  /// In es, this message translates to:
  /// **'Después de la raya'**
  String get trendsAfter;

  /// No description provided for @trends200.
  ///
  /// In es, this message translates to:
  /// **'200 m'**
  String get trends200;

  /// No description provided for @trends400.
  ///
  /// In es, this message translates to:
  /// **'400 m'**
  String get trends400;

  /// No description provided for @trendsNoTime.
  ///
  /// In es, this message translates to:
  /// **'Sin tiempos'**
  String get trendsNoTime;

  /// No description provided for @trendsIgnored.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 trabajo no cuenta en los mejores tiempos} other{{count} trabajos no cuentan en los mejores tiempos}}'**
  String trendsIgnored(int count);

  /// No description provided for @trendsWhy.
  ///
  /// In es, this message translates to:
  /// **'Ver por qué'**
  String get trendsWhy;

  /// No description provided for @trendsWhyTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué trabajos cuentan'**
  String get trendsWhyTitle;

  /// No description provided for @trendsWhyLapTitle.
  ///
  /// In es, this message translates to:
  /// **'Lapsos de 9 segundos o más'**
  String get trendsWhyLapTitle;

  /// No description provided for @trendsWhyLapBody.
  ///
  /// In es, this message translates to:
  /// **'Ningún caballo recorre 200 metros en menos. Un lapso más corto suele ser un toque de más, y ese trabajo no cuenta.'**
  String get trendsWhyLapBody;

  /// No description provided for @trendsWhyWireTitle.
  ///
  /// In es, this message translates to:
  /// **'Hasta la raya'**
  String get trendsWhyWireTitle;

  /// No description provided for @trendsWhyWireBody.
  ///
  /// In es, this message translates to:
  /// **'El mejor por distancia usa el tiempo hasta la raya. Si el trabajo no llegó, no entra.'**
  String get trendsWhyWireBody;

  /// No description provided for @trendsWhyCompleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Con todos sus lapsos'**
  String get trendsWhyCompleteTitle;

  /// No description provided for @trendsWhyCompleteBody.
  ///
  /// In es, this message translates to:
  /// **'Si falta un lapso o no se sabe la distancia, ese trabajo no cuenta.'**
  String get trendsWhyCompleteBody;

  /// No description provided for @trendsWhyKeptTitle.
  ///
  /// In es, this message translates to:
  /// **'No se borra nada'**
  String get trendsWhyKeptTitle;

  /// No description provided for @trendsWhyKeptBody.
  ///
  /// In es, this message translates to:
  /// **'Todos tus trabajos siguen en Trabajos.'**
  String get trendsWhyKeptBody;

  /// No description provided for @trendsGotIt.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get trendsGotIt;

  /// No description provided for @trendsByDistance.
  ///
  /// In es, this message translates to:
  /// **'Mejor por distancia'**
  String get trendsByDistance;

  /// No description provided for @trendsToWire.
  ///
  /// In es, this message translates to:
  /// **'hasta la raya'**
  String get trendsToWire;

  /// No description provided for @trendsSurfaces.
  ///
  /// In es, this message translates to:
  /// **'Trabajos por superficie'**
  String get trendsSurfaces;

  /// No description provided for @trendsDistances.
  ///
  /// In es, this message translates to:
  /// **'Trabajos por distancia'**
  String get trendsDistances;

  /// No description provided for @trendsUnknown.
  ///
  /// In es, this message translates to:
  /// **'Sin dato'**
  String get trendsUnknown;

  /// No description provided for @trendsEmptyDays.
  ///
  /// In es, this message translates to:
  /// **'Sin trabajos en los últimos {days} días'**
  String trendsEmptyDays(int days);

  /// No description provided for @trendsEmptyYear.
  ///
  /// In es, this message translates to:
  /// **'Sin trabajos en el último año'**
  String get trendsEmptyYear;

  /// No description provided for @trendsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Elige otro periodo, o mira todos los trabajos.'**
  String get trendsEmptyBody;

  /// No description provided for @trendsSeeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get trendsSeeAll;

  /// No description provided for @trendsNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás cómo van tus caballos'**
  String get trendsNewTitle;

  /// No description provided for @trendsNewBody.
  ///
  /// In es, this message translates to:
  /// **'Cronometra el primer trabajo y aparecerán sus mejores tiempos.'**
  String get trendsNewBody;

  /// No description provided for @trendsChronometer.
  ///
  /// In es, this message translates to:
  /// **'Cronómetro'**
  String get trendsChronometer;

  /// No description provided for @trendsHorseNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás cómo va este caballo'**
  String get trendsHorseNewTitle;

  /// No description provided for @trendsHorseNewBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando tenga trabajos aparecerán sus mejores tiempos.'**
  String get trendsHorseNewBody;

  /// No description provided for @trendsDistanceChip.
  ///
  /// In es, this message translates to:
  /// **'{distance} · {count}'**
  String trendsDistanceChip(String distance, int count);

  /// No description provided for @trendsBestOf.
  ///
  /// In es, this message translates to:
  /// **'Mejor {distance}'**
  String trendsBestOf(String distance);

  /// No description provided for @trendsBestOfOn.
  ///
  /// In es, this message translates to:
  /// **'Mejor {distance}\n{day}'**
  String trendsBestOfOn(String distance, String day);

  /// No description provided for @trendsAverageOf.
  ///
  /// In es, this message translates to:
  /// **'Promedio {distance}'**
  String trendsAverageOf(String distance);

  /// No description provided for @trendsDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String trendsDays(int count);

  /// No description provided for @trendsBetween.
  ///
  /// In es, this message translates to:
  /// **'Entre trabajos'**
  String get trendsBetween;

  /// No description provided for @trendsLastOf.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Un trabajo de {distance}} other{Últimos {count} de {distance}}}'**
  String trendsLastOf(int count, String distance);

  /// No description provided for @trendsLapSeconds.
  ///
  /// In es, this message translates to:
  /// **'segundos por lapso'**
  String get trendsLapSeconds;

  /// No description provided for @trendsLegendToWire.
  ///
  /// In es, this message translates to:
  /// **'Hasta la raya'**
  String get trendsLegendToWire;

  /// No description provided for @trendsBestTag.
  ///
  /// In es, this message translates to:
  /// **'Mejor'**
  String get trendsBestTag;

  /// No description provided for @trendsLapsLabel.
  ///
  /// In es, this message translates to:
  /// **'Lapsos: {laps}'**
  String trendsLapsLabel(String laps);

  /// No description provided for @trendsLegendLow.
  ///
  /// In es, this message translates to:
  /// **'Menos de 9 segundos'**
  String get trendsLegendLow;

  /// No description provided for @trendsTagIgnored.
  ///
  /// In es, this message translates to:
  /// **'No cuenta'**
  String get trendsTagIgnored;

  /// No description provided for @trendsTagShort.
  ///
  /// In es, this message translates to:
  /// **'No llegó a la raya'**
  String get trendsTagShort;

  /// No description provided for @trendsNotice.
  ///
  /// In es, this message translates to:
  /// **'Este caballo todavía no tiene mejor tiempo en {distance}'**
  String trendsNotice(String distance);

  /// No description provided for @trendsNoticeOne.
  ///
  /// In es, this message translates to:
  /// **'Su trabajo del {day} no cuenta. {reason}'**
  String trendsNoticeOne(String day, String reason);

  /// No description provided for @trendsNoticeOneShort.
  ///
  /// In es, this message translates to:
  /// **'Su trabajo del {day} no llegó a la raya. {reason}'**
  String trendsNoticeOneShort(String day, String reason);

  /// No description provided for @trendsNoticeMany.
  ///
  /// In es, this message translates to:
  /// **'Ninguno de sus {count} trabajos de {distance} en este periodo sirve para el mejor tiempo. Abajo dice por qué, en cada uno.'**
  String trendsNoticeMany(int count, String distance);

  /// No description provided for @trendsReasonLap.
  ///
  /// In es, this message translates to:
  /// **'El lapso {lap} duró {time} segundos (mínimo 9).'**
  String trendsReasonLap(int lap, String time);

  /// No description provided for @trendsReasonLaps.
  ///
  /// In es, this message translates to:
  /// **'{count} lapsos de menos de 9 segundos.'**
  String trendsReasonLaps(int count);

  /// No description provided for @trendsReasonUnmeasured.
  ///
  /// In es, this message translates to:
  /// **'Falta un lapso, o no coinciden con la distancia.'**
  String get trendsReasonUnmeasured;

  /// No description provided for @trendsReasonShort.
  ///
  /// In es, this message translates to:
  /// **'{laps, plural, =1{Tiene 1 de los {total} lapsos hasta la raya.} other{Tiene {laps} de los {total} lapsos hasta la raya.}}'**
  String trendsReasonShort(int laps, int total);

  /// No description provided for @trendsAllDistances.
  ///
  /// In es, this message translates to:
  /// **'todas las distancias'**
  String get trendsAllDistances;

  /// No description provided for @workoutReceiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Te compartieron un trabajo'**
  String get workoutReceiveTitle;

  /// No description provided for @workoutReceiveSummary.
  ///
  /// In es, this message translates to:
  /// **'{date} · {distance} en {time}'**
  String workoutReceiveSummary(String date, String distance, String time);

  /// No description provided for @workoutReceiveSee.
  ///
  /// In es, this message translates to:
  /// **'Lo verás en Trabajos con la marca «Compartido».'**
  String get workoutReceiveSee;

  /// No description provided for @workoutReceiveChose.
  ///
  /// In es, this message translates to:
  /// **'Ves lo que {name} eligió compartir: {list}.'**
  String workoutReceiveChose(String name, String list);

  /// No description provided for @workoutReceiveLaps.
  ///
  /// In es, this message translates to:
  /// **'parciales'**
  String get workoutReceiveLaps;

  /// No description provided for @workoutReceiveDetails.
  ///
  /// In es, this message translates to:
  /// **'«Más información»'**
  String get workoutReceiveDetails;

  /// No description provided for @workoutReceivePhotos.
  ///
  /// In es, this message translates to:
  /// **'fotos'**
  String get workoutReceivePhotos;

  /// No description provided for @workoutReceiveVideos.
  ///
  /// In es, this message translates to:
  /// **'videos'**
  String get workoutReceiveVideos;

  /// No description provided for @workoutReceiveAudios.
  ///
  /// In es, this message translates to:
  /// **'audios'**
  String get workoutReceiveAudios;

  /// No description provided for @workoutReceiveAnd.
  ///
  /// In es, this message translates to:
  /// **'y'**
  String get workoutReceiveAnd;

  /// No description provided for @workoutReceiveReadOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo lectura: no comentas ni ves comentarios.'**
  String get workoutReceiveReadOnly;

  /// No description provided for @workoutReceiveNoAccess.
  ///
  /// In es, this message translates to:
  /// **'No te da acceso al caballo.'**
  String get workoutReceiveNoAccess;

  /// No description provided for @workoutReceiveBefore.
  ///
  /// In es, this message translates to:
  /// **'Tienes a {horse} como Guest y este trabajo es de antes de que entraras. Lo agregas como compartido.'**
  String workoutReceiveBefore(String horse);

  /// No description provided for @workoutReceiveBlocked.
  ///
  /// In es, this message translates to:
  /// **'Estás bloqueado en {horse}: este enlace no cambia eso.'**
  String workoutReceiveBlocked(String horse);

  /// No description provided for @workoutReceiveAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get workoutReceiveAdd;

  /// No description provided for @workoutReceiveAdded.
  ///
  /// In es, this message translates to:
  /// **'Agregado a tus trabajos'**
  String get workoutReceiveAdded;

  /// No description provided for @workoutReceiveNotFound.
  ///
  /// In es, this message translates to:
  /// **'No encontramos este trabajo'**
  String get workoutReceiveNotFound;

  /// No description provided for @workoutReceiveNotFoundBody.
  ///
  /// In es, this message translates to:
  /// **'Puede que lo hayan borrado o que ya no se pueda compartir.'**
  String get workoutReceiveNotFoundBody;

  /// No description provided for @workoutReceivedPill.
  ///
  /// In es, this message translates to:
  /// **'Compartido · {name}'**
  String workoutReceivedPill(String name);

  /// No description provided for @workoutReceivedPillNoName.
  ///
  /// In es, this message translates to:
  /// **'Compartido'**
  String get workoutReceivedPillNoName;

  /// No description provided for @workoutReceivedRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de mi cuenta'**
  String get workoutReceivedRemove;

  /// No description provided for @workoutReceivedRemoved.
  ///
  /// In es, this message translates to:
  /// **'Se quitó de tu cuenta'**
  String get workoutReceivedRemoved;

  /// No description provided for @workoutReceivedMenu.
  ///
  /// In es, this message translates to:
  /// **'Más opciones del trabajo'**
  String get workoutReceivedMenu;

  /// No description provided for @linkSignInToReceiveWorkout.
  ///
  /// In es, this message translates to:
  /// **'Te compartieron un trabajo. Entra con tu cuenta y lo verás.'**
  String get linkSignInToReceiveWorkout;

  /// No description provided for @workoutReceivedRemoveHint.
  ///
  /// In es, this message translates to:
  /// **'No lo borra para nadie más.'**
  String get workoutReceivedRemoveHint;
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
