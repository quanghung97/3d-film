import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'auth_user_response.freezed.dart';
part 'auth_user_response.g.dart';

/// `user` payload returned by the backend auth endpoints.
@Freezed(fromJson: true, toJson: false)
abstract class AuthUserResponse with _$AuthUserResponse {
  const factory AuthUserResponse({
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'is_new_user') required bool isNewUser,
    @JsonKey(name: 'has_completed_onboarding')
    required bool hasCompletedOnboarding,
    required String language,
    String? name,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @JsonKey(name: 'access_mode') String? accessMode,
  }) = _AuthUserResponse;

  factory AuthUserResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthUserResponseFromJson(json);
}

extension AuthUserResponseMapping on AuthUserResponse {
  UserEntity toEntity() =>
      UserEntity(id: userId, name: name, avatarUrl: avatarUrl);
}
