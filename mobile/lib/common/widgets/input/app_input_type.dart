import 'package:lifelight/gen/assets.gen.dart';

/// The field shapes in Figma's `input` component set.
enum AppInputType {
  /// Single-line free text.
  text,

  /// Date entry, with a trailing calendar affordance.
  calendar,

  /// Time entry, with a trailing clock affordance.
  time,

  /// Multi-line entry with a character counter underneath.
  textarea,
}

extension AppInputTypeProperties on AppInputType {
  bool get isMultiline => this == AppInputType.textarea;

  /// The trailing glyph, or null for types that have none.
  SvgGenImage? get trailingAsset => switch (this) {
    AppInputType.calendar => Assets.icons.iconCalendar,
    AppInputType.time => Assets.icons.iconClock,
    AppInputType.text || AppInputType.textarea => null,
  };
}
