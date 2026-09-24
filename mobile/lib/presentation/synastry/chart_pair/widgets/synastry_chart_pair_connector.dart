import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';

/// The visual connector between the two chart columns.
class SynastryChartPairConnector extends StatelessWidget {
  const SynastryChartPairConnector({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32.r,
      height: 32.r,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.subtleCardBorder,
      ),
      child: Icon(
        Icons.add,
        size: 16.r,
        color: context.appColors.text.darkBlue.primary,
      ),
    );
  }
}
