import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Returns the scene camera to its overview framing.
class Astara3dExploreControls extends StatelessWidget {
  const Astara3dExploreControls({
    required this.onOverview,
    required this.showTransits,
    required this.showDasha,
    required this.canOpenTransitTimeline,
    required this.hasAvailableTransitBodies,
    required this.onToggleTransits,
    required this.onToggleDasha,
    required this.onOpenTransitTimeline,
    required this.onChooseTransitBody,
    required this.onChooseNakshatra,
    required this.selectedTransitDate,
    required this.onChooseTransitDate,
    required this.onReturnTransitToLive,
    super.key,
  });

  /// Resets the selected chart entity and camera target.
  final VoidCallback onOverview;

  /// Whether current transit positions are visible in the scene.
  final bool showTransits;

  /// Whether active life-period highlights are visible.
  final bool showDasha;

  /// Whether the source demo has snapshot data for the current chart mode.
  final bool canOpenTransitTimeline;

  /// Whether the enabled transit layer currently has selectable scene bodies.
  final bool hasAvailableTransitBodies;

  /// Toggles the transit overlay without changing the natal chart layer.
  final VoidCallback onToggleTransits;

  /// Toggles the life-period highlight layer.
  final VoidCallback onToggleDasha;

  /// Opens the timeline of source transit snapshots.
  final VoidCallback onOpenTransitTimeline;

  /// Opens the accessible list of rendered transit bodies.
  final VoidCallback onChooseTransitBody;

  /// Opens the accessible list of the 27 canonical nakshatra sectors.
  final VoidCallback onChooseNakshatra;

  /// Local calendar day selected for transit exploration, or null for live time.
  final DateTime? selectedTransitDate;

  /// Opens the calendar to choose a past or future transit date.
  final VoidCallback onChooseTransitDate;

  /// Returns transit positions to the current live time.
  final VoidCallback onReturnTransitToLive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Align(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showTransits) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: Astara3dKey.transitDatePicker,
                    onPressed: onChooseTransitDate,
                    icon: Icon(Icons.calendar_month, size: 20.r),
                    label: Text(
                      selectedTransitDate == null
                          ? l10n.homeTransitOrbitToday
                          : MaterialLocalizations.of(
                              context,
                            ).formatShortDate(selectedTransitDate!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (selectedTransitDate != null) ...[
                  SizedBox(width: AppSpacing.xs),
                  TextButton.icon(
                    key: Astara3dKey.transitLiveAction,
                    onPressed: onReturnTransitToLive,
                    icon: Icon(Icons.my_location, size: 18.r),
                    label: Text(l10n.homeTransitOrbitToday),
                  ),
                ],
              ],
            ),
            SizedBox(height: AppSpacing.xs),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                key: Astara3dKey.nakshatraPicker,
                onPressed: onChooseNakshatra,
                icon: const Icon(Icons.grid_view),
                label: Text(l10n.planetDetailNakshatra),
              ),
              Semantics(
                container: true,
                button: true,
                enabled: true,
                toggled: showTransits,
                label: l10n.threeDTransit,
                onTap: onToggleTransits,
                child: ExcludeSemantics(
                  child: OutlinedButton.icon(
                    key: Astara3dKey.transitLayerToggle,
                    onPressed: onToggleTransits,
                    icon: Icon(
                      showTransits ? Icons.visibility : Icons.visibility_off,
                    ),
                    label: Text(l10n.threeDTransit),
                  ),
                ),
              ),
              if (canOpenTransitTimeline)
                OutlinedButton.icon(
                  key: Astara3dKey.transitTimelineAction,
                  onPressed: onOpenTransitTimeline,
                  icon: const Icon(Icons.timeline),
                  label: Text(l10n.homeTransitOrbitLabel),
                ),
              Semantics(
                container: true,
                button: true,
                enabled: true,
                toggled: showDasha,
                label: l10n.chartLifeCyclesTitle,
                onTap: onToggleDasha,
                child: ExcludeSemantics(
                  child: OutlinedButton.icon(
                    key: Astara3dKey.dashaLayerToggle,
                    onPressed: onToggleDasha,
                    icon: Icon(
                      showDasha
                          ? Icons.auto_awesome
                          : Icons.auto_awesome_outlined,
                    ),
                    label: Text(l10n.chartLifeCyclesTitle),
                  ),
                ),
              ),
              if (showTransits && hasAvailableTransitBodies)
                OutlinedButton.icon(
                  key: Astara3dKey.transitBodyPicker,
                  onPressed: onChooseTransitBody,
                  icon: const Icon(Icons.hub_outlined),
                  label: Text(l10n.threeDSelectTransitBody),
                ),
              OutlinedButton.icon(
                key: Astara3dKey.overview,
                onPressed: onOverview,
                icon: const Icon(Icons.center_focus_strong),
                label: Text(l10n.threeDOverview),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
