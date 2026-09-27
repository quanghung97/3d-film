import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `core/notifications` is the FCM transport boundary: permission, token and
/// typed push events. Navigation, routing and toasts belong to app/router
/// composition, so importing the router or any presentation code from here
/// would put UI decisions back inside the transport.
void main() {
  test('the push transport imports no router or presentation code', () {
    final offenders = <String, List<String>>{};

    for (final file
        in Directory('lib/core/notifications')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))) {
      final forbidden = file
          .readAsLinesSync()
          .where(_isImport)
          .where(
            (line) =>
                line.contains('package:lifelight/presentation/') ||
                line.contains('package:lifelight/app/router/') ||
                line.contains('package:lifelight/common/widgets/toast/') ||
                line.contains('package:go_router/'),
          )
          .toList();
      if (forbidden.isNotEmpty) offenders[file.path] = forbidden;
    }

    expect(offenders, isEmpty);
  });
}

bool _isImport(String line) {
  final trimmed = line.trimLeft();
  return trimmed.startsWith('import ') || trimmed.startsWith('export ');
}
