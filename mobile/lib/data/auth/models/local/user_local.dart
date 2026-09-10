import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'user_local.g.dart';

/// On-device cached shape of [UserEntity], persisted as JSON via
/// [SecureStore] so cold start can resolve the current user without a
/// network round-trip.
@JsonSerializable(fieldRename: FieldRename.snake)
class UserLocal {
  UserLocal({
    required this.id,
    this.email,
    this.name,
    this.avatarUrl,
    @JsonKey(defaultValue: false) this.isNewUser = false,
    @JsonKey(defaultValue: false) this.hasCompletedOnboarding = false,
    @JsonKey(defaultValue: 'en') this.language = 'en',
    this.accessMode,
  });

  factory UserLocal.fromJson(Map<String, dynamic> json) =>
      _$UserLocalFromJson(json);

  factory UserLocal.fromEntity(UserEntity entity) => UserLocal(
    id: entity.id,
    email: entity.email,
    name: entity.name,
    avatarUrl: entity.avatarUrl,
    isNewUser: entity.isNewUser,
    hasCompletedOnboarding: entity.hasCompletedOnboarding,
    language: entity.language,
    accessMode: entity.accessMode,
  );

  final String id;
  final String? email;
  final String? name;
  final String? avatarUrl;
  final bool isNewUser;
  final bool hasCompletedOnboarding;
  final String language;
  final String? accessMode;

  Map<String, dynamic> toJson() => _$UserLocalToJson(this);

  UserEntity toEntity() => UserEntity(
    id: id,
    isNewUser: isNewUser,
    hasCompletedOnboarding: hasCompletedOnboarding,
    language: language,
    accessMode: accessMode,
    email: email,
    name: name,
    avatarUrl: avatarUrl,
  );
}
