import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/user/apis/user_api.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

@LazySingleton(as: IUserRepository)
class UserRepositoryImpl implements IUserRepository {
  UserRepositoryImpl(this._api);

  final UserApi _api;

  @override
  Future<UserEntity> fetchMe() async {
    try {
      final response = await _api.fetchMe();
      return response.data?.toEntity() ??
          (throw ApiException.error('User data is null', StackTrace.current));
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }
}
