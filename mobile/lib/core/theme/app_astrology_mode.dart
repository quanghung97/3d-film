/// The app's visual theme axis.
///
/// Drives both the lifemap CTA artwork ([AppLifemapCta]) and, via
/// [AppTheme]/[AppThemeAssets], mode-specific full-bleed assets such as the
/// screen background. [western] is the current dark/navy look and the app
/// default; [vedic] is the red-toned look.
enum AppAstrologyMode {
  /// Red look. Lotus artwork, sized to sit inside the lifemap CTA card.
  vedic,

  /// Dark/navy look (current app default). Starburst artwork, which
  /// deliberately bleeds past the lifemap CTA card's edges.
  western,
}
