import 'package:flutter_starter_kit/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpWithLocale(WidgetTester tester, Locale locale) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) => Text(context.l10n.retry)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('follows the device language when supported', (tester) async {
    await pumpWithLocale(tester, const Locale('en'));

    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('falls back to Indonesian for other languages', (tester) async {
    await pumpWithLocale(tester, const Locale('ja'));

    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
