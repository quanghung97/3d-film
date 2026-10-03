import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_card.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_card_placeholder.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail_bottom_sheet.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_ribbon.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

/// The ribbon heading and today's transit rows (Figma `847:8514` →
/// `166:291`), filled from the panchanga feed.
///
/// Cards summarize the feed facts with localized labels. The detail sheet uses
/// the partner's Markdown description, when supplied, for its main content.
class HomeTransitOverview extends StatelessWidget {
  const HomeTransitOverview({required this.mode, super.key});

  final AstrologyMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Nakshatras and padas are vedic concepts; a western reader has no name
    // for them, so the same feed is described in different terms per mode.
    final displayMode = context.appThemeAssets.mode;

    return BlocBuilder<HomeTransitBloc, HomeTransitState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        return Column(
          children: [
            HomeTransitRibbon(title: l10n.homeTransitOverviewTitle),
            SizedBox(height: AppSpacing.md),
            if (state.isLoading)
              const AppCardShimmers()
            else if ((state.status == AppBlocStatus.failure ||
                    (state.events.isEmpty && state.aspects.isEmpty)) &&
                !state.hasData)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.xxl,
                ),
                child: Column(
                  children: [
                    Text(
                      state.status == AppBlocStatus.failure
                          ? l10n.homeTransitLoadFailed
                          : l10n.homeTransitEmpty,
                      key: HomeKey.transitStatusMessage,
                      textAlign: TextAlign.center,
                      style: context.textTheme.body.text4Intrinsic.copyWith(
                        color: context.appColors.text.base.whiteSecondary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md),
                    AppButton(
                      buttonKey: HomeKey.transitRetryButton,
                      label: l10n.tryAgain,
                      onPressed: () => context.read<HomeTransitBloc>().add(
                        HomeTransitEvent.refreshed(mode),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              for (final event in state.events) ...[
                HomeTransitCard(
                  cardKey: HomeKey.transitCard(event.id),
                  titleKey: HomeKey.transitCardTitle(event.id),
                  subtitleKey: HomeKey.transitCardSubtitle(event.id),
                  timingKey: HomeKey.transitCardTiming(event.id),
                  title: l10n.homeTransitTitle(
                    event.planet.displayName(l10n, mode: displayMode),
                    event.positionIn(l10n, displayMode),
                  ),
                  subtitle: event.reading(l10n, displayMode),
                  timing: event.timing(locale: Localizations.localeOf(context)),
                  onTap: () => AppBottomSheet.show<void>(
                    context: context,
                    constraints: const BoxConstraints(),
                    builder: (sheetContext) => TransitDetailBottomSheet(
                      event: event,
                      title: l10n.homeTransitTitle(
                        event.planet.displayName(l10n, mode: displayMode),
                        event.positionIn(l10n, displayMode),
                      ),
                      timing: event.timing(
                        locale: Localizations.localeOf(context),
                      ),
                      onClose: () => Navigator.of(sheetContext).pop(),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
              ],
              // Aspects follow the events rather than interleaving by time:
              // they answer a different question ("which planets are talking to
              // each other") and a merged timeline would read as one list of
              // unrelated facts.
              for (final aspect in state.aspects) ...[
                HomeTransitCard(
                  cardKey: HomeKey.transitAspectCard(aspect.identityKey),
                  titleKey: HomeKey.transitAspectCardTitle(aspect.identityKey),
                  subtitleKey: HomeKey.transitAspectCardSubtitle(
                    aspect.identityKey,
                  ),
                  timingKey: HomeKey.transitAspectCardTiming(
                    aspect.identityKey,
                  ),
                  title: aspect.title(
                    l10n,
                    displayMode,
                    locale: Localizations.localeOf(context),
                  ),
                  subtitle: aspect.positions(l10n, displayMode),
                  timing: aspect.timing(
                    l10n,
                    displayMode,
                    locale: Localizations.localeOf(context),
                  ),
                  onTap: () => AppBottomSheet.show<void>(
                    context: context,
                    constraints: const BoxConstraints(),
                    builder: (sheetContext) => TransitDetailBottomSheet(
                      aspect: aspect,
                      title: aspect.title(
                        l10n,
                        displayMode,
                        locale: Localizations.localeOf(context),
                      ),
                      timing: aspect.timing(
                        l10n,
                        displayMode,
                        locale: Localizations.localeOf(context),
                      ),
                      onClose: () => Navigator.of(sheetContext).pop(),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
              ],
            ],
          ],
        );
      },
    );
  }
}

/// A full section of placeholder rows, sharing one shimmer animation so
/// they sweep together rather than drifting apart.
class AppCardShimmers extends StatelessWidget {
  const AppCardShimmers({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          for (
            var index = 0;
            index < ITransitRepository.homeOverviewLimit;
            index++
          ) ...[
            HomeTransitCardPlaceholder(
              key: HomeKey.transitCardPlaceholder(index),
            ),
            SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

extension on TransitEvent {
  /// Where the row places the planet.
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

  /// The reading line. Chosen by event type rather than generated: the feed
  /// is astronomical fact, and inventing interpretation here would put words
  /// in the engine's mouth.
  ///
  /// Western collapses the sub-sign events (nakshatra, pada) into movement
  /// through the sign, because naming a division that system does not use
  /// would read as jargon rather than a reading.
  String reading(AppLocalizations l10n, AstrologyMode mode) => switch ((
    mode,
    type,
  )) {
    (AstrologyMode.western, TransitEventType.signChange) =>
      l10n.homeTransitReadingWesternSignChange(
        sign.displayName(l10n, mode: AstrologyMode.western),
      ),
    (
      AstrologyMode.western,
      TransitEventType.nakshatraChange ||
          TransitEventType.lunarMansionChange ||
          TransitEventType.padaChange ||
          TransitEventType.quarterChange,
    ) =>
      l10n.homeTransitReadingWesternWithinSign(
        sign.displayName(l10n, mode: AstrologyMode.western),
      ),
    (_, TransitEventType.signChange) => l10n.homeTransitReadingSignChange,
    (
      _,
      TransitEventType.nakshatraChange || TransitEventType.lunarMansionChange,
    ) =>
      l10n.homeTransitReadingNakshatraChange,
    (_, TransitEventType.padaChange || TransitEventType.quarterChange) =>
      l10n.homeTransitReadingPadaChange,
    (_, TransitEventType.retrograde) => l10n.homeTransitReadingRetrograde,
    (_, TransitEventType.direct) => l10n.homeTransitReadingDirect,
    (_, TransitEventType.unknown) => l10n.homeTransitReadingUnknown,
  };

  /// Displays the event's occurrence time. The backend's `from`/`to` values
  /// are the old/new positions, so they cannot be used as a duration window.
  String timing({required Locale locale}) =>
      occursAt.toLocalizedTime(locale: locale);
}

extension on TransitAspect {
  /// The headline naming both planets.
  ///
  /// Western uses the angular name the backend derived from the Drishti
  /// house; Vedic names the house itself, which is the fact the engine
  /// actually reports. The ordinal is pre-formatted because English needs
  /// `3rd`, not `3th`, and `gen_l10n` has no `selectordinal`.
  String title(
    AppLocalizations l10n,
    AstrologyMode mode, {
    required Locale locale,
  }) {
    final aspecting = (aspectingPlanet ?? AstrologyPlanet.unknown)
        .displayName(l10n, mode: mode)
        .withRetrograde(aspectingRetrograde == true);
    final aspected = (aspectedPlanet ?? AstrologyPlanet.unknown)
        .displayName(l10n, mode: mode)
        .withRetrograde(aspectedRetrograde == true);

    if (mode == AstrologyMode.vedic) {
      return l10n.homeTransitAspectVedicTitle(
        aspecting,
        aspectHouse?.toLocalizedOrdinal(locale: locale) ?? '?',
        aspected,
      );
    }

    return switch (westernEquivalentAspectType ??
        WesternEquivalentAspectType.unknown) {
      WesternEquivalentAspectType.conjunction =>
        l10n.homeTransitAspectWesternConjunction(aspecting, aspected),
      WesternEquivalentAspectType.sextile =>
        l10n.homeTransitAspectWesternSextile(aspecting, aspected),
      WesternEquivalentAspectType.square => l10n.homeTransitAspectWesternSquare(
        aspecting,
        aspected,
      ),
      WesternEquivalentAspectType.trine => l10n.homeTransitAspectWesternTrine(
        aspecting,
        aspected,
      ),
      WesternEquivalentAspectType.opposition =>
        l10n.homeTransitAspectWesternOpposition(aspecting, aspected),
      WesternEquivalentAspectType.quincunx =>
        l10n.homeTransitAspectWesternQuincunx(aspecting, aspected),
      WesternEquivalentAspectType.unknown =>
        l10n.homeTransitAspectWesternUnknown(aspecting, aspected),
    };
  }

  /// The second line placing both planets.
  ///
  /// Western states the two signs as an axis, which is how an angular aspect
  /// is read. Vedic names each planet's own sign, because Drishti is
  /// directional — the casting planet is not interchangeable with the
  /// receiving one.
  String positions(AppLocalizations l10n, AstrologyMode mode) => switch (mode) {
    AstrologyMode.western => l10n.homeTransitAspectWesternSubtitle(
      (aspectingSign ?? ZodiacSign.unknown).displayName(
        l10n,
        mode: AstrologyMode.western,
      ),
      (aspectedSign ?? ZodiacSign.unknown).displayName(
        l10n,
        mode: AstrologyMode.western,
      ),
    ),
    AstrologyMode.vedic => l10n.homeTransitAspectVedicSubtitle(
      (aspectingPlanet ?? AstrologyPlanet.unknown).displayName(
        l10n,
        mode: mode,
      ),
      (aspectingSign ?? ZodiacSign.unknown).displayName(
        l10n,
        mode: AstrologyMode.vedic,
      ),
      (aspectedPlanet ?? AstrologyPlanet.unknown).displayName(l10n, mode: mode),
      (aspectedSign ?? ZodiacSign.unknown).displayName(
        l10n,
        mode: AstrologyMode.vedic,
      ),
    ),
  };

  /// The trailing time.
  ///
  /// Western says "Peak", not "Exact": [exactAt] is the exact *Drishti*
  /// moment from the partner engine, and calling it the exact moment of a
  /// Western aspect would claim a degree-based calculation nothing here
  /// performed. Vedic keeps "Exact", where that is the engine's own meaning.
  String timing(
    AppLocalizations l10n,
    AstrologyMode mode, {
    required Locale locale,
  }) {
    final exactTime = exactAt;
    if (exactTime == null) return '';
    final time = exactTime.toLocalizedTime(locale: locale);
    return switch (mode) {
      AstrologyMode.western => l10n.homeTransitAspectWesternPeak(time),
      AstrologyMode.vedic => l10n.homeTransitAspectVedicExact(time),
    };
  }
}

extension on String {
  /// Appends the retrograde mark, which reads as part of the planet's name.
  String withRetrograde(bool isRetrograde) => isRetrograde ? '$this ℞' : this;
}
