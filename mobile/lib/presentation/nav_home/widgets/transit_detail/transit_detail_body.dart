import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'transit_detail_countdown.dart';
import 'transit_detail_date_chip.dart';
import 'transit_detail_milestones.dart';
import 'transit_detail_reading.dart';
import 'transit_detail_topics.dart';

/// The scrollable content of a transit detail, beneath its fixed top bar.
class TransitDetailBody extends StatelessWidget {
  const TransitDetailBody({
    required this.event,
    required this.clock,
    required this.onAsk,
    required this.onAskAboutSelection,
    this.initialTopicId,
    super.key,
  });

  final TransitEvent event;
  final String? initialTopicId;
  final DateTime Function() clock;
  final ValueChanged<String>? onAsk;
  final ValueChanged<String>? onAskAboutSelection;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: HomeKey.transitOrbitDetailScrollable,
    padding: EdgeInsets.symmetric(vertical: 48.r).copyWith(bottom: 32.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.r),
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
            ],
          ),
        ),
        SizedBox(height: 24.r),
        if (event.topics.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.r),
            child: TransitDetailReading(
              event: event,
              onAsk: onAsk,
              onAskAboutSelection: onAskAboutSelection,
            ),
          )
        else
          TransitDetailTopics(
            event: event,
            initialTopicId: initialTopicId,
            onAsk: onAsk,
            onAskAboutSelection: onAskAboutSelection,
          ),
        SizedBox(height: 24.r),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.r),
          child: TransitDetailMilestones(event: event),
        ),
      ],
    ),
  );
}
