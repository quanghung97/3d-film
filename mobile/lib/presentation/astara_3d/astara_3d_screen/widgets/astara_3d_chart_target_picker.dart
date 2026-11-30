import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Screen-reader entry point for selectable natal objects in the 3D scene.
class Astara3dChartTargetPicker extends StatelessWidget {
  const Astara3dChartTargetPicker({
    required this.options,
    required this.selectedTargetId,
    required this.onSelected,
    super.key,
  });

  final List<({String id, String label})> options;
  final String? selectedTargetId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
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
                l10n.threeDChooseChartObject,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.body.text3Intrinsic.semibold.copyWith(
                  color: colors.text.base.white,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                AppSpacing.md,
              ),
              key: Astara3dKey.chartTargetList,
              itemCount: options.length,
              separatorBuilder: (_, _) => SizedBox(height: AppSpacing.xs),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selectedTargetId == option.id;
                return ListTile(
                  key: Astara3dKey.chartTargetOption(option.id),
                  selected: isSelected,
                  selectedColor: colors.text.base.white,
                  selectedTileColor: colors.chip.selectedBackground,
                  title: Text(
                    option.label,
                    style: context.textTheme.body.text4Intrinsic.copyWith(
                      color: isSelected
                          ? colors.text.base.white
                          : colors.text.base.whiteSecondary,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check, color: colors.text.yellow.primary)
                      : null,
                  onTap: () => onSelected(option.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
