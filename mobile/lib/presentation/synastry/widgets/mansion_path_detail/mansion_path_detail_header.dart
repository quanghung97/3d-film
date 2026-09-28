import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_sheet_title.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_year_ribbon.dart';

class MansionPathDetailHeader extends StatelessWidget {
  const MansionPathDetailHeader({required this.year, super.key});

  final int year;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const MansionPathDetailSheetTitle(),
      SizedBox(height: AppSpacing.lg),
      MansionPathDetailYearRibbon(year: year),
      SizedBox(height: AppSpacing.lg),
    ],
  );
}
