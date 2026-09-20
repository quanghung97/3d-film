import 'package:lifelight/domain/rectification/entities/time_window.dart';

/// The screening selection handed to Screen E3 as `extra` when Continue
/// navigates forward, before any session exists.
///
/// Screen E2 resolves the localized [summary] itself (it holds the
/// `AppLocalizations` the `displayName` extensions need), so
/// `RectificationQaBloc` can render the user's opening bubble without
/// reaching for a `BuildContext`.
final class RectificationQaStartArgs {
  const RectificationQaStartArgs({
    required this.summary,
    this.knownTime,
    this.estimatedWindow,
    this.caseNote = '',
    this.periodNote = '',
  }) : assert(
         (knownTime == null) != (estimatedWindow == null),
         'exactly one of knownTime/estimatedWindow, per startSession',
       );

  /// Localized one-line recap of the selection, e.g.
  /// `Chỉ biết khoảng giờ · Buổi sáng`. Rendered as the first user bubble.
  final String summary;

  /// Case A local "HH:MM"; mutually exclusive with [estimatedWindow].
  final String? knownTime;

  /// Case B/C local window; mutually exclusive with [knownTime].
  final TimeWindow? estimatedWindow;

  /// The `section-date` free-text note, empty when the user left it closed.
  final String caseNote;

  /// The `section-time-estimate` free-text note, empty when left closed.
  final String periodNote;
}
