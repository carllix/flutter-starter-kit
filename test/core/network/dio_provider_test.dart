import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter_kit/core/config/app_config.dart';
import 'package:flutter_starter_kit/core/network/dio_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Dio createDio(AppEnvironment environment) => ProviderContainer.test(
    overrides: [
      appConfigProvider.overrideWithValue(
        AppConfig(environment: environment, baseUrl: 'https://example.com'),
      ),
    ],
  ).read(dioProvider);

  group('dioProvider', () {
    test('uses the base URL from the config', () {
      final dio = createDio(AppEnvironment.dev);

      expect(dio.options.baseUrl, 'https://example.com');
    });

    test('logs requests outside production only', () {
      final dev = createDio(AppEnvironment.dev);
      final production = createDio(AppEnvironment.production);

      expect(dev.interceptors.whereType<LogInterceptor>(), hasLength(1));
      expect(production.interceptors.whereType<LogInterceptor>(), isEmpty);
    });
  });
}
