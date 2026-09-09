/// Size presets for [AppButton], scaling height and label size.
enum AppButtonSize {
  /// Small: 36dp tall.
  s,

  /// Medium (default): 48dp tall.
  m,

  /// Large: 52dp tall.
  l,
}

extension AppButtonSizeX on AppButtonSize {
  double get height => switch (this) {
    AppButtonSize.s => 36,
    AppButtonSize.m => 48,
    AppButtonSize.l => 52,
  };

  double get fontSize => switch (this) {
    AppButtonSize.s => 14,
    AppButtonSize.m => 16,
    AppButtonSize.l => 16,
  };
}
