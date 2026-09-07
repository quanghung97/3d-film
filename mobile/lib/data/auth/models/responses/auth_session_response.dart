import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'auth_session_response.freezed.dart';
part 'auth_session_response.g.dart';

/// Response shape of the placeholder login/me endpoints
/// (https://dummyjson.com/auth/login, /auth/me).
///
/// TODO(replace-api): replace with the real backend's session/user response
/// once available; this shape is dummyjson-specific (flat user fields +
/// `accessToken`/`refreshToken`).
@Freezed(fromJson: true, toJson: false)
abstract class AuthSessionResponse with _$AuthSessionResponse {
  const AuthSessionResponse._();

  const factory AuthSessionResponse({
    @JsonKey(name: 'id') required int id,
    required String email,
    @JsonKey(name: 'firstName') String? firstName,
    @JsonKey(name: 'lastName') String? lastName,
    String? image,
    String? accessToken,
    String? refreshToken,
  }) = _AuthSessionResponse;

  factory AuthSessionResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionResponseFromJson(json);

  AuthSessionEntity toEntity() => AuthSessionEntity(
    accessToken: accessToken ?? '',
    refreshToken: refreshToken ?? '',
    user: toUserEntity(),
  );

  UserEntity toUserEntity() => UserEntity(
    id: id.toString(),
    email: email,
    name: [firstName, lastName].nonNulls.join(' ').trim().isEmpty
        ? null
        : [firstName, lastName].nonNulls.join(' ').trim(),
    avatarUrl: image,
  );
}
