import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// A compact label above a value, used by the transit milestone boxes.
class AppLabelValueBox extends StatelessWidget {
  const AppLabelValueBox({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.text.base.white;
    final body = context.textTheme.body;
    return Padding(
      padding: EdgeInsets.all(8.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: body.text5Intrinsic.copyWith(color: color)),
          SizedBox(height: 8.r),
          Text(
            value,
            style: body.text4Intrinsic.semibold.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
