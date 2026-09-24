import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// One populated chart column in the pair.
class SynastryChartColumn extends StatelessWidget {
  const SynastryChartColumn({
    required this.label,
    required this.nameKey,
    required this.name,
    required this.birthDate,
    required this.sign,
    super.key,
  });

  final String label;
  final Key nameKey;
  final String name;
  final DateTime? birthDate;
  final ZodiacSign? sign;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;

    return SizedBox(
      width: 140.r,
      child: Column(
        children: [
          TextGradient(
            gradient: AppGradients.primaryBorder,
            child: Text(label, style: typography.body.text5Intrinsic128.medium),
          ),
          SizedBox(height: 10.r),
          SynastryAvatar(width: 140.r, height: 136.r, sign: sign),
          SizedBox(height: 10.r),
          Text(
            name,
            key: nameKey,
            textAlign: TextAlign.center,
            style: typography.body.text4Intrinsic.semibold.copyWith(
              color: colors.text.base.white,
            ),
          ),
          if (birthDate != null)
            Text(
              birthDate!.toDDMMYYYY,
              textAlign: TextAlign.center,
              style: typography.body.text5Intrinsic128.copyWith(
                color: colors.text.base.white,
              ),
            ),
        ],
      ),
    );
  }
}
