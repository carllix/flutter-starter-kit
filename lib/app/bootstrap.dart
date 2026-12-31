import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter_kit/app/app.dart';
import 'package:flutter_starter_kit/core/config/app_config.dart';

void bootstrap() {
  final config = AppConfig.fromEnvironment();

  runApp(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const App(),
    ),
  );
}
