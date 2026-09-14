import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_ask_turn_request.freezed.dart';
part 'create_ask_turn_request.g.dart';

@freezed
abstract class CreateAskTurnRequest with _$CreateAskTurnRequest {
  const factory CreateAskTurnRequest({
    /// User-authored Ask letter content serialized under the `question` wire key.
    required String question,
  }) = _CreateAskTurnRequest;

  factory CreateAskTurnRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateAskTurnRequestFromJson(json);
}
