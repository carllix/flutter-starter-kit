import 'package:flutter_starter_kit/core/error/app_exception.dart';
import 'package:flutter_starter_kit/l10n/l10n.dart';

extension ErrorMessage on Object {
  String toMessage(AppLocalizations l10n) => switch (this) {
    final AppException exception => switch (exception) {
      OfflineException() => l10n.errorOffline,
      RequestTimeoutException() => l10n.errorTimeout,
      UnauthorizedException() => l10n.errorUnauthorized,
      ServerException() => l10n.errorServer,
      RequestException(:final message) => message ?? l10n.errorUnknown,
      UnknownException() => l10n.errorUnknown,
    },
    _ => l10n.errorUnknown,
  };
}
