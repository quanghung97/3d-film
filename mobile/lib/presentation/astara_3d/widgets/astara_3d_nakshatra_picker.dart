import 'package:flutter/material.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';

/// Accessible list for selecting any of the 27 canonical nakshatra sectors.
class Astara3dNakshatraPicker extends StatelessWidget {
  const Astara3dNakshatraPicker({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    const patterns = Astara3dNakshatraConstellations.patterns;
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
            child: Text(
              l10n.planetDetailNakshatra,
              style: context.textTheme.body.text3Intrinsic.semibold.copyWith(
                color: colors.text.base.white,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              key: Astara3dKey.nakshatraList,
              padding: EdgeInsets.only(
                left: AppSpacing.sm,
                right: AppSpacing.sm,
                bottom: AppSpacing.md,
              ),
              itemCount: patterns.length,
              separatorBuilder: (_, _) => SizedBox(height: AppSpacing.xs),
              itemBuilder: (context, index) {
                final name = patterns[index].name.nakshatraDisplayName(l10n);
                final isSelected = selectedIndex == index;
                return ListTile(
                  key: Astara3dKey.nakshatraOption(index),
                  selected: isSelected,
                  selectedColor: colors.text.base.white,
                  selectedTileColor: colors.chip.selectedBackground,
                  title: Text(
                    name,
                    style: context.textTheme.body.text4Intrinsic.copyWith(
                      color: isSelected
                          ? colors.text.base.white
                          : colors.text.base.whiteSecondary,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check, color: colors.text.yellow.primary)
                      : null,
                  onTap: () => onSelected(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
