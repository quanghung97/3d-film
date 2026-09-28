import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/failures/api_exception_failure_mapping.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

/// Runs [operation] and converts any failure into an [AppFailure].
///
/// This is the single boundary the plan asks for: the transport exception is
/// classified, logged with its cause and stack trace for diagnostics, and then
/// dropped. What continues upward is the typed business failure alone, so no
/// caller can reach a `DioException`, an HTTP status, a backend `code`, a raw
/// `meta` map, or a server-authored English sentence.
///
/// Wrap a whole repository method body:
///
/// ```dart
/// Future<JournalEntry> createEntry({required String body}) =>
///     guardFailure(() async => (await _api.createEntry(...)).requireData().toEntity());
/// ```
Future<T> guardFailure<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } catch (error, stackTrace) {
    throw _logged(error, stackTrace);
  }
}

/// The synchronous counterpart of [guardFailure], for a repository method that
/// does local work only.
T guardFailureSync<T>(T Function() operation) {
  try {
    return operation();
  } catch (error, stackTrace) {
    throw _logged(error, stackTrace);
  }
}

AppFailure _logged(Object error, StackTrace stackTrace) {
  // Idempotent, like `ApiException.error` before it: a repository method that
  // delegates to another guarded method must not have its already-classified
  // failure re-derived into `unknown`, and must not log the same fault twice.
  if (error is AppFailure) return error;

  final exception = ApiException.error(error, stackTrace);
  final failure = exception.toAppFailure();
  // The redacted logging boundary: the diagnostic detail is recorded here and
  // nowhere else. The kind/code pair identifies the wire condition without
  // echoing a response body, so nothing user-supplied or secret is written.
  if (!failure.isCancelled) {
    appTalker.warning(
      'Repository failure ${failure.reason.name} '
      '(kind: ${exception.kind.name}, status: ${exception.errorCode})',
      error,
      stackTrace,
    );
  }
  return failure;
}
