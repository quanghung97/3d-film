import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/l10n/app_localizations.dart';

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
  /// Sign names are localized; nakshatra names stay as the engine spells
  /// them, being Sanskrit proper nouns with no Vietnamese equivalent.
  String positionIn(AppLocalizations l10n, AstrologyMode mode) =>
      switch (mode) {
        AstrologyMode.western => sign.displayName(
          l10n,
          mode: AstrologyMode.western,
        ),
        AstrologyMode.vedic =>
          type == TransitEventType.signChange
              ? sign.displayName(l10n, mode: AstrologyMode.vedic)
              : nakshatra,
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
