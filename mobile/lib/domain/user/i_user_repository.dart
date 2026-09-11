import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Repository interface for user-related operations. Methods throw `ApiException` on failure;
abstract interface class IUserRepository {
  /// Fetch the currently authenticated user from the server.
  Future<UserEntity> fetchMe();
}
