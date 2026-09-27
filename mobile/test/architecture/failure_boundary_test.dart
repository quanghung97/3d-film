import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Static boundary scans for the typed-failure architecture.
///
/// These are the checks that stop the refactor from silently eroding: a new
/// screen that catches `ApiException` directly, or a domain entity that reaches
/// for generated localizations, fails here rather than in review.
void main() {
  group('presentation holds no transport types', () {
    test('no BLoC state file references ApiException or DioException', () {
      final offenders =
          _dartFiles('lib/presentation')
              .where(_isStateFile)
              .where((file) => _mentionsTransportType(file.readAsStringSync()))
              .map(_relative)
              .toList()
            ..sort();

      expect(
        offenders,
        isEmpty,
        reason:
            'BLoC state must carry AppFailure, not a transport exception. '
            'Map it once in the repository via toAppFailure().',
      );
    });

    test('no presentation file at all references ApiException or '
        'DioException', () {
      final offenders =
          _dartFiles('lib/presentation')
              .where((file) => _mentionsTransportType(file.readAsStringSync()))
              .map(_relative)
              .toList()
            ..sort();

      expect(offenders, isEmpty);
    });

    test('no presentation file branches on a backend error code or HTTP '
        'status', () {
      // The sign-out `reason` sentinel is deliberately exempt: it is a
      // separate channel from failures — two of its values report an action
      // the user took, not an error — and presentation legitimately names
      // those constants when it asks for a sign-out.
      const signOutReasonConstants = [
        'AppErrorCodeConstants.onboardingResetReason',
        'AppErrorCodeConstants.logoutReason',
        'AppErrorCodeConstants.deleteAccountReason',
      ];

      final offenders =
          _dartFiles('lib/presentation')
              .where((file) {
                var source = file.readAsStringSync();
                for (final exempt in signOutReasonConstants) {
                  source = source.replaceAll(exempt, '');
                }
                return source.contains('AppErrorCodeConstants') ||
                    source.contains('AppStatusCodeConstants') ||
                    source.contains("meta['reason']");
              })
              .map(_relative)
              .toList()
            ..sort();

      expect(
        offenders,
        isEmpty,
        reason:
            'Wire codes and statuses are interpreted once at the data '
            'boundary; presentation switches on AppFailureReason instead.',
      );
    });
  });

  group('domain stays free of UI and transport', () {
    test('no domain file imports generated localizations or the global '
        'l10n helper', () {
      final offenders =
          _dartFiles('lib/domain')
              .where((file) {
                final source = file.readAsStringSync();
                return source.contains('lifelight/l10n/') ||
                    source.contains('lifelight/core/i18n/');
              })
              .map(_relative)
              .toList()
            ..sort();

      expect(
        offenders,
        isEmpty,
        reason:
            'Localized display belongs in presentation, which has a '
            'BuildContext and therefore a locale.',
      );
    });

    test('no domain file imports core or presentation', () {
      // `freezed_annotation`/`json_annotation` serialization metadata stays
      // allowed; those are the explicitly permitted packages.
      final offenders =
          _dartFiles('lib/domain')
              .where((file) {
                final source = file.readAsStringSync();
                return source.contains('lifelight/core/') ||
                    source.contains('lifelight/presentation/') ||
                    source.contains('lifelight/data/');
              })
              .map(_relative)
              .toList()
            ..sort();

      expect(offenders, isEmpty);
    });

    test('no domain file imports Flutter or Dio', () {
      final offenders =
          _dartFiles('lib/domain')
              .where((file) {
                final source = file.readAsStringSync();
                return source.contains('package:flutter/') ||
                    source.contains('package:dio/');
              })
              .map(_relative)
              .toList()
            ..sort();

      expect(offenders, isEmpty);
    });
  });

  group('core does not depend on presentation', () {
    test('no core file imports presentation', () {
      final offenders =
          _dartFiles('lib/core')
              .where(
                (file) =>
                    file.readAsStringSync().contains('lifelight/presentation/'),
              )
              .map(_relative)
              .toList()
            ..sort();

      expect(offenders, isEmpty);
    });
  });

  group('the transport type is confined to its own boundary', () {
    test('only core/network and data reference ApiException', () {
      // `lib/l10n/` is generated output whose doc comments quote the ARB
      // descriptions; `app_failure.dart` names the type once, in the doc
      // comment explaining what it replaced.
      final offenders =
          _dartFiles('lib')
              .where((file) {
                final path = _relative(file);
                if (path.startsWith('lib/core/network/') ||
                    path.startsWith('lib/data/') ||
                    path.startsWith('lib/l10n/') ||
                    path == 'lib/domain/core/failures/app_failure.dart') {
                  return false;
                }
                return _mentionsTransportType(file.readAsStringSync());
              })
              .map(_relative)
              .toList()
            ..sort();

      expect(
        offenders,
        isEmpty,
        reason:
            'ApiException is a transport detail. Everything above the data '
            'layer speaks AppFailure.',
      );
    });
  });
}

/// Every hand-written Dart file under [directory]; generated output is excluded
/// because it only mirrors declarations these checks already cover.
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

bool _isStateFile(File file) {
  final path = file.path;
  return path.endsWith('_state.dart') ||
      path.endsWith('_states.dart') ||
      path.endsWith('_status.dart');
}

bool _mentionsTransportType(String source) =>
    source.contains('ApiException') || source.contains('DioException');

String _relative(File file) {
  final path = file.path;
  const root = '/Volumes/SSD/Projects/lifelight/mobile/';
  return path.startsWith(root) ? path.substring(root.length) : path;
}
