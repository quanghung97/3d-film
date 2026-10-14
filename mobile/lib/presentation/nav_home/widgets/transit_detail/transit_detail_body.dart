import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'transit_detail_countdown.dart';
import 'transit_detail_date_chip.dart';
import 'transit_detail_milestones.dart';
import 'transit_detail_reading.dart';

/// The scrollable content of a transit detail, beneath its fixed top bar.
class TransitDetailBody extends StatelessWidget {
  const TransitDetailBody({
    required this.event,
    required this.clock,
    required this.onAsk,
    required this.onAskAboutSelection,
    super.key,
  });

  final TransitEvent event;
  final DateTime Function() clock;
  final ValueChanged<String>? onAsk;
  final ValueChanged<String>? onAskAboutSelection;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: HomeKey.transitOrbitDetailScrollable,
    padding: EdgeInsets.fromLTRB(24.r, 48.r, 24.r, 32.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TransitDetailDateChip(event: event),
        ),
        SizedBox(height: 12.r),
        Hero(
          key: HomeKey.transitOrbitDetailCountdownHero,
          tag: TransitOrbitHero.countdown(event.id),
          transitionOnUserGestures: true,
          flightShuttleBuilder: TransitOrbitHero.morphShuttle,
          child: TransitDetailCountdown(
            occursAt: event.narrativeWindow == null
                ? event.entryAt ??
                      event.exactAt ??
                      event.exitAt ??
                      event.occursAt
                : event.occursAt,
            clock: clock,
          ),
        ),
        SizedBox(height: 24.r),
        TransitDetailReading(
          event: event,
          onAsk: onAsk,
          onAskAboutSelection: onAskAboutSelection,
        ),
        SizedBox(height: 24.r),
        TransitDetailMilestones(event: event),
      ],
    ),
  );
}
