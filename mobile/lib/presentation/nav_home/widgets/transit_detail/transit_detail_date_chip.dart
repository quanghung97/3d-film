import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_date_label.dart';

/// The date chip (`Frame 1000004545`): its label and `bg-unactive` frame with
/// `stroke-color-4` border fly together from the orbit.
class TransitDetailDateChip extends StatelessWidget {
  const TransitDetailDateChip({required this.event, super.key});

  final TransitEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Hero(
      key: HomeKey.transitOrbitDetailDateHero,
      tag: TransitOrbitHero.date(event.id),
      transitionOnUserGestures: true,
      flightShuttleBuilder: TransitOrbitHero.morphShuttle,
      child: Container(
        key: HomeKey.transitOrbitDetailDate,
        padding: EdgeInsets.all(6.r),
        decoration: BoxDecoration(
          color: colors.bg.unactive,
          border: Border.all(color: colors.border.faint),
          borderRadius: BorderRadius.circular(AppRadius.xxs),
        ),
        child: TransitOrbitDateLabel(
          event: event,
          monthKey: HomeKey.transitOrbitDetailMonth,
          daysKey: HomeKey.transitOrbitDetailDays,
          showWindow: true,
        ),
      ),
    );
  }
}
