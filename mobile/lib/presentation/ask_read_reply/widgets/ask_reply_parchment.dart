import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/gen/fonts.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';

/// Renders the returned answer on the vintage frame and parchment artwork.
class AskReplyParchment extends StatelessWidget {
  const AskReplyParchment({required this.turn, super.key});

  final AskTurnEntity turn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final answer = turn.answer?.trim() ?? '';

    return ConstrainedBox(
      key: AskReadReplyKey.replyCard,
      constraints: BoxConstraints(minHeight: 514.h),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -10.w,
            top: -15.h,
            width: 380.w,
            height: 467.h,
            child: Assets.images.askPriestSacredLetterFrame.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            left: 12.w,
            top: 25.h,
            right: -1.w,
            bottom: -3.h,
            child: Assets.images.askPriestSacredLetterPaper.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.fromLTRB(36.w, 87.h, 46.w, 32.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.askReadReplyCounsel,
                          style: context.textTheme.body.regular.copyWith(
                            color: colors.text.onPrimary,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Flexible(
                        child: ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) => LinearGradient(
                            colors: [
                              colors.chip.selectedText,
                              colors.border.strong,
                            ],
                          ).createShader(bounds),
                          child: Text(
                            l10n.askReadReplyPriest,
                            textAlign: TextAlign.right,
                            style: context.textTheme.body.regular.copyWith(
                              color: Colors.white,
                              fontFamily: FontFamily.cormorantGaramond,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    height: 1.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.border.secondary, colors.border.strong],
                      ),
                    ),
                  ),
                  SizedBox(height: 19.h),
                  if (answer.isNotEmpty)
                    Text(
                      answer,
                      key: AskReadReplyKey.answer,
                      style: context.textTheme.body.text4.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
