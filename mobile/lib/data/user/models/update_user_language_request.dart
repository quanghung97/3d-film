import 'package:json_annotation/json_annotation.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';

part 'update_user_language_request.g.dart';

@JsonSerializable()
class UpdateUserLanguageRequest {
  const UpdateUserLanguageRequest({required this.language});

  /// Required `language` account preference; one of en/es/fr/zh/ja/ko/vi.
  /// Historical server languages remain outside this active application set.
  @JsonKey(required: true, disallowNullValue: true)
  final AppLanguageChoice language;

  factory UpdateUserLanguageRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserLanguageRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUserLanguageRequestToJson(this);
}
