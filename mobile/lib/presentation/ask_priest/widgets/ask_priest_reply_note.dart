import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';

class AskPriestReplyNote extends StatelessWidget {
  const AskPriestReplyNote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      key: AskPriestKey.replyNote,
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.only(top: 10.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Assets.images.askPriestReplySeal.image(width: 39.w, height: 37.h),
            SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: context.textTheme.normal.text5.copyWith(
                  color: colors.text.base.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
