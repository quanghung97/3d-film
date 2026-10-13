import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/transit/entities/transit_narrative_window.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

part 'transit_narrative_window_response.freezed.dart';
part 'transit_narrative_window_response.g.dart';

@freezed
abstract class TransitNarrativeWindowResponse
    with _$TransitNarrativeWindowResponse {
  const factory TransitNarrativeWindowResponse({
    /// Reading window start as ISO-8601 UTC; absent for incomplete windows.
    String? startAtUtc,

    /// Partner-local start including its offset, retained as supplied.
    String? startAtLocal,

    /// Reading window end as ISO-8601 UTC; absent for a point or incomplete window.
    String? endAtUtc,

    /// Partner-local end including its offset; absent when no end exists.
    String? endAtLocal,

    /// Open partner metadata, currently computed-transition, projected-snapshot
    /// or incomplete; unknown future values are retained.
    String? precision,

    /// Open partner metadata, currently transition, trigger or background.
    String? role,
  }) = _TransitNarrativeWindowResponse;

  factory TransitNarrativeWindowResponse.fromJson(Map<String, dynamic> json) =>
      _$TransitNarrativeWindowResponseFromJson(json);
}

extension TransitNarrativeWindowResponseMapping
    on TransitNarrativeWindowResponse {
  TransitNarrativeWindow toEntity() => TransitNarrativeWindow(
    startAtUtc: startAtUtc.toDateTimeOrNull,
    startAtLocal: startAtLocal,
    endAtUtc: endAtUtc.toDateTimeOrNull,
    endAtLocal: endAtLocal,
    precision: precision,
    role: role,
  );
}

extension TransitNarrativeWindowMapping on TransitNarrativeWindow {
  TransitNarrativeWindowResponse toResponse() => TransitNarrativeWindowResponse(
    startAtUtc: startAtUtc?.toUtc().toIso8601String(),
    startAtLocal: startAtLocal,
    endAtUtc: endAtUtc?.toUtc().toIso8601String(),
    endAtLocal: endAtLocal,
    precision: precision,
    role: role,
  );
}
