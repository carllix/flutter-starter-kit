import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _package = 'package:flutter_starter_kit/';

const _forbiddenInDomain = [
  'package:dio/',
  'package:flutter/',
  'package:flutter_riverpod/',
  'package:material_ui/',
  'package:riverpod_annotation/',
];

bool isAllowed({required String file, required String import}) {
  final source = file.split('/');
  final isDomain =
      source.first == 'features' && source.length > 2 && source[2] == 'domain';

  if (!import.startsWith(_package)) {
    return !isDomain || !_forbiddenInDomain.any(import.startsWith);
  }

  final target = import.substring(_package.length).split('/');

  switch (source.first) {
    case 'core':
      return !['app', 'features', 'shared'].contains(target.first);
    case 'shared':
      return !['app', 'features'].contains(target.first);
    case 'features':
      if (target.first == 'app') return false;
      if (target.first != 'features') return true;
      if (isDomain && target[2] != 'domain') return false;
      return target[1] == source[1] ||
          target[2] == 'domain' ||
          target[2] == '${target[1]}_providers.dart';
    default:
      return true;
  }
}

void main() {
  test('import rules accept and reject the expected cases', () {
    const orders = 'features/orders/presentation/order_screen.dart';
    const ordersDomain = 'features/orders/domain/submit_order.dart';

    final allowed = [
      (orders, '${_package}core/theme/app_theme.dart'),
      (orders, '${_package}features/orders/data/orders_api.dart'),
      (orders, '${_package}features/customers/domain/customer.dart'),
      (orders, '${_package}features/customers/customers_providers.dart'),
      ('app/app.dart', '${_package}features/orders/data/orders_api.dart'),
    ];
    final rejected = [
      ('core/network/dio.dart', '${_package}features/orders/domain/order.dart'),
      ('shared/widgets/a.dart', '${_package}app/app.dart'),
      (orders, '${_package}app/router/app_router.dart'),
      (orders, '${_package}features/customers/data/customers_api.dart'),
      (ordersDomain, '${_package}features/orders/data/orders_api.dart'),
      (ordersDomain, 'package:dio/dio.dart'),
    ];

    for (final (file, import) in allowed) {
      expect(
        isAllowed(file: file, import: import),
        isTrue,
        reason: import,
      );
    }
    for (final (file, import) in rejected) {
      expect(
        isAllowed(file: file, import: import),
        isFalse,
        reason: import,
      );
    }
  });

  test('lib follows the import rules', () {
    final directive = RegExp(
      r'''^(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    final violations = <String>[];

    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/').replaceFirst('lib/', '');

      for (final match in directive.allMatches(file.readAsStringSync())) {
        final import = match.group(1)!;
        if (!isAllowed(file: path, import: import)) {
          violations.add('$path imports $import');
        }
      }
    }

    expect(violations, isEmpty);
  });
}
