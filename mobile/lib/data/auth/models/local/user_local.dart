import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'user_local.g.dart';

/// On-device cached shape of [UserEntity], persisted as JSON via
/// [SecureStore] so cold start can resolve the current user without a
/// network round-trip.
@JsonSerializable(fieldRename: FieldRename.snake)
class UserLocal {
  UserLocal({required this.id, required this.email, this.name, this.avatarUrl});

  factory UserLocal.fromJson(Map<String, dynamic> json) =>
      _$UserLocalFromJson(json);

  factory UserLocal.fromEntity(UserEntity entity) => UserLocal(
    id: entity.id,
    email: entity.email,
    name: entity.name,
    avatarUrl: entity.avatarUrl,
  );

  final String id;
  final String email;
  final String? name;
  final String? avatarUrl;

  Map<String, dynamic> toJson() => _$UserLocalToJson(this);

  UserEntity toEntity() =>
      UserEntity(id: id, email: email, name: name, avatarUrl: avatarUrl);
}
