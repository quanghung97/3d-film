import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';

/// Displays the original question on the cream inquiry card.
class AskInquiryCard extends StatelessWidget {
  const AskInquiryCard({required this.turn, super.key});

  final AskTurnEntity turn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return ConstrainedBox(
      key: AskReadReplyKey.inquiryCard,
      constraints: BoxConstraints(minHeight: 164.h),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 31.h,
            left: 0,
            right: 0,
            bottom: 27.h,
            child: const AppDialogBg(),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.fromLTRB(12.w, 44.h, 12.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.askReadReplyInquiry,
                    style: context.textTheme.body.emphasis.copyWith(
                      color: colors.text.onPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '“${turn.question}”',
                    key: AskReadReplyKey.question,
                    style: context.textTheme.body.text4.copyWith(
                      color: colors.text.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 12.w,
            width: 45.w,
            height: 68.h,
            child: Assets.images.askPriestSacredLetterFeather.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }
}
