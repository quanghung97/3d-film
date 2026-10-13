import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail/transit_detail_backdrop.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail/transit_detail_body.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail/transit_detail_planet.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail/transit_detail_top_bar.dart';

/// One transit's full reading (Figma `2174:28058`), opened from the orbit's
/// "View detail" link.
///
/// Opens over Home with a cross-fade while its planet, date and headline fly
/// from the orbit into place (see [TransitOrbitHero]). The reading can be
/// selected, offering to ask The Priest about the passage or to copy it.
class TransitOrbitDetailScreen extends StatelessWidget {
  const TransitOrbitDetailScreen({
    required this.event,
    this.onAsk,
    this.onAskAboutSelection,
    this.clock,
    super.key,
  });

  final TransitEvent event;

  /// Runs on the suggested question; null disables its action.
  final ValueChanged<String>? onAsk;

  /// Runs with the selected passage on the selection toolbar's "Ask the
  /// Priest".
  final ValueChanged<String>? onAskAboutSelection;

  /// Reads the current time for the countdown; defaults to [DateTime.now].
  final DateTime Function()? clock;

  /// A route that fades the detail in over the orbit, timed so the shared
  /// elements land as it finishes. [eventUpdates] refreshes the opened card
  /// when Home finishes revalidating its cached list.
  static Route<void> route(
    TransitEvent event, {
    Stream<TransitEvent>? eventUpdates,
    AstrologyMode? mode,
    ValueChanged<String>? onAsk,
    ValueChanged<String>? onAskAboutSelection,
  }) => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 500),
    reverseTransitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, _, _) => Theme(
      data: mode == null
          ? Theme.of(context)
          : Theme.of(context).copyWith(
              extensions: [
                ...Theme.of(context).extensions.values.where(
                  (extension) => extension is! AppThemeAssets,
                ),
                AppThemeAssets.forMode(mode),
              ],
            ),
      child: StreamBuilder<TransitEvent>(
        stream: eventUpdates,
        initialData: event,
        builder: (context, snapshot) => TransitOrbitDetailScreen(
          event: snapshot.data ?? event,
          onAsk: onAsk,
          onAskAboutSelection: onAskAboutSelection,
        ),
      ),
    ),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    child: Scaffold(
      key: HomeKey.transitOrbitDetail,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: TransitDetailBackdrop(planet: event.planet)),
          TransitDetailPlanet(event: event),
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TransitDetailTopBar(),
                Expanded(
                  child: TransitDetailBody(
                    event: event,
                    clock: clock ?? DateTime.now,
                    onAsk: onAsk,
                    onAskAboutSelection: onAskAboutSelection,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
