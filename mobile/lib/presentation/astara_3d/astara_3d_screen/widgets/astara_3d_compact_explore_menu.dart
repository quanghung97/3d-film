import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Corner menu for less frequent exploration actions over the chart.
class Astara3dCompactExploreMenu extends StatelessWidget {
  const Astara3dCompactExploreMenu({
    required this.showTransits,
    required this.showDasha,
    required this.canOpenTransitTimeline,
    required this.hasAvailableTransitBodies,
    required this.selectedTransitDate,
    required this.onOverview,
    required this.onToggleTransits,
    required this.onToggleDasha,
    required this.onOpenTransitTimeline,
    required this.onChooseTransitBody,
    required this.onChooseNakshatra,
    required this.onChooseTransitDate,
    required this.onReturnTransitToLive,
    super.key,
  });

  final bool showTransits;
  final bool showDasha;
  final bool canOpenTransitTimeline;
  final bool hasAvailableTransitBodies;
  final DateTime? selectedTransitDate;
  final VoidCallback onOverview;
  final VoidCallback onToggleTransits;
  final VoidCallback onToggleDasha;
  final VoidCallback onOpenTransitTimeline;
  final VoidCallback onChooseTransitBody;
  final VoidCallback onChooseNakshatra;
  final VoidCallback onChooseTransitDate;
  final VoidCallback onReturnTransitToLive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return PopupMenuButton<_ExploreAction>(
      key: Astara3dKey.exploreMenu,
      tooltip: l10n.threeDControls,
      position: PopupMenuPosition.over,
      color: const Color(0xff10152a).withValues(alpha: 0.97),
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.text.base.white.withValues(alpha: 0.2)),
      ),
      menuPadding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      style: IconButton.styleFrom(
        foregroundColor: colors.text.base.white,
        backgroundColor: const Color(0xff080c1e).withValues(alpha: 0.72),
        side: BorderSide(color: colors.text.base.white.withValues(alpha: 0.24)),
        shape: const CircleBorder(),
        // Keep the corner trigger at 48 logical pixels on compact screens.
        minimumSize: const Size.square(48),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(Icons.tune_rounded, size: 22.r),
      onSelected: (action) {
        switch (action) {
          case _ExploreAction.overview:
            onOverview();
          case _ExploreAction.nakshatra:
            onChooseNakshatra();
          case _ExploreAction.transits:
            onToggleTransits();
          case _ExploreAction.dasha:
            onToggleDasha();
          case _ExploreAction.transitTimeline:
            onOpenTransitTimeline();
          case _ExploreAction.transitBody:
            onChooseTransitBody();
          case _ExploreAction.transitDate:
            onChooseTransitDate();
          case _ExploreAction.liveTransit:
            onReturnTransitToLive();
        }
      },
      itemBuilder: (context) => [
        _item(
          context,
          action: _ExploreAction.overview,
          key: Astara3dKey.overview,
          icon: Icons.center_focus_strong,
          label: l10n.threeDOverview,
        ),
        _item(
          context,
          action: _ExploreAction.nakshatra,
          key: Astara3dKey.nakshatraPicker,
          icon: Icons.grid_view_rounded,
          label: l10n.planetDetailNakshatra,
        ),
        _item(
          context,
          action: _ExploreAction.transits,
          key: Astara3dKey.transitLayerToggle,
          icon: showTransits
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          label: l10n.threeDTransit,
          selected: showTransits,
          toggled: showTransits,
        ),
        _item(
          context,
          action: _ExploreAction.dasha,
          key: Astara3dKey.dashaLayerToggle,
          icon: showDasha ? Icons.auto_awesome : Icons.auto_awesome_outlined,
          label: l10n.chartLifeCyclesTitle,
          selected: showDasha,
          toggled: showDasha,
        ),
        if (canOpenTransitTimeline)
          _item(
            context,
            action: _ExploreAction.transitTimeline,
            key: Astara3dKey.transitTimelineAction,
            icon: Icons.timeline,
            label: l10n.homeTransitOrbitLabel,
          ),
        if (showTransits && hasAvailableTransitBodies)
          _item(
            context,
            action: _ExploreAction.transitBody,
            key: Astara3dKey.transitBodyPicker,
            icon: Icons.hub_outlined,
            label: l10n.threeDSelectTransitBody,
          ),
        if (showTransits)
          _item(
            context,
            action: _ExploreAction.transitDate,
            key: Astara3dKey.transitDatePicker,
            icon: Icons.calendar_month_outlined,
            label: selectedTransitDate == null
                ? l10n.homeTransitOrbitToday
                : MaterialLocalizations.of(
                    context,
                  ).formatShortDate(selectedTransitDate!),
          ),
        if (showTransits && selectedTransitDate != null)
          _item(
            context,
            action: _ExploreAction.liveTransit,
            key: Astara3dKey.transitLiveAction,
            icon: Icons.my_location_outlined,
            label: l10n.homeTransitOrbitToday,
          ),
      ],
    );
  }

  PopupMenuItem<_ExploreAction> _item(
    BuildContext context, {
    required _ExploreAction action,
    required Key key,
    required IconData icon,
    required String label,
    bool selected = false,
    bool? toggled,
  }) => PopupMenuItem<_ExploreAction>(
    key: key,
    value: action,
    // PopupMenuItem's default height is 48 logical pixels.
    padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: Semantics(
      toggled: toggled,
      child: SizedBox(
        width: 224.w,
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.r,
              color: context.appColors.text.yellow.primary,
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.body.text4Intrinsic.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
            ),
            if (selected) ...[
              SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.check,
                size: 18.r,
                color: context.appColors.text.yellow.primary,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

enum _ExploreAction {
  overview,
  nakshatra,
  transits,
  dasha,
  transitTimeline,
  transitBody,
  transitDate,
  liveTransit,
}
