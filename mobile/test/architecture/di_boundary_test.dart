import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Static boundary scan for service-locator ownership.
///
/// Dependencies are resolved at composition boundaries — `main`, `app.dart`,
/// the DI modules, and the router's route/shell builders. A screen, leaf
/// widget, or BLoC handler that reaches into the container instead cannot be
/// mounted in isolation: every test of it has to mutate the one global
/// `GetIt`, and the provider lifetime stops being visible where the provider
/// is declared. This check fails that erosion here rather than in review.
void main() {
  test('no presentation file resolves from the service locator', () {
    final offenders =
        _dartFiles('lib/presentation')
            .where((file) => _importsServiceLocator(file.readAsStringSync()))
            .map(_relative)
            .toList()
          ..sort();

    expect(
      offenders,
      isEmpty,
      reason:
          'Presentation receives its dependencies from the route or flow '
          'composition boundary. Resolve them in app_router.dart and pass '
          'the instance or its factory down.',
    );
  });

  test('no common or shared widget resolves from the service locator', () {
    final offenders =
        [..._dartFiles('lib/common'), ..._dartFiles('lib/shared')]
            .where((file) => _importsServiceLocator(file.readAsStringSync()))
            .map(_relative)
            .toList()
          ..sort();

    expect(offenders, isEmpty);
  });

  test('the service locator stays reachable from its composition roots', () {
    // The complement of the checks above: this is not a ban on `sl`, it is a
    // statement about where it lives. If the router stops resolving, the
    // checks above would pass for the wrong reason.
    final roots = _dartFiles('lib/app')
        .where((file) => _importsServiceLocator(file.readAsStringSync()))
        .map(_relative)
        .toSet();

    expect(roots, contains('lib/app/router/app_router.dart'));
  });
}

/// Every hand-written Dart file under [directory]; generated output is
/// excluded because it only mirrors declarations these checks already cover.
Iterable<File> _dartFiles(String directory) => Directory(directory)
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) {
      final path = file.path;
      return path.endsWith('.dart') &&
          !path.endsWith('.freezed.dart') &&
          !path.endsWith('.g.dart') &&
          !path.endsWith('.gr.dart') &&
          !path.endsWith('.config.dart');
    });

bool _importsServiceLocator(String source) =>
    source.contains('lifelight/app/di/injection.dart') ||
    source.contains('package:get_it/get_it.dart');

String _relative(File file) {
  final path = file.path;
  final index = path.indexOf('/lib/');
  return index == -1 ? path : path.substring(index + 1);
}
