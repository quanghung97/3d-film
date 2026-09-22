import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

part 'interpretation_deep_dive_request.g.dart';

/// Query model for `GET /interpretations`.
@JsonSerializable()
final class InterpretationDeepDiveRequest {
  const InterpretationDeepDiveRequest({
    required this.domain,
    required this.scope,
    required this.date,
  });

  /// Creates the current Home request: the selected [domain], a fixed daily
  /// scope, and the local device date serialized as `yyyy-MM-dd`.
  factory InterpretationDeepDiveRequest.forDomain(
    InterpretationDomain domain, {
    DateTime? now,
  }) => InterpretationDeepDiveRequest(
    domain: domain,
    scope: InterpretationTimeScope.day,
    date: (now ?? DateTime.now()).toYYYYMMDD(),
  );

  /// Requested interpretation topic under the `domain` query key.
  final InterpretationDomain domain;

  /// Fixed current Home horizon under the `scope` query key; always `day`.
  final InterpretationTimeScope scope;

  /// Local device calendar date under the `date` query key, formatted as
  /// `yyyy-MM-dd`.
  final String date;

  Map<String, dynamic> toJson() => _$InterpretationDeepDiveRequestToJson(this);
}
