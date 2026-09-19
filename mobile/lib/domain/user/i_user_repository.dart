import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Repository interface for user-related operations. Methods throw `ApiException` on failure;
abstract interface class IUserRepository {
  /// Fetch the currently authenticated user from the server.
  Future<UserEntity> fetchMe();

  /// Ask the backend to delete the account for the current session.
  ///
  /// Throws `ApiException` when the server does not confirm the deletion.
  /// The app-scoped [AuthBloc] only clears the persisted token pair and
  /// local caches after this call succeeds; on failure it keeps the
  /// session and surfaces the error instead of reporting success.
  Future<void> deleteAccount();
}
