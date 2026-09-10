import 'package:lifelight/l10n/app_localizations.dart';

/// Meridian period shown beside the hour and minute wheels.
enum AppTimePickerPeriod {
  am,
  pm;

  /// Derives the meridian period for a canonical 24-hour value.
  static AppTimePickerPeriod fromHour(int hour) {
    assert(hour >= 0 && hour < 24, 'hour must be between 0 and 23');
    return hour < 12 ? am : pm;
  }

  /// Converts a canonical 24-hour value to the displayed hour from 1 through 12.
  static int displayHourFor(int hour) {
    assert(hour >= 0 && hour < 24, 'hour must be between 0 and 23');
    final displayHour = hour % 12;
    return displayHour == 0 ? 12 : displayHour;
  }

  /// Converts a displayed 1–12 hour to its canonical 24-hour value.
  int canonicalHourFor(int displayHour) {
    assert(
      displayHour >= 1 && displayHour <= 12,
      'displayHour must be between 1 and 12',
    );
    return switch (this) {
      am => displayHour == 12 ? 0 : displayHour,
      pm => displayHour == 12 ? 12 : displayHour + 12,
    };
  }
}

extension AppTimePickerPeriodDisplayName on AppTimePickerPeriod {
  String displayName(AppLocalizations l10n) => switch (this) {
    AppTimePickerPeriod.am => l10n.onboardingTimePickerAm,
    AppTimePickerPeriod.pm => l10n.onboardingTimePickerPm,
  };
}
