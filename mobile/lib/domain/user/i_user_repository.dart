import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';

/// Repository interface for user-related operations. Methods throw `AppFailure` on failure;
abstract interface class IUserRepository {
  /// Fetch the currently authenticated user from the server.
  Future<UserEntity> fetchMe();

  /// Update the account notification IANA zone, leaving the birthplace zone
  /// unchanged, and return the canonical server user snapshot. When supplied,
  /// [isSessionCurrent] prevents dispatch/retry after session replacement.
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  });

  /// Persists the active account language and returns its canonical snapshot.
  /// [isSessionCurrent] fences dispatch and refresh retries after replacement.
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  });

  /// Ask the backend to delete the account for the current session.
  ///
  /// Throws an `AppFailure` when the server does not confirm the deletion.
  /// The app-scoped [AuthBloc] only clears the persisted token pair and
  /// local caches after this call succeeds; on failure it keeps the
  /// session and surfaces the error instead of reporting success.
  Future<void> deleteAccount();
}
