/// Size presets for [AppButton], scaling height, label size, and inset.
enum AppButtonSize {
  /// Small: 36dp tall with 12dp horizontal inset.
  s,

  /// Medium (default): 48dp tall with 16dp horizontal inset.
  m,

  /// Large: 52dp tall with 24dp horizontal inset.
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

  /// Horizontal inset on each side of non-text-only buttons.
  double get horizontalPadding => switch (this) {
    AppButtonSize.s => 12,
    AppButtonSize.m => 16,
    AppButtonSize.l => 24,
  };
}
