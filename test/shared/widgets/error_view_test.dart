import 'package:flutter_starter_kit/core/error/app_exception.dart';
import 'package:flutter_starter_kit/l10n/generated/app_localizations_id.dart';
import 'package:flutter_starter_kit/l10n/l10n.dart';
import 'package:flutter_starter_kit/shared/widgets/error_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final l10n = AppLocalizationsId();

  Future<void> pumpErrorView(
    WidgetTester tester,
    Object error, {
    VoidCallback? onRetry,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ErrorView(error: error, onRetry: onRetry),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows a message that matches the error', (tester) async {
    final messages = <Object, String>{
      const OfflineException(): l10n.errorOffline,
      const RequestTimeoutException(): l10n.errorTimeout,
      const UnauthorizedException(): l10n.errorUnauthorized,
      const ServerException(statusCode: 500): l10n.errorServer,
      const RequestException(statusCode: 422, message: 'Nama wajib diisi'):
          'Nama wajib diisi',
      const RequestException(statusCode: 404): l10n.errorUnknown,
      const UnknownException(null): l10n.errorUnknown,
      Exception('not an AppException'): l10n.errorUnknown,
    };

    for (final MapEntry(key: error, value: message) in messages.entries) {
      await pumpErrorView(tester, error);

      expect(find.text(message), findsOneWidget, reason: '$error');
    }
  });

  testWidgets('calls onRetry when the button is tapped', (tester) async {
    var retries = 0;
    await pumpErrorView(
      tester,
      const OfflineException(),
      onRetry: () => retries++,
    );

    await tester.tap(find.text(l10n.retry));

    expect(retries, 1);
  });

  testWidgets('hides the button when retry is not available', (tester) async {
    await pumpErrorView(tester, const OfflineException());

    expect(find.text(l10n.retry), findsNothing);
  });
}
