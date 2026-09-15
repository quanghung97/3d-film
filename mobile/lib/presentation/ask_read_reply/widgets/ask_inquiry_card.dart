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

    return Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: Stack(
        key: AskReadReplyKey.inquiryCard,
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: AppCardBg(isActive: true)),
          SizedBox(
            width: double.infinity,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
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
            top: -31.h,
            right: 0,

            child: Assets.images.askPriestSacredLetterFeather.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
              width: 45.w,
              height: 68.h,
            ),
          ),
        ],
      ),
    );
  }
}
