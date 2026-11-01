import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/l10n/app_localizations.dart';

/// Localized wording for a [TransitEvent], shared by the Home transit list,
/// the transit orbit and its detail.
extension TransitEventDisplayX on TransitEvent {
  /// Where the event places the planet.
  ///
  /// Vedic names the finest division that changed — the nakshatra, except
  /// for a sign change. Western has no nakshatra, so every row is placed by
  /// its sign; the same event is simply described more coarsely rather than
  /// hidden, since the planet really is where the feed says it is.
  ///
  /// Nakshatra names retain Sanskrit identity with a localized symbolic meaning.
  String positionIn(AppLocalizations l10n, AstrologyMode mode) =>
      switch (mode) {
        AstrologyMode.western => sign.displayName(
          l10n,
          mode: AstrologyMode.western,
        ),
        AstrologyMode.vedic =>
          type == TransitEventType.signChange
              ? sign.displayName(l10n, mode: AstrologyMode.vedic)
              : nakshatra.nakshatraDisplayName(l10n),
      };

  /// The event's headline: the feed's editorial [TransitEvent.title] when it
  /// sends one, otherwise the planet and where it now is, e.g.
  /// `"Moon in Rohini"`.
  String headline(AppLocalizations l10n, AstrologyMode mode) =>
      title ??
      l10n.homeTransitTitle(
        planet.displayName(l10n, mode: mode),
        positionIn(l10n, mode),
      );
}
