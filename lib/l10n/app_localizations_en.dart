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
  String get stateActionOfflineBody => 'Check your internet and try again.';

  @override
  String get stateActionServerDownBody => 'Try again in a few minutes.';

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
  String helpCount(int index, int total) {
    return 'Help · $index of $total';
  }

  @override
  String get helpLoading => 'Looking for the help videos…';

  @override
  String get helpPrevious => 'Previous';

  @override
  String get helpNext => 'Next';

  @override
  String get helpAll => 'All';

  @override
  String get helpIndexTitle => 'All help videos';

  @override
  String get helpIndexHint => 'Tap one to watch it';

  @override
  String get helpWatching => 'watching';

  @override
  String get helpReplay => 'Watch again';

  @override
  String get helpNeedsInternet =>
      'The video needs an internet connection. When you\'re back online, tap “Retry”. The list of help videos is saved on your phone.';

  @override
  String get helpListFailed => 'We couldn\'t get the help videos. Check your connection and tap “Retry”.';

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
  String get accountDeletedTitle => 'Your account was deleted';

  @override
  String get accountDeletedBody => 'This account no longer exists. Its data was also removed from this phone.';

  @override
  String get accountDeletedAction => 'Got it';

  @override
  String get notNow => 'Not now';

  @override
  String devCodeHint(String code) {
    return 'Test code (development only): $code';
  }

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get signOut => 'Sign out';

  @override
  String get moreAppearanceTitle => 'Appearance';

  @override
  String get moreAppearanceHint => 'Light, dark or like your phone.';

  @override
  String get moreAppearanceSystem => 'System';

  @override
  String get moreAppearanceLight => 'Light';

  @override
  String get moreAppearanceDark => 'Dark';

  @override
  String get moreLanguageHint => 'The app changes right away; it is saved on this phone.';

  @override
  String get moreSectionAccount => 'Your account';

  @override
  String get moreSectionApp => 'The app';

  @override
  String get moreSectionInfo => 'Information';

  @override
  String get moreChangePassword => 'Change password';

  @override
  String get moreDevices => 'My devices and sign-ins';

  @override
  String moreDevicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count devices', one: '1 device');
    return '$_temp0';
  }

  @override
  String get morePermissions => 'Phone permissions';

  @override
  String get moreWelcome => 'Welcome on launch';

  @override
  String get moreAbout => 'About';

  @override
  String get morePrivacy => 'Privacy';

  @override
  String get moreTerms => 'Terms';

  @override
  String get moreClearCache => 'Clear cache';

  @override
  String moreCacheCleared(String size) {
    return 'Cache cleared: $size freed.';
  }

  @override
  String get moreDeleteAccount => 'Delete account';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'Your details';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileLastName => 'Last name';

  @override
  String get profilePhone => 'Phone (optional)';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profilePhoto => 'Your photo';

  @override
  String get profilePhotoHint => 'It shows on your profile and on what you share.';

  @override
  String get profilePhotoCamera => 'Take a photo';

  @override
  String get profilePhotoGallery => 'Choose from your photos';

  @override
  String get profilePhotoRemove => 'Remove the photo';

  @override
  String get horsePhoto => 'Horse photo';

  @override
  String get horsePhotoHint => 'Shown on its profile, in the list and when you share it.';

  @override
  String get horsePhotoAdd => 'Add photo';

  @override
  String get horsePhotoChange => 'Change photo';

  @override
  String get photoSaved => 'Photo saved. It uploads on its own.';

  @override
  String get photoRemoved => 'Photo removed.';

  @override
  String get photoUploading => 'Uploading…';

  @override
  String get photoNotUploaded => 'Not uploaded · uploads when online';

  @override
  String profileBiometric(String method) {
    return 'Sign in with $method';
  }

  @override
  String get passwordChangeTitle => 'Change password';

  @override
  String get passwordChangeHint =>
      'Type your current password and the new one, 6 characters or more. Your other devices will need to sign in with the new one.';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordRepeat => 'Repeat the new password';

  @override
  String get passwordMismatch => 'The passwords don\'t match.';

  @override
  String get passwordChangeAction => 'Change';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get passwordWrong => 'The current password is not correct.';

  @override
  String get deleteAccountTitle => 'Delete your account';

  @override
  String get deleteAccountPassword => 'Type your password to confirm';

  @override
  String get deleteAccountAction => 'Delete';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get devicesTitle => 'My devices and sign-ins';

  @override
  String get devicesSection => 'Devices signed in';

  @override
  String get devicesThis => 'This device';

  @override
  String get devicesHint =>
      'To free a device, sign out from that phone, or sign in from another one and choose which to free.';

  @override
  String get loginsSection => 'Recent sign-ins';

  @override
  String get devicesEmpty => 'No data yet.';

  @override
  String get permissionsTitle => 'Phone permissions';

  @override
  String get permissionsSubtitle => 'What the app uses them for';

  @override
  String get permOnUse => 'Asked when used';

  @override
  String get permOpenSettings => 'Open phone settings';

  @override
  String get permissionsHint =>
      'Each permission is asked the first time it is needed. To change it later, open the phone settings.';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutParagraph1 => 'The information contained in this App is subject to change without prior notice.';

  @override
  String get aboutParagraph2 =>
      'This publication is provided \'as is\' and does not include any express or implied warranties, or warranties of merchantability, fitness for purpose, or non-infringement. GELFENSTEIN FARM™ is not liable for errors or omissions of a technical or editorial nature that may be contained in this publication, nor for direct, consequential, incidental, or any other damages that may result from the furnishing or use of this publication, even where GELFENSTEIN FARM™ has been previously advised of the possibility of such damages.';

  @override
  String get aboutParagraph3 =>
      'This publication contains information protected by copyright. With the exception of one copy for internal distribution, no part of this publication may be photocopied or reproduced, in whole or in part, in any form, without prior written permission from GELFENSTEIN FARM™.';

  @override
  String get aboutParagraph4 =>
      'The exclusive warranty for GELFENSTEIN FARM™ products, if any, is described in the documentation that accompanies each product. GELFENSTEIN FARM™ does not offer warranties for products other than its own. Product names mentioned herein may be trademarks or registered trademarks of their respective manufacturers.';

  @override
  String get aboutLicenses => 'Open source licenses';

  @override
  String aboutCopyright(String year) {
    return '© $year Gelfenstein Farm';
  }

  @override
  String get devicesRelease => 'Free';

  @override
  String devicesReleaseTitle(String device) {
    return 'Free $device';
  }

  @override
  String get devicesReleaseHint =>
      'That device loses its session and stops receiving alerts. Type your password to confirm.';

  @override
  String get devicesReleased => 'Device freed.';

  @override
  String get loginsHint => 'From the last month.';

  @override
  String get moreSectionChronometer => 'Chronometer';

  @override
  String get moreChronometer => 'Chronometer preferences';

  @override
  String get moreChronometerHint => 'Surface, colors, sounds and buttons';

  @override
  String get moreSupport => 'Support and suggestions';

  @override
  String get profileEmailReadOnly =>
      'Your email is how you sign in and is not changed here. If you need to, write to us from \"Support and suggestions\".';

  @override
  String get deleteAccountHint =>
      'Your profile, the horses nobody else uses, your workouts and your devices will be deleted. What you shared with others stays for them. The copy on this phone is deleted too, with anything not uploaded yet. This cannot be undone.';

  @override
  String get signOutPendingTitle => 'Some changes are not uploaded';

  @override
  String get signOutPendingBody =>
      'You have changes that haven\'t reached your account because there\'s no connection: chronometer preferences or horses. They stay on this phone and upload when you sign in again with this account. If another account signs in, the preferences will be that account\'s, and your unsent horses are kept apart, without mixing.';

  @override
  String get errorStorageUnavailable => 'Photos cannot be uploaded yet. Try again later.';

  @override
  String get aboutWhat =>
      'Equitime Chronometer records your horses\' workouts: lap times, speed, route, weather, notes, photos and videos, and shares them with your team.';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permNotificationsWhy => 'Reminders and alerts about your horses';

  @override
  String get permCamera => 'Camera';

  @override
  String get permCameraWhy => 'Your photo and workout photos and videos';

  @override
  String get permMicrophone => 'Microphone';

  @override
  String get permMicrophoneWhy => 'Voice notes and video sound';

  @override
  String get permPhotos => 'Photos';

  @override
  String get permPhotosWhy => 'Choose photos and save videos';

  @override
  String get permLocation => 'Location';

  @override
  String get permLocationWhy => 'Weather for the workout';

  @override
  String get permAlarms => 'Alarms and reminders';

  @override
  String get permAlarmsWhy => 'Alerts for scheduled workouts';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportSubtitle => 'Tell us what happened or what you would like to see';

  @override
  String get supportHint => 'Write your message (10 to 1000 characters)';

  @override
  String get supportTooShort => 'Write at least 10 characters.';

  @override
  String supportReplyTo(String email) {
    return 'We reply to $email.';
  }

  @override
  String supportSent(String number) {
    return 'Message sent. A copy reached your email with request no. $number.';
  }

  @override
  String get supportSend => 'Send';

  @override
  String get prefSubtitle => 'Saved on this phone and in your account';

  @override
  String get prefPending => 'Saved on this phone. They upload to your account when the connection is back.';

  @override
  String get prefSaved => 'Preferences saved.';

  @override
  String get prefSurface => 'Surface';

  @override
  String get surfaceDirt => 'Dirt';

  @override
  String get surfaceTurf => 'Turf';

  @override
  String get surfaceArtificial => 'Synthetic';

  @override
  String get prefUnassignedCoat => 'Unassigned horse';

  @override
  String get coatUnassigned => 'Unassigned';

  @override
  String get coatBlack => 'Black';

  @override
  String get coatChestnut => 'Chestnut';

  @override
  String get coatBrown => 'Brown / Dark Brown';

  @override
  String get coatGrey => 'Grey / Roan';

  @override
  String get coatWhite => 'White';

  @override
  String get prefColors => 'Colors';

  @override
  String get prefColorHint => 'Tap a color to use it.';

  @override
  String get prefWorkoutColor => 'Workout route';

  @override
  String get prefLapColor => 'Lap';

  @override
  String get prefPartialColor => 'Split time';

  @override
  String get prefTotalColor => 'Total time';

  @override
  String get prefSpeedColor => 'Speed';

  @override
  String get prefSounds => 'Sounds and controls';

  @override
  String get prefFirstCall => 'First call';

  @override
  String get prefPaddock => 'Post parade';

  @override
  String get prefHorseRunning => 'Horse running';

  @override
  String get prefSaveOnStop => 'Save the workout when stopping';

  @override
  String get prefVolumeButtons => 'Use the volume buttons';

  @override
  String get prefVolumeButtonsHint => 'Up: start or mark a lap. Down: stop or save.';

  @override
  String get horsesSearchHint => 'Name, registration, sire, dam';

  @override
  String get horsesSort => 'Sort';

  @override
  String horsesSortedBy(String sort) {
    return 'Sorted by: $sort';
  }

  @override
  String get horseSortName => 'Name';

  @override
  String get horseSortNameHint => 'A to Z';

  @override
  String get horseSortRegistered => 'Date added';

  @override
  String get horseSortRegisteredHint => 'Newest first';

  @override
  String get horseSortBirth => 'Date of birth';

  @override
  String get horseSortBirthHint => 'Youngest first; no date, at the end';

  @override
  String get horsesAdd => 'Add';

  @override
  String horsesFilterAll(int count) {
    return 'All $count';
  }

  @override
  String horsesFilterFavorites(int count) {
    return 'Favourites $count';
  }

  @override
  String horsesFilterNew(int count) {
    return 'New $count';
  }

  @override
  String horsesPendingChip(int count) {
    return '$count to upload';
  }

  @override
  String get horsesOfflineNote => 'No connection. Your changes are saved on the phone.';

  @override
  String get horsesEmptyTitle => 'You have no horses yet';

  @override
  String get horsesEmptyBody => 'Add the first one, or ask its owner to share the link with you.';

  @override
  String get horsesAddFirst => 'Add horse';

  @override
  String horsesNoResults(String query) {
    return 'No horse matches “$query”.';
  }

  @override
  String get horsesNoFavorites => 'No favourites yet. Tap a horse\'s star.';

  @override
  String get horsesNoNew => 'There are no new horses.';

  @override
  String get horsesLoading => 'Loading your horses…';

  @override
  String get genderUnassigned => 'Unassigned';

  @override
  String get genderStallion => 'Stallion';

  @override
  String get genderMare => 'Mare';

  @override
  String get genderGelding => 'Gelding';

  @override
  String get genderColt => 'Colt';

  @override
  String get genderFilly => 'Filly';

  @override
  String get accessOwner => 'Owner';

  @override
  String get accessTrainer => 'Trainer';

  @override
  String get accessGuest => 'Guest';

  @override
  String get accessBlocked => 'Blocked';

  @override
  String get accessOwnerHint => 'Does everything: trains, edits, shares and manages users.';

  @override
  String get accessTrainerHint => 'Trains and edits the details.';

  @override
  String get accessGuestHint => 'Only sees the profile and the workouts since it was shared.';

  @override
  String get accessBlockedHint => 'Can\'t see the horse; can only remove it from their list.';

  @override
  String horseAge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
      zero: 'Under 1 year',
    );
    return '$_temp0';
  }

  @override
  String horsePedigree(String sire, String dame) {
    return 'By $sire out of $dame';
  }

  @override
  String horsePedigreeSire(String sire) {
    return 'By $sire';
  }

  @override
  String horsePedigreeDame(String dame) {
    return 'Out of $dame';
  }

  @override
  String get horseUnnamed => 'Unnamed horse';

  @override
  String get horseNewBadge => 'NEW';

  @override
  String get horsePendingBadge => 'To upload';

  @override
  String horseGuestSince(String date) {
    return 'You see its workouts from $date, when it was shared with you';
  }

  @override
  String horseBlockedSince(String date) {
    return 'Blocked since $date';
  }

  @override
  String get horseTrain => 'Train';

  @override
  String get horseTrainHint => 'One tap: its workouts, or train if it has none. Double tap: train.';

  @override
  String get horseEdit => 'Edit';

  @override
  String get horseTrends => 'Trends';

  @override
  String get horseWorkouts => 'Workouts';

  @override
  String get horseUsers => 'Users';

  @override
  String get horseShare => 'Share';

  @override
  String get horseMoreActions => 'More actions';

  @override
  String get horseSchedule => 'Schedule';

  @override
  String get horseComingWithCalendar => 'Coming with the calendar';

  @override
  String get horseRemove => 'Remove from my list';

  @override
  String get horseRemoveHint => 'Others still have it';

  @override
  String get horseDeleteAll => 'Delete for everyone';

  @override
  String get horseDeleteAllHint => 'Owner only';

  @override
  String get horseFavoriteAdd => 'Mark as favourite';

  @override
  String get horseFavoriteRemove => 'Remove from favourites';

  @override
  String get horseFavoriteAdded => 'Added to favorites.';

  @override
  String get horseFavoriteRemoved => 'Removed from favorites.';

  @override
  String horseRemoveTitle(String name) {
    return 'Remove $name from your list?';
  }

  @override
  String get horseRemoveMessage => 'Others still have it. If it\'s shared with you again, it comes back.';

  @override
  String get horseRemoveConfirm => 'Remove';

  @override
  String horseRemoved(String name) {
    return '$name left your list';
  }

  @override
  String get horseLastOwner => 'You\'re the last Owner: delete it for everyone or make someone else Owner in Users.';

  @override
  String get horseTabData => 'Details';

  @override
  String get horseFieldGender => 'Sex';

  @override
  String get horseFieldBirth => 'Birth';

  @override
  String get horseFieldCoat => 'Coat';

  @override
  String get horseFieldRegistration => 'Registration';

  @override
  String get horseFieldSire => 'Sire';

  @override
  String get horseFieldDame => 'Dam';

  @override
  String get horseFieldBreed => 'Breed';

  @override
  String get horseFieldWeightHeight => 'Weight · Height';

  @override
  String horseWeightValue(String kg) {
    return '$kg kg';
  }

  @override
  String horseHeightValue(String hands) {
    return '$hands hands';
  }

  @override
  String horseBirthValue(String date, String age) {
    return '$date ($age)';
  }

  @override
  String horseGuestNotice(String date) {
    return 'You see the workouts from $date, when it was shared with you. Earlier ones aren\'t shown.';
  }

  @override
  String get horseGone => 'This horse is no longer on your list.';

  @override
  String get horseDetailTitle => 'Horse';

  @override
  String get horseNewTitle => 'New horse';

  @override
  String get horseEditTitle => 'Edit horse';

  @override
  String get horseFormSubtitle => 'Your horse\'s details';

  @override
  String get horseName => 'Name *';

  @override
  String get horseNameRequired => 'Type the name, at least 2 letters.';

  @override
  String get horseNameTaken => 'You already have a horse with that name. You can still save it.';

  @override
  String get horseGender => 'Sex *';

  @override
  String get horseCoat => 'Coat *';

  @override
  String get horseCoatHint => 'Colours the initials when there\'s no photo';

  @override
  String get horseBirth => 'Birth';

  @override
  String get horseOptional => 'Optional';

  @override
  String get horseRegistration => 'Registration';

  @override
  String get horseSire => 'Sire';

  @override
  String get horseDame => 'Dam';

  @override
  String get horseMoreData => 'More details: weight and height';

  @override
  String get horseWeight => 'Weight (kg)';

  @override
  String get horseHeight => 'Height (hands)';

  @override
  String get horseWeightInvalid => 'Type a weight between 0 and 9999.99.';

  @override
  String get horseHeightInvalid => 'Type a height between 0 and 99.99.';

  @override
  String get horseSave => 'Save';

  @override
  String get horseSaved => 'Changes saved.';

  @override
  String horseCreated(String name) {
    return '$name is on your list.';
  }

  @override
  String get horsePickDate => 'Choose';

  @override
  String get horseClearDate => 'No date';

  @override
  String get horseUsersTitle => 'Users';

  @override
  String get horseUsersYou => 'You';

  @override
  String horseUsersSince(String date) {
    return 'Since $date';
  }

  @override
  String horseUsersAccessTitle(String name) {
    return '$name\'s access';
  }

  @override
  String get horseUsersAccessHint => 'It\'s never left without an Owner: the server makes sure.';

  @override
  String get horseUsersRemove => 'Remove access';

  @override
  String horseUsersRemoveTitle(String horse, String name) {
    return 'Remove $horse from $name?';
  }

  @override
  String get horseUsersRemoveMessage => 'It leaves their list. You can share it again.';

  @override
  String get horseUsersChanged => 'Access changed';

  @override
  String get horseUsersRemoved => 'Access removed';

  @override
  String get horseUsersEmpty => 'No users.';

  @override
  String horseShareTitle(String name) {
    return 'Share $name';
  }

  @override
  String get horseShareMessage => 'Whoever opens the link will see it on their list, after accepting';

  @override
  String get horseShareLevels => 'Guest only sees. Trainer trains and edits the details. Owner does everything.';

  @override
  String get horseShareCreate => 'Create link';

  @override
  String horseShareExpires(String date) {
    return 'Expires on $date. Several people can use it until then.';
  }

  @override
  String get horseShareCopy => 'Copy';

  @override
  String get horseShareSend => 'Share';

  @override
  String get horseShareCopied => 'Link copied';

  @override
  String horseShareText(String name, String level, String url) {
    return '$name on EQUITIME CHRONOMETER ($level): $url';
  }

  @override
  String get shareReceiveTitle => 'A horse was shared with you';

  @override
  String shareReceiveFrom(String name) {
    return 'From $name';
  }

  @override
  String shareReceiveAs(String level) {
    return 'As $level';
  }

  @override
  String get shareReceiveAccept => 'Accept';

  @override
  String get shareReceiveLater => 'Not now';

  @override
  String get linkSignInToReceive => 'A horse was shared with you. Sign in and you\'ll see it to accept it.';

  @override
  String shareAccepted(String name) {
    return '$name is on your list';
  }

  @override
  String shareUpgraded(String level, String name) {
    return 'You\'re now $level of $name';
  }

  @override
  String shareSame(String name) {
    return 'You already had $name with that access or higher: nothing changes.';
  }

  @override
  String shareUpgradeNotice(String name, String current, String level) {
    return 'You already have $name as $current. When you accept, you become $level.';
  }

  @override
  String shareSameNotice(String name, String current) {
    return 'You already have $name as $current: this link changes nothing.';
  }

  @override
  String get shareViewHorse => 'View horse';

  @override
  String get shareBlocked => 'You\'re blocked on this horse: the link doesn\'t change that.';

  @override
  String get shareExpired => 'The link expired. Ask its owner for a new one.';

  @override
  String get shareNotFound => 'The link doesn\'t exist or no longer works.';

  @override
  String horseDeleteTitle(String name) {
    return 'Delete $name for everyone?';
  }

  @override
  String horseDeleteImpact(int users, int workouts) {
    String _temp0 = intl.Intl.pluralLogic(
      users,
      locale: localeName,
      other: '$users users lose it',
      one: '1 user loses it',
    );
    String _temp1 = intl.Intl.pluralLogic(
      workouts,
      locale: localeName,
      other: '$workouts workouts',
      one: '1 workout',
      zero: 'no workouts',
    );
    return '$_temp0, with $_temp1. It can\'t be undone.';
  }

  @override
  String get horseDeleteHint => 'If you only want to stop seeing it, use “Remove from my list”.';

  @override
  String get horseDeleteConfirm => 'Delete';

  @override
  String horseDeleted(String name) {
    return '$name was deleted for everyone';
  }

  @override
  String get pendingTitle => 'To upload';

  @override
  String get pendingSubtitle => 'Uploads by itself when the signal returns';

  @override
  String get pendingEmpty => 'Everything is uploaded.';

  @override
  String get pendingRetry => 'Retry now';

  @override
  String get pendingRetried => 'Trying again';

  @override
  String get pendingDiscard => 'Discard';

  @override
  String get pendingDiscardTitle => 'Discard this change?';

  @override
  String get pendingDiscardMessage => 'What you changed on this phone is lost and the cloud copy comes back.';

  @override
  String get pendingDiscarded => 'Change discarded';

  @override
  String get pendingNewHorse => 'New horse';

  @override
  String get pendingEdit => 'Edit';

  @override
  String get pendingMark => 'Favourite or new';

  @override
  String get pendingRemove => 'Remove from my list';

  @override
  String get pendingNewWorkout => 'New workout';

  @override
  String get pendingWorkoutEdit => 'Workout edit';

  @override
  String get pendingWorkoutDelete => 'Delete the workout';

  @override
  String get pendingComment => 'Comment';

  @override
  String get workoutNoHorse => 'No horse';

  @override
  String get pendingWaiting => 'Waiting for network';

  @override
  String get syncReasonForbidden => 'The owner removed your permission to edit it.';

  @override
  String get syncReasonBlocked => 'You were blocked on this horse.';

  @override
  String get syncReasonNotFound => 'The horse no longer exists or you no longer have access.';

  @override
  String get syncReasonLastOwner => 'You\'re the last Owner: delete it for everyone or make someone else Owner.';

  @override
  String get syncReasonAccessRemoved => 'This horse was removed from you; the change wasn\'t uploaded.';

  @override
  String get syncReasonHorseDeleted => 'It was deleted for everyone; the change wasn\'t uploaded.';

  @override
  String get syncReasonInvalid => 'The server didn\'t accept the details. Check them.';

  @override
  String get syncReasonWorkoutDeleted => 'It was deleted for everyone; your change was not uploaded.';

  @override
  String get syncReasonWorkoutNotFound => 'The workout no longer exists or you can no longer see it.';

  @override
  String get syncReasonHorseLocked => 'The workout already has a horse.';

  @override
  String get syncReasonLapsLocked => 'The laps can no longer be changed.';

  @override
  String syncReasonOther(String code) {
    return 'The server didn\'t accept it ($code).';
  }

  @override
  String get chronoTrackGateA => 'Gate A';

  @override
  String get chronoTrackGateB => 'Gate B';

  @override
  String get chronoStartLabel => 'Start';

  @override
  String get chronoStartHint => 'Tap the track to move it';

  @override
  String get chronoGestureStart => 'Start';

  @override
  String get chronoGestureLap => 'Lap';

  @override
  String get chronoGestureStop => 'Stop';

  @override
  String get chronoGestureSave => 'Save';

  @override
  String get chronoGestureTap => 'tap the screen';

  @override
  String get chronoGestureSwipeUp => 'swipe up';

  @override
  String get chronoGestureSwipeDown => 'swipe down';

  @override
  String get chronoGestureVolumeUp => 'or press volume up';

  @override
  String get chronoGestureVolumeDown => 'or press volume down';

  @override
  String chronoLapsToWire(int laps) {
    String _temp0 = intl.Intl.pluralLogic(
      laps,
      locale: localeName,
      other: '$laps laps to the finish',
      one: '1 lap to the finish',
      zero: 'at the finish',
    );
    return '$_temp0';
  }

  @override
  String chronoLapsMax(int laps) {
    return 'up to $laps laps';
  }

  @override
  String chronoLapOf(int lap, int max) {
    return 'Lap $lap of $max';
  }

  @override
  String chronoStoppedAt(String time) {
    return 'Stopped at $time';
  }

  @override
  String get chronoStopped => 'Stopped';

  @override
  String get chronoFinished => 'Finished';

  @override
  String get chronoTraceLabel => 'Line';

  @override
  String get chronoPickColorTitle => 'Line color';

  @override
  String get chronoPickSurfaceTitle => 'Surface';

  @override
  String get chronoHorsesTitle => 'Horses for this workout';

  @override
  String chronoHorsesHint(int max) {
    return 'Up to $max · one workout per horse';
  }

  @override
  String get chronoNoHorseHint => 'Only you see it; assign it later';

  @override
  String chronoHorsesDone(int count) {
    return 'Done · $count';
  }

  @override
  String chronoHorsesMax(int max) {
    return 'Up to $max horses per workout';
  }

  @override
  String get chronoDistanceTitle => 'What distance did it run?';

  @override
  String chronoDistanceHint(int laps, int expected) {
    String _temp0 = intl.Intl.pluralLogic(laps, locale: localeName, other: '$laps laps', one: '1 lap');
    return 'You timed $_temp0; the start calls for $expected.';
  }

  @override
  String chronoDistanceOption(int furlongs) {
    String _temp0 = intl.Intl.pluralLogic(furlongs, locale: localeName, other: '$furlongs furlongs', one: '1 furlong');
    return '$_temp0';
  }

  @override
  String get chronoDistanceStart => 'the start\'s distance';

  @override
  String get chronoDistancePerLap => 'one furlong per lap';

  @override
  String chronoWorkoutSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts saved',
      one: 'Workout saved',
    );
    return '$_temp0';
  }

  @override
  String get chronoView => 'View';

  @override
  String legacyRecovered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We recovered $count workouts from this phone',
      one: 'We recovered 1 workout from this phone',
    );
    return '$_temp0';
  }

  @override
  String get chronoExitTitle => 'Save the workout?';

  @override
  String get chronoExitBody => 'If you leave without saving, these times are lost.';

  @override
  String get chronoExitSave => 'Save and leave';

  @override
  String get chronoExitDiscard => 'Leave without saving';

  @override
  String chronoLapsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count laps', one: '1 lap');
    return '$_temp0';
  }

  @override
  String get chronoResumeTitle => 'A workout was left running';

  @override
  String chronoResumeStartedAt(String time) {
    return 'started at $time';
  }

  @override
  String get chronoResumeBody => 'The app closed while you were timing. The laps you marked are safe.';

  @override
  String get chronoResumeLate =>
      'More than 10 minutes have passed: it can no longer be resumed, but you can save what you marked.';

  @override
  String get chronoResume => 'Resume';

  @override
  String chronoResumeSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save the $count laps',
      one: 'Save the lap',
    );
    return '$_temp0';
  }

  @override
  String get chronoResumeDiscard => 'Discard';

  @override
  String get chronoResumeDiscarded => 'Workout discarded';

  @override
  String get chronoStartAtWire => 'At the finish';

  @override
  String get chronoTrackWire => 'Finish';

  @override
  String chronoWeatherCondition(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'thunderstorm': 'thunderstorm',
      'drizzle': 'drizzle',
      'lightRain': 'light rain',
      'sleet': 'sleet',
      'rain': 'rain',
      'snow': 'snow',
      'mist': 'mist',
      'fog': 'fog',
      'windy': 'windy',
      'clear': 'clear',
      'partlyCloudy': 'partly cloudy',
      'cloudy': 'cloudy',
      'overcast': 'overcast',
      'other': 'no data',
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
      'SW': 'SW',
      'W': 'W',
      'NW': 'NW',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get workoutsTitle => 'Workouts';

  @override
  String get workoutsFilters => 'Filters';

  @override
  String get workoutsHelp => 'Workouts help';

  @override
  String get workoutsEmpty => 'No workouts yet';

  @override
  String get workoutsEmptyBody => 'The workouts you time show up here, newest first.';

  @override
  String get workoutsEmptyFiltered => 'No workouts with these filters';

  @override
  String get workoutsClearFilters => 'Clear filters';

  @override
  String get workoutTabWork => 'Workout';

  @override
  String workoutTabGallery(int count) {
    return 'Gallery · $count';
  }

  @override
  String get workoutTabData => 'Details';

  @override
  String get galleryOpenFailed => 'Couldn\'t open the file.';

  @override
  String workoutDistanceValue(String start) {
    return 'Distance $start';
  }

  @override
  String workoutLapsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count laps', one: '1 lap');
    return '$_temp0';
  }

  @override
  String get workoutNoLaps => 'This workout has no laps.';

  @override
  String get lapsHeaderLap => 'Lap';

  @override
  String get lapsHeaderPartial => 'Split';

  @override
  String get lapsHeaderTotal => 'Total';

  @override
  String get lapsHeaderMph => 'mph';

  @override
  String get pagerPrevious => 'Previous';

  @override
  String get pagerNext => 'Next';

  @override
  String pagerCount(int index, int total) {
    return '$index of $total';
  }

  @override
  String get workoutToday => 'Today';

  @override
  String get workoutYesterday => 'Yesterday';

  @override
  String workoutDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get workoutShare => 'Share the workout';

  @override
  String get workoutAssign => 'Assign';

  @override
  String workoutOpenHorse(String name) {
    return 'Open the profile of $name';
  }

  @override
  String get workoutFavorite => 'Favorite';

  @override
  String get workoutPendingBadge => 'To upload';

  @override
  String workoutSession(int count) {
    return 'Session · $count horses';
  }

  @override
  String workoutSessionTitle(int count) {
    return 'Shared session ($count)';
  }

  @override
  String workoutSessionBody(String date) {
    return 'Timed together · $date';
  }

  @override
  String workoutBlockedSince(String date) {
    return 'Blocked since $date: you see the workouts up to that date, without changes.';
  }

  @override
  String get galleryAdd => 'Add';

  @override
  String get galleryAddTitle => 'Add to the gallery';

  @override
  String get galleryAddHint => 'It is saved on the phone first and uploads on its own.';

  @override
  String get galleryTakePhoto => 'Take photo';

  @override
  String get galleryRecordVideo => 'Record video';

  @override
  String get galleryFromPhone => 'Choose from phone';

  @override
  String get galleryWhoSees => 'WHO SEES IT?';

  @override
  String get galleryAudienceHint =>
      'Team: everyone with access to the horse. Public: also anyone who gets the workout link.';

  @override
  String galleryAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files added. They upload on their own.',
      one: 'File added. It uploads on its own.',
    );
    return '$_temp0';
  }

  @override
  String galleryRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files were not added: they are not photos or videos, or they are over the limit (photos 25 MB, videos 500 MB).',
      one: 'One file was not added: it is not a photo or video, or it is over the limit (photos 25 MB, videos 500 MB).',
    );
    return '$_temp0';
  }

  @override
  String get galleryDeleteTitle => 'Remove this file?';

  @override
  String get galleryDeleteBody => 'It is removed from the workout gallery for everyone.';

  @override
  String get galleryDelete => 'Remove';

  @override
  String get galleryRemoved => 'File removed.';

  @override
  String get galleryUploading => 'Uploading';

  @override
  String get galleryNotUploaded => 'Not uploaded';

  @override
  String get galleryNotUploadedHint => 'uploads when online';

  @override
  String galleryWaitWifi(String size) {
    return '$size · waiting for Wi-Fi';
  }

  @override
  String get galleryUploadNow => 'Upload now';

  @override
  String galleryQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files to upload',
      one: '1 file to upload',
    );
    return '$_temp0';
  }

  @override
  String galleryQueueWifi(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting for Wi-Fi',
      one: '1 waiting for Wi-Fi',
    );
    return '$_temp0';
  }

  @override
  String get galleryGrid => 'Grid';

  @override
  String get galleryList => 'List';

  @override
  String galleryAll(int count) {
    return 'All $count';
  }

  @override
  String galleryPhotos(int count) {
    return 'Photos $count';
  }

  @override
  String galleryVideos(int count) {
    return 'Videos $count';
  }

  @override
  String galleryAudios(int count) {
    return 'Audio $count';
  }

  @override
  String get galleryEmpty => 'This workout has no files.';

  @override
  String get galleryAudioDuring => 'During the workout';

  @override
  String get galleryAudioAfter => 'After the workout';

  @override
  String galleryVoiceNote(int index) {
    return 'Note $index';
  }

  @override
  String get galleryOpen => 'Open the file';

  @override
  String get audiencePublic => 'Public';

  @override
  String get audienceTeam => 'Team';

  @override
  String get audiencePrivate => 'Private';

  @override
  String get weatherTitle => 'Weather when timed';

  @override
  String get weatherNone => 'This workout has no weather data.';

  @override
  String get weatherTemperature => 'Temperature';

  @override
  String get weatherHumidity => 'Humidity';

  @override
  String get weatherWind => 'Wind';

  @override
  String get weatherTime => 'Time';

  @override
  String get workoutFieldDistance => 'Distance';

  @override
  String get workoutFieldSurface => 'Surface';

  @override
  String get workoutFieldCondition => 'Condition';

  @override
  String get workoutFieldType => 'Type';

  @override
  String get workoutFieldColor => 'Route color';

  @override
  String get workoutFieldTrainer => 'Trainer';

  @override
  String get workoutFieldJockey => 'Jockey';

  @override
  String get workoutFieldRacecourse => 'Racecourse';

  @override
  String get workoutColorHint => 'The color of the route on the track.';

  @override
  String get workoutSaved => 'Saved';

  @override
  String get workoutSavedPending => 'Saved on this phone; it uploads when the signal is back';

  @override
  String get commentsTitle => 'Comments';

  @override
  String get commentYours => 'Your comment';

  @override
  String get commentOnlyMe => 'Only me';

  @override
  String get commentVisible => 'Visible';

  @override
  String get commentVisibleSwitch => 'Visible to everyone';

  @override
  String get commentVisibleHint => 'Off: only you see it';

  @override
  String get commentAdd => 'Write a comment';

  @override
  String get commentField => 'Comment';

  @override
  String get commentSave => 'Save';

  @override
  String get commentDelete => 'Delete my comment';

  @override
  String get commentSaved => 'Comment saved';

  @override
  String get commentDeleted => 'Comment deleted';

  @override
  String get workoutDelete => 'Delete workout';

  @override
  String get workoutDeleteTitle => 'Delete this workout?';

  @override
  String get workoutDeleteMessage => 'It is deleted on your devices and in the cloud, with its laps and files.';

  @override
  String get workoutDeleteConfirm => 'Delete';

  @override
  String get workoutDeleted => 'Workout deleted';

  @override
  String get shareBasic => 'Basic information';

  @override
  String get shareBasicHint => 'Horse, times, laps and track';

  @override
  String get shareMore => 'More information';

  @override
  String get shareMoreHint => 'Trainer, jockey, type and racecourse';

  @override
  String sharePhotos(int count) {
    return 'Public photos ($count)';
  }

  @override
  String shareVideos(int count) {
    return 'Public videos ($count)';
  }

  @override
  String shareAudios(int count) {
    return 'Public voice notes ($count)';
  }

  @override
  String get shareNote => 'Team and private files never go through the link. The link is reused.';

  @override
  String get shareCopy => 'Copy';

  @override
  String get shareSend => 'Send';

  @override
  String get shareCopied => 'Link copied';

  @override
  String get shareNeedsNetwork => 'Sharing needs a connection.';

  @override
  String shareWorkoutText(String horse, String date, String time) {
    return '$horse · $date · $time';
  }

  @override
  String get filterTitle => 'Filter workouts';

  @override
  String get filterHint => 'They combine with each other';

  @override
  String get filterHorse => 'Horse';

  @override
  String get filterAll => 'All';

  @override
  String get filterAllFem => 'All';

  @override
  String get filterPick => 'Choose…';

  @override
  String get filterDistance => 'Distance';

  @override
  String get filterShort => 'Short 1-3F';

  @override
  String get filterMiddle => 'Middle 4-6F';

  @override
  String get filterGates => 'Gate A/B';

  @override
  String get filterDate => 'Date';

  @override
  String get filterAlways => 'Always';

  @override
  String filterDays(int count) {
    return '$count days';
  }

  @override
  String get filterClear => 'Clear';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $count workouts',
      one: 'See 1 workout',
      zero: 'No workouts',
    );
    return '$_temp0';
  }

  @override
  String get assignTitle => 'Assign horse';

  @override
  String get assignHint => 'Your horses where you can time';

  @override
  String get assignSearch => 'Search horse';

  @override
  String get assignCreate => 'Create horse';

  @override
  String get assignNone => 'You have no horses where you can time.';

  @override
  String get assignDone => 'Horse assigned';

  @override
  String get assignCreatedDone => 'Horse created and assigned';

  @override
  String get workoutFieldHorse => 'Horse';

  @override
  String get assignCurrent => 'Current';

  @override
  String get changeHorseTitle => 'Change horse';

  @override
  String changeHorseConfirmTitle(String horse) {
    return 'Move the workout to $horse?';
  }

  @override
  String changeHorseNow(String horse) {
    return 'now on $horse';
  }

  @override
  String get changeHorseLosingLabel => 'Will stop seeing it:';

  @override
  String changeHorseLosingNames(String names, String from, String to) {
    return '$names. They are on $from and not on $to.';
  }

  @override
  String changeHorseLosingCount(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users of $from who are not on $to.',
      one: '1 user of $from who is not on $to.',
    );
    return '$_temp0';
  }

  @override
  String changeHorseLosingGeneral(String from, String to) {
    return 'the users of $from who are not on $to.';
  }

  @override
  String changeHorseLosingNone(String from, String to) {
    return 'nobody: everyone on $from is on $to.';
  }

  @override
  String get changeHorseGainingLabel => 'Will see it';

  @override
  String changeHorseGaining(String horse) {
    return 'the users of $horse.';
  }

  @override
  String get changeHorseTravels => 'Its laps, comments and files go with the workout.';

  @override
  String get changeHorseOffline => 'No signal: it is saved on the phone and uploads by itself.';

  @override
  String changeHorseDone(String horse) {
    return 'Horse changed: $horse';
  }

  @override
  String namesAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String namesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count more', one: '1 more');
    return '$_temp0';
  }

  @override
  String get workoutsOpen => 'Workouts';

  @override
  String get horseSeeWorkouts => 'See its workouts';

  @override
  String get videoExitFullScreen => 'Exit full screen';

  @override
  String get videoFullScreen => 'Full screen';

  @override
  String get videoLoadFailed => 'The video could not be played.';

  @override
  String get videoMute => 'Mute';

  @override
  String get videoUnmute => 'Unmute';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoPlay => 'Play';

  @override
  String get videoPosition => 'Video position';

  @override
  String get videoRetry => 'Retry';

  @override
  String get videoSpeed => 'Speed';

  @override
  String get videoSpeedHint => 'Slower to see every step.';

  @override
  String get videoSpeedNormal => 'Normal';

  @override
  String get videoStepBack => 'Back an instant';

  @override
  String get videoStepForward => 'Forward an instant';

  @override
  String get videoUnsupported => 'This video is in a format the phone cannot play.';

  @override
  String get checkCurrent => 'current';

  @override
  String get docOpenInBrowser => 'Open in the browser';

  @override
  String get viewerShareFailed => 'The file could not be shared.';

  @override
  String get voicePlayFailed => 'Couldn\'t play this audio.';

  @override
  String get galleryRecordVoice => 'Record voice note';

  @override
  String get voiceRecording => 'Recording';

  @override
  String get voiceRecordingHint =>
      'Tap the button or “Done” to finish. If a call comes in, what you recorded so far is kept.';

  @override
  String get voiceStop => 'Stop recording';

  @override
  String get voiceDiscard => 'Discard';

  @override
  String get voiceDone => 'Done';

  @override
  String voiceOfMax(String max) {
    return 'of $max';
  }

  @override
  String get voiceMicTitle => 'Microphone needed';

  @override
  String get voiceMicHint =>
      'To record voice notes, Equitime Chronometer needs the microphone. You can allow it in your phone\'s settings.';

  @override
  String get voiceOpenSettings => 'Open settings';

  @override
  String get voiceStartFailed => 'Couldn\'t start recording. Please try again.';

  @override
  String get voiceLimitReached => 'The note reached 10 minutes and was saved.';

  @override
  String get voiceSaved => 'Voice note saved.';

  @override
  String get voiceDiscarded => 'Voice note discarded.';

  @override
  String get viewerShare => 'Share';

  @override
  String get filterHorses => 'Horses';

  @override
  String get filterHorsesHint => 'Check the ones you want to see. Workouts of any of them are shown.';

  @override
  String filterHorsesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Done ($count)', zero: 'Done');
    return '$_temp0';
  }

  @override
  String get galleryPhoto => 'Photo';

  @override
  String get galleryVideo => 'Video';

  @override
  String get errorWorkoutNotFound =>
      'This workout isn\'t in the cloud yet, or no longer exists. If you just made it, wait for it to upload.';

  @override
  String get errorForbidden => 'You don\'t have permission to do this with this workout.';

  @override
  String get errorAccessBlocked => 'Your access to this horse is blocked.';

  @override
  String get errorSessionCheck => 'Your session couldn\'t be confirmed with the cloud. Try again in a moment.';

  @override
  String get horseStatWorkouts => 'Workouts';

  @override
  String get horseStatLast => 'Last workout';

  @override
  String horseStatBest(String distance) {
    return 'Best $distance';
  }

  @override
  String get horseStatNone => '—';

  @override
  String get horseGroupIdentity => 'Identity';

  @override
  String get horseGroupPedigree => 'Pedigree';

  @override
  String get horseGroupMeasures => 'Measurements';

  @override
  String get horseFieldWeight => 'Weight';

  @override
  String get horseFieldHeight => 'Height';

  @override
  String horseBirthAge(String date, String age) {
    return '$date · $age';
  }

  @override
  String horseWorkoutsAll(int count) {
    return 'All · $count';
  }

  @override
  String horseWorkoutsWithMedia(int count) {
    return 'With files · $count';
  }

  @override
  String get horseWorkoutsNoMedia => 'None of this horse\'s workouts have files.';

  @override
  String horseScheduledTitle(String when) {
    return 'Scheduled · $when';
  }

  @override
  String get horseWorkoutsEmptyTitle => 'No workouts yet';

  @override
  String get horseWorkoutsEmptyBody => 'Time its first workout and it will show up here.';

  @override
  String get horseWorkoutsEmptyGuestTitle => 'No workouts to see yet';

  @override
  String get horseWorkoutsEmptyGuestBody => 'They will show up here when its Owner or Trainer times them.';

  @override
  String get horseWorkoutAdd => 'Add workout';

  @override
  String get horseWorkoutTotal => 'Total';

  @override
  String get horseWorkoutNew => 'New';

  @override
  String horseWorkoutOpen(String when) {
    return 'Open the workout of $when';
  }

  @override
  String get galleryAudio => 'Audio';

  @override
  String workoutPlaceAndHere(String place, String here) {
    return '$place local time ($here here)';
  }

  @override
  String get horseSortLast => 'Last workout';

  @override
  String get horseSortLastHint => 'Most recent first; without workouts, last';

  @override
  String horseCardLast(String summary) {
    return 'Last workout: $summary';
  }

  @override
  String get menuOpen => 'Open the menu';

  @override
  String get menuBrand => 'EQUITIME';

  @override
  String get menuViewProfile => 'See my profile';

  @override
  String get chronometerToolCamera => 'Camera';

  @override
  String get chronometerToolNote => 'Note';

  @override
  String get chronometerToolComment => 'Comment';

  @override
  String get chronometerToolSettings => 'Settings';

  @override
  String get chronometerToolSoon => 'Comes with the chronometer';

  @override
  String get menuBrandLine => 'CHRONOMETER';

  @override
  String get menuSectionTiming => 'Timing';

  @override
  String get menuSectionStable => 'Your stable';

  @override
  String get menuHintChronometer => 'Time a workout';

  @override
  String get menuHintWorkouts => 'What you timed, newest first';

  @override
  String get menuHintHorses => 'Profiles and access';

  @override
  String get menuHintTrends => 'How your horses are doing';

  @override
  String get menuHintCalendar => 'What\'s scheduled';

  @override
  String get menuHintMore => 'Profile, devices and settings';

  @override
  String get chronoWeatherLoading => 'Getting the weather…';

  @override
  String chronoWeatherLine(String temperature, String condition, String wind, String direction, String humidity) {
    return '$temperature °F · $condition · wind $wind mph $direction · humidity $humidity %';
  }

  @override
  String get chronoWeatherDenied => 'No weather: location permission is missing. Tap to allow it.';

  @override
  String get chronoWeatherServiceOff => 'No weather: the phone\'s location is off. Tap to turn it on.';

  @override
  String get chronoWeatherOffline => 'No connection: the weather is taken when the signal is back.';

  @override
  String get chronoWeatherUnavailable => 'Weather not available right now.';

  @override
  String get locationAskTitle => 'The weather of each workout';

  @override
  String get locationAskSubtitle => 'With your approximate location';

  @override
  String get locationAskBody =>
      'To save the track\'s temperature, wind and humidity with each workout, the app needs to know roughly where you are (within 1 km). Your location is not saved: only the weather.';

  @override
  String get locationAskAllow => 'Allow location';

  @override
  String get locationAskLater => 'Not now';

  @override
  String get permGranted => 'Allowed';

  @override
  String get permDenied => 'Denied';

  @override
  String get chronoNoteStop => 'Stop note';

  @override
  String chronoNoteRecording(String time) {
    return 'Recording note · $time';
  }

  @override
  String get chronoNoteKept => 'Note ready: it is saved with the workout.';

  @override
  String get chronoNoteDiscarded => 'Note discarded.';

  @override
  String get chronoNoteMicMissing => 'Microphone permission is missing.';

  @override
  String chronoCommentWith(String horses) {
    return '$horses · saved with the workout';
  }

  @override
  String get chronoCommentSave => 'Save comment';

  @override
  String get chronoCommentRemove => 'Remove comment';

  @override
  String get chronoCommentKept => 'Comment ready: it is saved with the workout.';

  @override
  String get chronoCommentRemoved => 'Comment removed.';

  @override
  String chronoNotesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count notes', one: '1 note');
    return '$_temp0';
  }

  @override
  String get chronoWithComment => 'with comment';

  @override
  String chronoMediaN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos and videos',
      one: '1 photo or video',
    );
    return '$_temp0';
  }

  @override
  String get chronoRecordStop => 'Stop recording';

  @override
  String get chronoCameraClose => 'Close the camera';

  @override
  String get chronoRecord => 'Record video';

  @override
  String get chronoCameraPhoto => 'Take photo';

  @override
  String get chronoRecordAudioOn => 'With your voice';

  @override
  String get chronoRecordAudioOff => 'Without your voice';

  @override
  String get chronoZoomPrecise => 'Precise';

  @override
  String get chronoZoomPowerful => 'Powerful';

  @override
  String get chronoVideoSaving => 'Saving the video…';

  @override
  String get chronoCameraIntroTitle => 'Use the camera';

  @override
  String get chronoCameraIntroBody =>
      'To photograph and film the workout with the chronometer on top. Next, your phone will ask for permission to use the camera and, on Android, the audio, so the chronometer sounds are in the video.';

  @override
  String get chronoCameraContinue => 'Continue';

  @override
  String get chronoCameraUnavailable => 'The camera could not be opened.';

  @override
  String get chronoCameraDeniedTitle => 'No camera access';

  @override
  String get chronoCameraDeniedBody => 'To use it, allow the camera for Equitime Chronometer in your phone settings.';

  @override
  String get chronoCameraOpenSettings => 'Open settings';

  @override
  String get chronoRecordDeclined => 'Not recorded: permission to record the screen was not given.';

  @override
  String get chronoRecordFailed => 'The screen could not be recorded.';

  @override
  String get chronoVideoFailed => 'The video could not be saved.';

  @override
  String get chronoPhotoFailed => 'The photo could not be taken.';

  @override
  String get chronoPhotoKept => 'Photo saved to your phone and with the workout.';

  @override
  String get chronoVideoKept => 'Video saved to your phone and with the workout.';

  @override
  String get chronoRecordTipTitle => 'Don\'t miss the start';

  @override
  String get chronoRecordTipBody =>
      'Next time, tap Record before the horse breaks: the video starts and the clock waits for your tap.';

  @override
  String get chronoRecordTipOk => 'Got it';

  @override
  String chronoRecordTipCount(int shown, int times) {
    return '$shown of $times';
  }

  @override
  String get chronoPhoneCopyFailed => 'It stays with the workout, but it could not be saved to the phone\'s photos.';

  @override
  String get chronoBigFileTitle => 'Large file';

  @override
  String chronoBigFileBody(String size) {
    return 'This video is $size and you are on mobile data. Uploading it may take several minutes and fail if the signal is weak. On Wi-Fi it uploads by itself.';
  }

  @override
  String get chronoBigFileUpload => 'Upload now';

  @override
  String get chronoBigFileLater => 'Leave for later';

  @override
  String get chronoBigFileHint => 'You can change this in More → Chronometer preferences.';

  @override
  String get prefVideos => 'Videos';

  @override
  String get prefBigVideo => 'Large videos on mobile data';

  @override
  String get prefBigVideoSubtitle => 'Over 25 MB, without Wi-Fi. This phone only';

  @override
  String get prefBigVideoHint =>
      'What to do with a video over 25 MB when there is no Wi-Fi. It applies to this phone only, because each phone has its own data plan.';

  @override
  String get prefBigVideoAsk => 'Ask';

  @override
  String get prefBigVideoAlways => 'Always upload';

  @override
  String get prefBigVideoWifi => 'Wi-Fi only';

  @override
  String get prefSavedPhone => 'Saved on this phone.';

  @override
  String chronoCameraCaption(String horse, String start) {
    return '$horse · $start';
  }

  @override
  String get calendarPrevious => 'Previous';

  @override
  String get calendarNext => 'Next';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarWeek => 'Week';

  @override
  String calendarDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count done', one: '1 done');
    return '$_temp0';
  }

  @override
  String calendarScheduledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count scheduled', one: '1 scheduled');
    return '$_temp0';
  }

  @override
  String calendarFilterAll(int count) {
    return 'All · $count';
  }

  @override
  String calendarFilterDone(int count) {
    return 'Done · $count';
  }

  @override
  String calendarFilterScheduled(int count) {
    return 'Scheduled · $count';
  }

  @override
  String calendarDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
      zero: 'Nothing yet',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmpty => 'No workouts on this day.';

  @override
  String get calendarScheduleDay => 'Schedule this day';

  @override
  String get calendarLongPressHint => 'Also: press and hold a day from today on.';

  @override
  String get scheduleTitle => 'Schedule a workout';

  @override
  String get scheduleMenuHint => 'Pick day, time, horses and distance';

  @override
  String get scheduleWhen => 'When';

  @override
  String get scheduleHour => 'Time';

  @override
  String get scheduleTomorrow => 'Tomorrow';

  @override
  String get scheduleHorses => 'Horses';

  @override
  String scheduleHorsesCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String get scheduleAddHorse => 'Add horse';

  @override
  String scheduleRemoveHorse(String horse) {
    return 'Remove $horse';
  }

  @override
  String get scheduleDistance => 'Distance';

  @override
  String get scheduleComment => 'Comment (optional)';

  @override
  String get scheduleCommentHint => 'For example: new rider, easy at the start.';

  @override
  String get scheduleAction => 'Schedule';

  @override
  String scheduleDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Workout scheduled for $count horses.',
      one: 'Workout scheduled.',
    );
    return '$_temp0';
  }

  @override
  String get schedulePickTitle => 'When?';

  @override
  String scheduleHoursFor(String day) {
    return 'Time · $day';
  }

  @override
  String get scheduleOtherHour => 'Other time';

  @override
  String get scheduleReady => 'Done';

  @override
  String get scheduleNeedHorse => 'Pick at least one horse.';

  @override
  String get schedulePast => 'That time has passed: pick a later one.';

  @override
  String get scheduleNoHorses => 'You have no horses you can time.';

  @override
  String get scheduledLabel => 'Scheduled';

  @override
  String scheduledBy(String name) {
    return 'by $name';
  }

  @override
  String get scheduledMissed => 'Not done';

  @override
  String get scheduledRun => 'Open in the chronometer';

  @override
  String get scheduledRunTitle => 'Will you time it?';

  @override
  String scheduledRunBy(String name) {
    return 'Scheduled by $name.';
  }

  @override
  String scheduledWaits(String name, String time) {
    return 'Timed by $name. You can do it from $time.';
  }

  @override
  String scheduledLate(String name) {
    return 'The time has passed and $name hasn\'t timed it.';
  }

  @override
  String get scheduledSomeone => 'the person who scheduled it';

  @override
  String get scheduledRunYours => 'The workout will be under your name.';

  @override
  String get scheduledRunConfirm => 'Yes, time it';

  @override
  String get scheduledDeleteTitle => 'Delete the scheduled workout?';

  @override
  String scheduledDeleteBody(String when, String horses) {
    return '$when · $horses. It is deleted for everyone who sees it.';
  }

  @override
  String get scheduledDeleted => 'Scheduled workout deleted.';

  @override
  String chronoScheduledFor(String when) {
    return 'Scheduled: $when';
  }

  @override
  String chronoScheduledForToday(String time) {
    return 'Scheduled: $time';
  }

  @override
  String get chronoScheduledBandHint => 'Saving completes it';

  @override
  String get chronoScheduledDrop => 'Don\'t use the scheduled workout';

  @override
  String get chronoTodayScheduled => 'Scheduled today';

  @override
  String chronoTodayScheduledCount(int count) {
    return 'Scheduled today: $count';
  }

  @override
  String get chronoTodayPickHint => 'Tap one to time it.';

  @override
  String get chronoTodayDeleteHint => 'Swipe it left to delete it.';

  @override
  String get chronoBusy => 'Finish the current workout first.';

  @override
  String get reminderSoonTitle => 'Workout in 5 minutes';

  @override
  String get reminderNowTitle => 'Time for the workout';

  @override
  String get reminderChannel => 'Equitime alerts';

  @override
  String get reminderChannelHint => 'Reminders of scheduled workouts and alerts about your horses';

  @override
  String get reminderOpen => 'Open';

  @override
  String get reminderAskTitle => 'Shall we notify you?';

  @override
  String get reminderAskBody =>
      'We remind you 5 minutes before and on time for every scheduled workout, and let you know when someone schedules or finishes a workout of your horses. No advertising.';

  @override
  String get reminderAskOption => 'Equitime alerts';

  @override
  String get reminderAskOptionHint => 'You can change it anytime in your phone settings.';

  @override
  String get reminderAskLater => 'Not now';

  @override
  String get reminderAskAllow => 'Allow';

  @override
  String get reminderExactTitle => 'Reminders right on time?';

  @override
  String get reminderExactBody =>
      'Android may delay reminders by a few minutes. With “Alarms & reminders” on, the 5-minute and the on-time reminders arrive on time.';

  @override
  String get reminderExactOpen => 'Open the setting';

  @override
  String pushScheduledBy(String name) {
    return '$name scheduled a workout';
  }

  @override
  String pushExecutedBy(String name) {
    return '$name finished a workout';
  }

  @override
  String get pushSomeone => 'Someone';

  @override
  String get moreSectionNotices => 'Alerts';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifRowHint => 'What\'s scheduled and finished on your horses';

  @override
  String notifUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
      zero: 'All read',
    );
    return '$_temp0';
  }

  @override
  String get notifActive => 'Active';

  @override
  String get notifArchivedTab => 'Archived';

  @override
  String get notifReadAll => 'Mark all as read';

  @override
  String get notifAllRead => 'All marked as read.';

  @override
  String get notifArchive => 'Archive';

  @override
  String get notifArchivedDone => 'Notification archived.';

  @override
  String get notifUndo => 'Undo';

  @override
  String get notifRestore => 'Restore';

  @override
  String get notifRestored => 'Notification restored.';

  @override
  String get notifEmpty => 'You have no notifications.';

  @override
  String get notifEmptyArchived => 'You have no archived notifications.';

  @override
  String get notifTypeGeneral => 'Alert';

  @override
  String get notifUnreadOne => 'Unread';

  @override
  String get notifYesterday => 'yesterday';

  @override
  String get errorNotificationNotFound => 'This notification no longer exists.';

  @override
  String get liveButton => 'LIVE';

  @override
  String get liveButtonOff => 'Go live';

  @override
  String liveWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count watching',
      one: '1 watching',
      zero: 'No one watching',
    );
    return '$_temp0';
  }

  @override
  String liveWithWatching(int count) {
    return 'LIVE · $count watching';
  }

  @override
  String liveStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You are live. We let $count people know.',
      one: 'You are live. We let 1 person know.',
      zero: 'You are live.',
    );
    return '$_temp0';
  }

  @override
  String get liveOffline => 'No connection. You will go live when the signal is back.';

  @override
  String get liveLost => 'The broadcast stopped. The chronometer keeps going.';

  @override
  String get liveNoAudienceTitle => 'No one else can see this horse';

  @override
  String get liveNoAudienceBody => 'Only people with access to the horse can watch live. Right now that is only you.';

  @override
  String get liveNoAudienceShare => 'Share the horse';

  @override
  String get liveNoAudienceAsk => 'Ask the owner to share it.';

  @override
  String get liveNoHorseTitle => 'Pick a horse to go live';

  @override
  String get liveNoHorseBody => 'People with access to the horse in the workout can watch live.';

  @override
  String get liveNoHorsePick => 'Pick a horse';

  @override
  String get liveStopTitle => 'Stop broadcasting?';

  @override
  String liveStopWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are watching',
      one: '1 person is watching',
      zero: 'No one is watching right now',
    );
    return '$_temp0';
  }

  @override
  String get liveStopBody => 'The chronometer keeps running. They will see the workout when you save it.';

  @override
  String get liveStopBodyReady => 'You can go live again whenever you want.';

  @override
  String get liveStopConfirm => 'Stop broadcasting';

  @override
  String get liveStopKeep => 'Stay live';

  @override
  String get liveTitle => 'Live';

  @override
  String get liveNowTitle => 'Live now';

  @override
  String liveNowCount(int count) {
    return 'Live now: $count';
  }

  @override
  String get liveNowHint => 'Tap one to watch it.';

  @override
  String liveTimedBy(String name) {
    return 'Timed by $name';
  }

  @override
  String get liveEndedBadge => 'ENDED';

  @override
  String get liveWaitingStart => 'Waiting for the start';

  @override
  String liveLastLap(int lap) {
    String _temp0 = intl.Intl.pluralLogic(
      lap,
      locale: localeName,
      other: 'Last lap received: $lap',
      zero: 'No laps yet',
    );
    return '$_temp0';
  }

  @override
  String liveNoSignal(String time, String name) {
    return 'No signal from the track since $time. Waiting for $name…';
  }

  @override
  String liveNewPhoto(String name) {
    return 'New photo from $name';
  }

  @override
  String liveNewNote(String name) {
    return 'New voice note from $name';
  }

  @override
  String get liveSee => 'View';

  @override
  String get liveNewTag => 'NEW';

  @override
  String get liveComment => 'Comment';

  @override
  String liveNotes(int count) {
    return 'Voice notes ($count)';
  }

  @override
  String livePhotos(int count) {
    return 'Photos ($count)';
  }

  @override
  String get liveOpenWorkout => 'View workout';

  @override
  String get liveVideoLater => 'If there is a video, it will show in the workout once it is uploaded.';

  @override
  String liveSavingWorkout(String name) {
    return '$name is saving the workout…';
  }

  @override
  String liveStoppedBody(String name) {
    return '$name stopped broadcasting. You will see the workout once it is saved.';
  }

  @override
  String liveDiscardedBody(String name) {
    return '$name discarded this workout.';
  }

  @override
  String get liveTimeoutBody => 'The signal from the track was lost. If it returns, it continues here.';

  @override
  String get liveGoneTitle => 'This broadcast is no longer available.';

  @override
  String livePushReady(String name) {
    return '$name is about to start timing';
  }

  @override
  String livePushRunning(String name) {
    return '$name is timing now';
  }

  @override
  String get trendsSummary => 'Summary';

  @override
  String get trendsHorses => 'Horses';

  @override
  String get trendsWorkouts => 'Workouts';

  @override
  String get trendsScheduled => 'Scheduled';

  @override
  String get trendsActive => 'Active in 30 days';

  @override
  String get trendsPeriod7 => '7 days';

  @override
  String get trendsPeriod30 => '30 days';

  @override
  String get trendsPeriod90 => '90 days';

  @override
  String get trendsPeriodYear => '1 year';

  @override
  String get trendsPeriodAll => 'All';

  @override
  String get trendsBestTimes => 'Best times';

  @override
  String trendsWorkoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count workouts', one: '1 workout');
    return '$_temp0';
  }

  @override
  String get trendsFirst => 'First';

  @override
  String get trendsLast => 'Last, to the finish';

  @override
  String get trendsAfter => 'After the finish';

  @override
  String get trends200 => '200 m';

  @override
  String get trends400 => '400 m';

  @override
  String get trendsNoTime => 'No times';

  @override
  String trendsIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts don\'t count for best times',
      one: '1 workout doesn\'t count for best times',
    );
    return '$_temp0';
  }

  @override
  String get trendsWhy => 'See why';

  @override
  String get trendsWhyTitle => 'Which workouts count';

  @override
  String get trendsWhyLapTitle => 'Laps of 9 seconds or more';

  @override
  String get trendsWhyLapBody =>
      'No horse covers 200 meters in less. A shorter lap is usually an extra tap, and that workout doesn\'t count.';

  @override
  String get trendsWhyWireTitle => 'To the finish';

  @override
  String get trendsWhyWireBody =>
      'Best by distance uses the time to the finish. A workout that didn\'t get there is left out.';

  @override
  String get trendsWhyCompleteTitle => 'With all its laps';

  @override
  String get trendsWhyCompleteBody => 'If a lap is missing or the distance is unknown, that workout doesn\'t count.';

  @override
  String get trendsWhyKeptTitle => 'Nothing is deleted';

  @override
  String get trendsWhyKeptBody => 'All your workouts are still in Workouts.';

  @override
  String get trendsGotIt => 'Got it';

  @override
  String get trendsByDistance => 'Best by distance';

  @override
  String get trendsToWire => 'to the finish';

  @override
  String get trendsSurfaces => 'Workouts by surface';

  @override
  String get trendsDistances => 'Workouts by distance';

  @override
  String get trendsUnknown => 'Unknown';

  @override
  String trendsEmptyDays(int days) {
    return 'No workouts in the last $days days';
  }

  @override
  String get trendsEmptyYear => 'No workouts in the last year';

  @override
  String get trendsEmptyBody => 'Choose another period, or see all workouts.';

  @override
  String get trendsSeeAll => 'See all';

  @override
  String get trendsNewTitle => 'See how your horses are doing here';

  @override
  String get trendsNewBody => 'Time your first workout and their best times will appear.';

  @override
  String get trendsChronometer => 'Chronometer';

  @override
  String get trendsHorseNewTitle => 'See how this horse is doing here';

  @override
  String get trendsHorseNewBody => 'Its best times will appear once it has workouts.';

  @override
  String trendsDistanceChip(String distance, int count) {
    return '$distance · $count';
  }

  @override
  String trendsBestOf(String distance) {
    return 'Best $distance';
  }

  @override
  String trendsBestOfOn(String distance, String day) {
    return 'Best $distance\n$day';
  }

  @override
  String trendsAverageOf(String distance) {
    return 'Average $distance';
  }

  @override
  String trendsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get trendsBetween => 'Between workouts';

  @override
  String trendsLastOf(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count of $distance',
      one: 'One $distance workout',
    );
    return '$_temp0';
  }

  @override
  String get trendsLapSeconds => 'seconds per lap';

  @override
  String get trendsLegendToWire => 'To the finish';

  @override
  String get trendsBestTag => 'Best';

  @override
  String trendsLapsLabel(String laps) {
    return 'Laps: $laps';
  }

  @override
  String get trendsLegendLow => 'Under 9 seconds';

  @override
  String get trendsTagIgnored => 'Doesn\'t count';

  @override
  String get trendsTagShort => 'Short of the finish';

  @override
  String trendsNotice(String distance) {
    return 'This horse has no best $distance time yet';
  }

  @override
  String trendsNoticeOne(String day, String reason) {
    return 'Its $day workout doesn\'t count. $reason';
  }

  @override
  String trendsNoticeOneShort(String day, String reason) {
    return 'Its $day workout didn\'t reach the finish. $reason';
  }

  @override
  String trendsNoticeMany(int count, String distance) {
    return 'None of its $count $distance workouts in this period can be used for the best time. See why below, on each one.';
  }

  @override
  String trendsReasonLap(int lap, String time) {
    return 'Lap $lap took $time seconds (minimum 9).';
  }

  @override
  String trendsReasonLaps(int count) {
    return '$count laps under 9 seconds.';
  }

  @override
  String get trendsReasonUnmeasured => 'A lap is missing, or the laps don\'t match the distance.';

  @override
  String trendsReasonShort(int laps, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      laps,
      locale: localeName,
      other: 'It has $laps of the $total laps to the finish.',
      one: 'It has 1 of the $total laps to the finish.',
    );
    return '$_temp0';
  }

  @override
  String get trendsAllDistances => 'all distances';

  @override
  String get workoutReceiveTitle => 'A workout was shared with you';

  @override
  String workoutReceiveSummary(String date, String distance, String time) {
    return '$date · $distance in $time';
  }

  @override
  String get workoutReceiveSee => 'You\'ll see it in Workouts marked «Shared».';

  @override
  String workoutReceiveChose(String name, String list) {
    return 'You see what $name chose to share: $list.';
  }

  @override
  String get workoutReceiveLaps => 'laps';

  @override
  String get workoutReceiveDetails => '«More information»';

  @override
  String get workoutReceivePhotos => 'photos';

  @override
  String get workoutReceiveVideos => 'videos';

  @override
  String get workoutReceiveAudios => 'audio';

  @override
  String get workoutReceiveAnd => 'and';

  @override
  String get workoutReceiveReadOnly => 'Read only: you don\'t comment or see comments.';

  @override
  String get workoutReceiveNoAccess => 'It doesn\'t give you access to the horse.';

  @override
  String workoutReceiveBefore(String horse) {
    return 'You have $horse as Guest and this workout is from before you joined. You add it as shared.';
  }

  @override
  String workoutReceiveBlocked(String horse) {
    return 'You\'re blocked on $horse: this link doesn\'t change that.';
  }

  @override
  String get workoutReceiveAdd => 'Add';

  @override
  String get workoutReceiveAdded => 'Added to your workouts';

  @override
  String get workoutReceiveNotFound => 'We couldn\'t find this workout';

  @override
  String get workoutReceiveNotFoundBody => 'It may have been deleted or can no longer be shared.';

  @override
  String workoutReceivedPill(String name) {
    return 'Shared · $name';
  }

  @override
  String get workoutReceivedPillNoName => 'Shared';

  @override
  String get workoutReceivedRemove => 'Remove from my account';

  @override
  String get workoutReceivedRemoved => 'Removed from your account';

  @override
  String get workoutReceivedMenu => 'More workout options';

  @override
  String get linkSignInToReceiveWorkout => 'A workout was shared with you. Sign in and you\'ll see it.';

  @override
  String get workoutReceivedRemoveHint => 'It isn\'t deleted for anyone else.';
}
