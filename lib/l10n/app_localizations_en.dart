// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'EQUITIME CHRONOMETER';

  @override
  String get navChronometer => 'Chronometer';

  @override
  String get navHorses => 'Horses';

  @override
  String get navTrends => 'Trends';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navMore => 'More';

  @override
  String get navComingSoon => 'Coming soon';

  @override
  String get chronometerTitle => 'Chronometer';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get networkOffline => 'No internet connection';

  @override
  String get networkServerDown => 'Can\'t reach the server. Retrying…';

  @override
  String get networkBack => 'Connection restored';

  @override
  String get stateOfflineTitle => 'No connection';

  @override
  String get stateOfflineBody => 'This will load on its own when the connection is back.';

  @override
  String get stateServerDownTitle => 'The server isn\'t responding';

  @override
  String get stateErrorTitle => 'Couldn\'t load';

  @override
  String get stateErrorBody => 'Something went wrong. Try again.';

  @override
  String get retry => 'Try again';

  @override
  String get errorNoConnection => 'No connection. Check your internet and try again.';

  @override
  String get errorTimeout => 'The server took too long. Try again.';

  @override
  String get errorServer => 'The server is not responding right now. Try again in a few minutes.';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get tagline => 'Welcome to Equitime Chronometer';

  @override
  String get languageLabel => 'Language';

  @override
  String get welcomeTitle => 'WELCOME';

  @override
  String get showOnStartup => 'Show on startup';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String pageCount(int current, int total) {
    return '$current / $total';
  }

  @override
  String get videoUnavailable => 'The video could not be loaded.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get signIn => 'Sign in';

  @override
  String get or => 'or';

  @override
  String get createAccount => 'Create account';

  @override
  String get help => 'Help';

  @override
  String get helpLogin =>
      'Type the email and password of your Equitime Chronometer account and tap “Sign in”. If this is your first time, tap “Create account”. If you don\'t remember your password, tap “Forgot your password?” and we will send you a temporary one.';

  @override
  String get helpForgot =>
      'Type your account email. We will send you a temporary password valid for 24 hours; sign in with it and change it whenever you want.';

  @override
  String get helpRegister =>
      'Fill in your details and accept the terms. We will send you a 6-digit code to verify your email before you sign in.';

  @override
  String get helpVerify =>
      'Open the email we sent you and type the 6-digit code here. If it doesn\'t arrive, check your spam folder or ask for another code.';

  @override
  String get helpVideosSoon => 'Coming soon: a help video for each screen.';

  @override
  String get biometricFace => 'Face ID';

  @override
  String get biometricTouch => 'Touch ID';

  @override
  String get biometricFingerprint => 'your fingerprint';

  @override
  String get biometricReason => 'Confirm it\'s you to sign in';

  @override
  String get biometricEnableReason => 'Confirm it\'s you to turn on quick sign-in';

  @override
  String biometricEnabledHint(String method) {
    return 'Done: next time you will sign in with $method. This time, use your password.';
  }

  @override
  String sessionLocked(String method) {
    return 'Your session is saved. Use $method to sign in, or type your password.';
  }

  @override
  String biometricNextTime(String method) {
    return 'Sign in with $method next time';
  }

  @override
  String get deviceLimitTitle => 'Your account is open on another phone';

  @override
  String deviceLimitBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can use it on $count phones at a time.',
      one: 'You can use it on 1 phone at a time.',
    );
    return '$_temp0 Release one to sign in on this one. What is saved on the other phone is not lost.';
  }

  @override
  String deviceLastUsed(String date) {
    return 'Last used: $date';
  }

  @override
  String get deviceUnknown => 'Phone';

  @override
  String get releaseAndSignIn => 'Release and sign in here';

  @override
  String get registerSubtitle =>
      'With your account, your workouts are backed up in the cloud and move to your next phone.';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get passwordWithRule => 'Password (at least 6 characters)';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get acceptTermsPrefix => 'I accept the ';

  @override
  String get termsLink => 'terms and conditions';

  @override
  String get acceptTermsMiddle => ' and the ';

  @override
  String get privacyLink => 'privacy policy';

  @override
  String get registerCodeNote => 'When you create it, we will send you a 6-digit code to verify your email.';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signInLink => 'Sign in';

  @override
  String get forgotBody => 'Enter your email and we will send you a temporary password, valid for 24 hours.';

  @override
  String get send => 'Send';

  @override
  String forgotSent(String email) {
    return 'If $email has an account, the temporary password arrives in a few minutes. Check your spam folder too.';
  }

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get back => 'Back';

  @override
  String get verifyTitle => 'Verify your email';

  @override
  String verifyBody(String email) {
    return 'Type the 6-digit code we sent to $email. It expires in 15 minutes.';
  }

  @override
  String get verifyCodeLabel => '6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(String time) {
    return 'Resend code ($time)';
  }

  @override
  String get codeResent => 'We sent you a new code.';

  @override
  String get wrongEmail => 'Wrong email?';

  @override
  String get changeEmailLink => 'Change it';

  @override
  String get changeEmailTitle => 'Change the email';

  @override
  String get changeEmailBody => 'Type the correct email and your password. We will send a new code there.';

  @override
  String get newEmail => 'New email';

  @override
  String get change => 'Change';

  @override
  String get verifyNote =>
      'If it doesn\'t arrive, check your spam folder. Your data is not lost: the account is created and you can verify it when you come back.';

  @override
  String verifyAttemptsLeft(int count) {
    return 'The code is not correct. You have $count attempts left.';
  }

  @override
  String get requiredField => 'This field is required.';

  @override
  String get invalidEmail => 'Enter a valid email.';

  @override
  String get passwordTooShort => 'The password must have 6 characters or more.';

  @override
  String get acceptTermsRequired => 'Accept the terms and the privacy policy to continue.';

  @override
  String get errorInvalidCredentials => 'The email or password does not match.';

  @override
  String get errorAccountDisabled => 'This account is disabled. Write to us if you think it is a mistake.';

  @override
  String get errorTooManyAttempts => 'Too many attempts. Wait a few minutes and try again.';

  @override
  String get errorEmailNotFound => 'There is no account with that email. Check that it is typed correctly.';

  @override
  String get errorEmailAlreadyUsed => 'An account with that email already exists. Sign in or recover your password.';

  @override
  String get errorEmailAlreadyVerified => 'This email is already verified. Sign in.';

  @override
  String get errorSameEmail => 'The new email is the same as the current one.';

  @override
  String get errorInvalidCode => 'The code is not correct.';

  @override
  String get errorCodeExpired => 'The code expired. Ask for a new one.';

  @override
  String get errorResendTooSoon => 'Wait a moment before asking for another code.';

  @override
  String get errorResendDailyLimit => 'You asked for too many codes today. Try tomorrow.';

  @override
  String get errorMailUnavailable => 'We could not send the email right now. Try again later.';

  @override
  String get errorValidation => 'Check the data and try again.';

  @override
  String get errorFirstSignInOffline =>
      'No connection. You need signal to sign in the first time; what you typed is not erased.';

  @override
  String get updateTitle => 'Update required';

  @override
  String get updateBody => 'This version of Equitime Chronometer no longer works. Update it to continue.';

  @override
  String get updateAction => 'Update';

  @override
  String get kickedTitle => 'Signed out from another phone';

  @override
  String get kickedBody =>
      'Your account signed in on another phone and this session was closed. What is saved here is not lost. Sign in again to continue.';

  @override
  String get notNow => 'Not now';

  @override
  String devCodeHint(String code) {
    return 'Test code (development only): $code';
  }
}
