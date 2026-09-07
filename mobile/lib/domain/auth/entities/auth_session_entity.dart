import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'auth_session_entity.freezed.dart';

/// Pure-domain auth session returned by social login / refresh.
@freezed
abstract class AuthSessionEntity with _$AuthSessionEntity {
  const factory AuthSessionEntity({
    required String accessToken,
    required String refreshToken,
    required UserEntity user,
  }) = _AuthSessionEntity;
}
