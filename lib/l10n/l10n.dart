import 'package:flutter/widgets.dart';
import 'package:flutter_starter_kit/l10n/generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
