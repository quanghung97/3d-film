import 'package:json_annotation/json_annotation.dart';

part 'update_user_timezone_request.g.dart';

@JsonSerializable()
class UpdateUserTimezoneRequest {
  const UpdateUserTimezoneRequest({required this.timezone});

  /// Required account notification IANA identifier under `timezone`, not the
  /// birthplace zone or a UTC offset; backend validation owns allowed values.
  final String timezone;

  factory UpdateUserTimezoneRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserTimezoneRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUserTimezoneRequestToJson(this);
}
