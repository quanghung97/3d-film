import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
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
    final answerStyle = context.textTheme.body.text4.copyWith(
      color: colors.text.onPrimary,
      fontStyle: FontStyle.normal,
    );
    final markdownStyle = MarkdownStyleSheet.fromTheme(Theme.of(context))
        .copyWith(
          p: answerStyle,
          pPadding: EdgeInsets.zero,
          blockquote: answerStyle.copyWith(fontStyle: FontStyle.italic),
          blockquotePadding: EdgeInsets.zero,
          blockquoteDecoration: const BoxDecoration(),
          blockSpacing: 4.h,
        );

    return SizedBox(
      key: AskReadReplyKey.replyCard,
      height: 514.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -10.w,
            top: -15.h,
            width: 380.w,
            height: 455.h,
            child: Assets.images.askPriestSacredLetterFrame.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            left: 8.w,
            top: 25.h,
            right: -1.w,
            bottom: 0,
            child: Assets.images.askPriestSacredLetterPaper.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          SizedBox.expand(
            child: Padding(
              padding: EdgeInsets.fromLTRB(40.w, 87.h, 32.w, 52.h),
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
                      Padding(
                        padding: EdgeInsets.only(right: 4.w),
                        child: TextGradient(
                          gradient: AppGradients.primaryBorder,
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
                  Expanded(
                    child: SingleChildScrollView(
                      key: AskReadReplyKey.replyTextScrollable,
                      child: answer.isEmpty
                          ? const SizedBox.shrink()
                          : MarkdownBody(
                              data: answer,
                              key: AskReadReplyKey.answer,
                              styleSheet: markdownStyle,
                            ),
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
