import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_label_value_box.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';

/// Entry, exact and exit milestones from Figma `2274:17952`.
class TransitDetailMilestones extends StatelessWidget {
  const TransitDetailMilestones({required this.event, super.key});

  final TransitEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    return Column(
      children: [
        Divider(
          height: 1.r,
          thickness: 1.r,
          color: context.appColors.stroke.strokeColor3,
        ),
        SizedBox(height: 24.r),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8.r,
          children: [
            for (final (label, date, key) in [
              (
                l10n.homeTransitMilestoneEntry,
                event.entryAt,
                HomeKey.transitOrbitDetailEntry,
              ),
              (
                l10n.homeTransitMilestoneExact,
                event.exactAt,
                HomeKey.transitOrbitDetailExact,
              ),
              (
                l10n.homeTransitMilestoneExit,
                event.exitAt,
                HomeKey.transitOrbitDetailExit,
              ),
            ])
              Expanded(
                child: AppLabelValueBox(
                  key: key,
                  label: label,
                  value: date?.toLocalizedMilestone(locale: locale) ?? '-----',
                ),
              ),
          ],
        ),
      ],
    );
  }
}
