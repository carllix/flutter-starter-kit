// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeTitle => 'Home';

  @override
  String get retry => 'Try again';

  @override
  String get errorOffline =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorTimeout =>
      'The server took too long to respond. Try again in a moment.';

  @override
  String get errorUnauthorized =>
      'You don\'t have access. Please sign in again.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Try again later.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';
}
