import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_astrology_mode.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_cubit/home_transit_cubit.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_card.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_card_placeholder.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_ribbon.dart';

/// The ribbon heading and today's transit rows (Figma `847:8514` →
/// `166:291`), filled from the panchanga feed.
///
/// The feed carries positions and timings but no prose, so each row's
/// reading line is a fixed phrase chosen by event type and its trailing
/// window is measured against the device clock.
class HomeTransitOverview extends StatelessWidget {
  const HomeTransitOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Nakshatras and padas are vedic concepts; a western reader has no name
    // for them, so the same feed is described in different terms per mode.
    final mode = context.appThemeAssets.mode;

    return BlocBuilder<HomeTransitCubit, HomeTransitState>(
      builder: (context, state) {
        // An empty or failed feed takes the section with it: a heading over
        // nothing reads as a bug, and Home has other content to show
        // (REQ-NEWS-001 `empty-state`).
        if (state.isHidden) return const SizedBox.shrink();

        return Column(
          children: [
            HomeTransitRibbon(title: l10n.homeTransitOverviewTitle),
            SizedBox(height: AppSpacing.md),
            if (state.isBusy)
              const _TransitPlaceholders()
            else
              for (final event in state.events) ...[
                HomeTransitCard(
                  transitId: event.id,
                  title: l10n.homeTransitTitle(
                    event.planet,
                    event.positionIn(mode),
                  ),
                  subtitle: event.reading(l10n, mode),
                  timing: event.timing(l10n),
                ),
                SizedBox(height: AppSpacing.md),
              ],
          ],
        );
      },
    );
  }
}

/// A full section of placeholder rows, sharing one shimmer animation so
/// they sweep together rather than drifting apart.
class _TransitPlaceholders extends StatelessWidget {
  const _TransitPlaceholders();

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
  String positionIn(AppAstrologyMode mode) => switch (mode) {
    AppAstrologyMode.western => sign,
    AppAstrologyMode.vedic =>
      type == TransitEventType.signChange ? sign : nakshatra,
  };

  /// The reading line. Chosen by event type rather than generated: the feed
  /// is astronomical fact, and inventing interpretation here would put words
  /// in the engine's mouth.
  ///
  /// Western collapses the sub-sign events (nakshatra, pada) into movement
  /// through the sign, because naming a division that system does not use
  /// would read as jargon rather than a reading.
  String reading(AppLocalizations l10n, AppAstrologyMode mode) =>
      switch ((mode, type)) {
        (AppAstrologyMode.western, TransitEventType.signChange) =>
          l10n.homeTransitReadingWesternSignChange(sign),
        (
          AppAstrologyMode.western,
          TransitEventType.nakshatraChange || TransitEventType.padaChange,
        ) =>
          l10n.homeTransitReadingWesternWithinSign(sign),
        (_, TransitEventType.signChange) => l10n.homeTransitReadingSignChange,
        (_, TransitEventType.nakshatraChange) =>
          l10n.homeTransitReadingNakshatraChange,
        (_, TransitEventType.padaChange) => l10n.homeTransitReadingPadaChange,
        (_, TransitEventType.retrograde) => l10n.homeTransitReadingRetrograde,
        (_, TransitEventType.direct) => l10n.homeTransitReadingDirect,
        (_, TransitEventType.unknown) => l10n.homeTransitReadingUnknown,
      };

  /// How much of the event's window is left, against the device clock. The
  /// backend window spans a fortnight either side of today, so an already
  /// closed window is a normal row, not an error.
  String timing(AppLocalizations l10n) {
    final remaining = to.difference(DateTime.now());
    if (remaining.isNegative) return l10n.homeTransitTimingEnded;
    if (remaining.inHours < 1) {
      return l10n.homeTransitTimingMinutes(remaining.inMinutes);
    }
    return l10n.homeTransitTimingHours(remaining.inHours);
  }
}
