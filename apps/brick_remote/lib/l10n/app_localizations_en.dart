// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Brick Remote';

  @override
  String get homeTitle => 'Remotes';

  @override
  String get homeEmptyTitle => 'No remotes yet';

  @override
  String get homeEmptyMessage =>
      'Adding a TV is not available in this version yet.';

  @override
  String get homeRetry => 'Try again';

  @override
  String get homeFailureLocked =>
      'Your saved remotes could not be unlocked on this device.';

  @override
  String get homeFailureNewerData =>
      'This data was saved by a newer version of Brick Remote. Update the app to open it.';

  @override
  String homeFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }
}
