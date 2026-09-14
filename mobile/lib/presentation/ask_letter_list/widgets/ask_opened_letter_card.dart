import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';

/// Figma's light opened-letter row for a turn whose envelope was opened.
class AskOpenedLetterCard extends StatelessWidget {
  const AskOpenedLetterCard({required this.turn, super.key});

  final AskTurnEntity turn;

  @override
  Widget build(BuildContext context) {
    final answer = turn.answer?.trim();
    final colors = context.appColors;

    return Semantics(
      container: true,
      child: SizedBox(
        key: AskLetterListKey.openedTurnItem(turn.id),
        width: 358.w,
        height: answer == null || answer.isEmpty ? 80.h : 96.h,
        child: Stack(
          children: [
            const Positioned.fill(child: AppDialogBg(isLighter: true)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Assets.images.askPriestReplySeal.image(
                    width: 48.w,
                    height: 40.h,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          turn.question,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.title.small.copyWith(
                            color: colors.text.onPrimary,
                          ),
                        ),
                        if (answer != null && answer.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            answer,
                            key: AskLetterListKey.answerPreview(turn.id),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.body.text4.copyWith(
                              color: colors.text.onPrimary.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    DateFormat.jm(
                      Localizations.localeOf(context).toString(),
                    ).format(turn.createdAt.toLocal()),
                    style: context.textTheme.body.text4.copyWith(
                      color: colors.text.onPrimary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
