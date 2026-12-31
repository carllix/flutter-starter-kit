import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_config.g.dart';

enum AppEnvironment { dev, staging, production }

class AppConfig {
  const new({required this.environment, required this.baseUrl});

  factory parse({required String? flavor, required String baseUrl}) {
    final environment = AppEnvironment.values.asNameMap()[flavor];
    if (environment == null) {
      throw StateError(
        'Unknown flavor "$flavor". Run the app with --flavor dev, staging, '
        'or production.',
      );
    }

    final uri = Uri.tryParse(baseUrl);
    if (uri == null || !uri.isScheme('https') && !uri.isScheme('http')) {
      throw StateError(
        'BASE_URL is missing or invalid. Run the app with '
        '--dart-define-from-file=config/$flavor.json.',
      );
    }

    return AppConfig(environment: environment, baseUrl: baseUrl);
  }

  factory fromEnvironment() => AppConfig.parse(
    flavor: appFlavor,
    baseUrl: const String.fromEnvironment('BASE_URL'),
  );

  final AppEnvironment environment;
  final String baseUrl;

  bool get isProduction => environment == AppEnvironment.production;
}

@Riverpod(keepAlive: true)
AppConfig appConfig(Ref ref) => AppConfig.fromEnvironment();
