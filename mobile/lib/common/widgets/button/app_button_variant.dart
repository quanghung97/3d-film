/// Visual variants for [AppButton], matching Figma's `Property 1` values.
enum AppButtonVariant {
  /// Primary action: solid fill, brand gradient border.
  primary,

  /// Secondary action: transparent fill, brand gradient border.
  outline,

  /// Alternative low-contrast action: transparent fill, subtle border.
  secondary,

  /// Low-emphasis action: tinted fill, no border.
  tertiary,

  /// Text-only accent action, no fill or border.
  link,
}
