import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

/// Explanatory copy for each astrology system, shown when the user picks one.
///
/// Takes the caller's [AppLocalizations] so the consuming widget's own context
/// registers the locale dependency. It previously read the global
/// root-context `l10n`, which made `domain/` depend on the router.
extension AstrologyModeDisplay on AstrologyMode {
  /// Name shown when the user chooses an astrology system.
  String displayName(AppLocalizations l10n) => switch (this) {
    AstrologyMode.western => l10n.westernSystemName,
    AstrologyMode.vedic => name.capitalizeFirstLetter,
  };

  /// One-line description of what this system is.
  String description(AppLocalizations l10n) => switch (this) {
    AstrologyMode.western => l10n.westernDescription,
    AstrologyMode.vedic => l10n.vedicDescription,
  };
}
