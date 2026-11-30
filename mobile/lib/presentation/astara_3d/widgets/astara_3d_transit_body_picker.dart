import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Accessible list of transit bodies that currently have scene positions.
class Astara3dTransitBodyPicker extends StatelessWidget {
  const Astara3dTransitBodyPicker({
    required this.positions,
    required this.mode,
    required this.evaluatedAtUtc,
    required this.selectedTargetId,
    required this.onSelected,
    super.key,
  });

  final List<PlanetTransitPosition> positions;
  final AstrologyMode mode;
  final DateTime? evaluatedAtUtc;
  final String? selectedTargetId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final evaluatedAt = evaluatedAtUtc;
    final evaluatedAtLabel = evaluatedAt == null
        ? null
        : intl.DateFormat.jm(l10n.localeName).format(evaluatedAt.toLocal());
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Semantics(
              header: true,
              child: Text(
                l10n.threeDSelectTransitBody,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.body.text3Intrinsic.semibold.copyWith(
                  color: colors.text.base.white,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '≈ ${l10n.threeDTransitApproximate}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.body.text5Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                if (evaluatedAtLabel != null)
                  Text(
                    l10n.threeDTransitEvaluatedAt(evaluatedAtLabel),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.body.text5Intrinsic.copyWith(
                      color: colors.text.base.white,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView.separated(
              key: Astara3dKey.transitBodyList,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                AppSpacing.md,
              ),
              itemCount: positions.length,
              separatorBuilder: (_, _) => SizedBox(height: AppSpacing.xs),
              itemBuilder: (context, index) {
                final position = positions[index];
                final targetId =
                    'transit-${position.planet.wireValue.toLowerCase()}';
                final isSelected = selectedTargetId == targetId;
                return ListTile(
                  key: Astara3dKey.transitBodyOption(targetId),
                  selected: isSelected,
                  selectedColor: colors.text.base.white,
                  selectedTileColor: colors.chip.selectedBackground,
                  title: Text(
                    position.planet.displayName(l10n, mode: mode),
                    style: context.textTheme.body.text4Intrinsic.copyWith(
                      color: isSelected
                          ? colors.text.base.white
                          : colors.text.base.whiteSecondary,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check, color: colors.text.yellow.primary)
                      : null,
                  onTap: () => onSelected(targetId),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
