import 'package:flutter_starter_kit/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig.parse', () {
    test('returns the config for a known flavor', () {
      final config = AppConfig.parse(
        flavor: 'staging',
        baseUrl: 'https://staging.example.com',
      );

      expect(config.environment, AppEnvironment.staging);
      expect(config.baseUrl, 'https://staging.example.com');
      expect(config.isProduction, isFalse);
    });

    test('throws when the flavor is missing or unknown', () {
      for (final flavor in [null, 'qa']) {
        expect(
          () => AppConfig.parse(flavor: flavor, baseUrl: 'https://example.com'),
          throwsStateError,
        );
      }
    });

    test('throws when the base URL is missing or invalid', () {
      for (final baseUrl in ['', 'example.com']) {
        expect(
          () => AppConfig.parse(flavor: 'dev', baseUrl: baseUrl),
          throwsStateError,
        );
      }
    });
  });
}
