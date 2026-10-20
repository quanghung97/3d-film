import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';

part 'muhurta_response.freezed.dart';
part 'muhurta_response.g.dart';

/// The engine's 5-tier rating of one window (`MuhurtaQuality`).
enum MuhurtaQuality {
  @JsonValue('HighlySuitable')
  highlySuitable,

  @JsonValue('Suitable')
  suitable,

  @JsonValue('Mixed')
  mixed,

  @JsonValue('Caution')
  caution,

  @JsonValue('NotRecommended')
  notRecommended,

  /// A tier this build does not know; read as a warning, never as lucky.
  unknown,
}

/// Wire shape of `POST /vedic/muhurta`, a verbatim mirror of the SDK
/// `MuhurtaResponse` (`backend/src/modules/vedic/dto/muhurta.dto.ts`).
///
/// `sunriseTime` and `sunsetTime` are not modelled: nothing shows them.
@freezed
abstract class MuhurtaResponse with _$MuhurtaResponse {
  const factory MuhurtaResponse({
    /// Whether the engine could plan the day at all, under `available`.
    required bool available,

    /// The day's merged windows under `windows`, in time order.
    @Default(<MuhurtaWindowResponse>[]) List<MuhurtaWindowResponse> windows,
  }) = _MuhurtaResponse;

  factory MuhurtaResponse.fromJson(Map<String, dynamic> json) =>
      _$MuhurtaResponseFromJson(json);
}

/// Wire shape of one `MuhurtaWindow`.
@freezed
abstract class MuhurtaWindowResponse with _$MuhurtaWindowResponse {
  const factory MuhurtaWindowResponse({
    /// Start under `startTime`, as `HH:mm` local to the requested timezone.
    required String startTime,

    /// End under `endTime`, as `HH:mm` local to the requested timezone.
    required String endTime,

    /// The window's rating under `quality`; [MuhurtaQuality.unknown] when
    /// unrecognised.
    @JsonKey(unknownEnumValue: MuhurtaQuality.unknown)
    required MuhurtaQuality quality,

    /// Why the window helps, under `supportiveReasons`, in the request's
    /// language.
    @Default(<String>[]) List<String> supportiveReasons,

    /// Why the window warns, under `cautionReasons`.
    @Default(<String>[]) List<String> cautionReasons,

    /// Named hours the window falls in, under `infoTags`, e.g.
    /// `"The Midnight Hour"`.
    @Default(<String>[]) List<String> infoTags,
  }) = _MuhurtaWindowResponse;

  factory MuhurtaWindowResponse.fromJson(Map<String, dynamic> json) =>
      _$MuhurtaWindowResponseFromJson(json);
}

extension MuhurtaResponseMapping on MuhurtaResponse {
  /// Every returned window on [day], in response order, regardless of availability.
  List<CalendarTimeWindow> toEntities(DateTime day) =>
      windows.map((window) => window.toEntity(day)).toList(growable: false);
}

extension MuhurtaWindowResponseMapping on MuhurtaWindowResponse {
  /// Preserves the engine's five tiers; unknown ratings keep the warning fallback.
  CalendarTimeWindow toEntity(DateTime day) => CalendarTimeWindow(
    id: '$startTime-$endTime',
    start: _at(day, startTime),
    end: _at(day, endTime),
    polarity: switch (quality) {
      MuhurtaQuality.highlySuitable => CalendarWindowPolarity.veryLucky,
      MuhurtaQuality.suitable => CalendarWindowPolarity.lucky,
      MuhurtaQuality.mixed => CalendarWindowPolarity.neutral,
      MuhurtaQuality.caution => CalendarWindowPolarity.caution,
      MuhurtaQuality.notRecommended ||
      MuhurtaQuality.unknown => CalendarWindowPolarity.badLuck,
    },
    description: [
      ...infoTags,
      for (final reason in supportiveReasons) '+ $reason',
      for (final reason in cautionReasons) '- $reason',
    ].join('\n'),
  );

  static DateTime _at(DateTime day, String hhmm) {
    final parts = hhmm.split(':');
    final hour = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final minute = parts.length == 2 ? int.tryParse(parts[1]) : null;
    if (hour == null || minute == null) {
      throw FormatException('Invalid HH:mm time: $hhmm');
    }
    return DateTime(day.year, day.month, day.day, hour, minute);
  }
}
