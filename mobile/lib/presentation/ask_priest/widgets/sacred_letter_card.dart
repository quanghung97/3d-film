import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';

class SacredLetterCard extends StatefulWidget {
  const SacredLetterCard({this.onChanged, super.key});

  final ValueChanged<String>? onChanged;

  @override
  State<SacredLetterCard> createState() => _SacredLetterCardState();
}

class _SacredLetterCardState extends State<SacredLetterCard> {
  static const _maxQuestionLength = 500;

  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final placeholderColor = colors.text.placeholder.withValues(alpha: 0.5);

    return SizedBox(
      width: 358.w,
      height: 502.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -6.w,
            top: -4.h,
            width: 372.w,
            height: 456.h,
            child: Assets.images.askPriestSacredLetterFrame.image(
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            left: 12.w,
            top: 40.h,
            width: 328.w,
            height: 461.h,
            child: Assets.images.askPriestSacredLetterPaper.image(
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            left: 271.w,
            top: 0,
            width: 76.w,
            height: 114.h,
            child: Assets.images.askPriestSacredLetterFeather.image(
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            left: 16.w,
            top: 71.h,
            width: 332.w,
            height: 411.h,
            child: Padding(
              padding: EdgeInsets.all(24.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.askPriestLetterTitle,
                    style: context.textTheme.title.small.copyWith(
                      color: colors.text.onPrimary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  SizedBox(height: 20.r),
                  Expanded(
                    child: TextField(
                      key: AskPriestKey.questionField,
                      controller: _controller,
                      onChanged: widget.onChanged,
                      expands: true,
                      maxLines: null,
                      maxLength: _maxQuestionLength,
                      maxLengthEnforcement: MaxLengthEnforcement.enforced,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textAlignVertical: TextAlignVertical.top,
                      style: context.textTheme.body.text4.copyWith(
                        color: colors.text.onPrimary,
                      ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hint: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: l10n.askPriestQuestionPlaceholder,
                                style: context.textTheme.body.text4.copyWith(
                                  color: placeholderColor,
                                ),
                              ),
                              TextSpan(
                                text:
                                    '\n\n${l10n.askPriestQuestionDescription}',
                                style: context.textTheme.body.text5.copyWith(
                                  color: placeholderColor,
                                ),
                              ),
                            ],
                          ),
                          key: AskPriestKey.questionPlaceholder,
                        ),
                        counter: const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.r),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (context, value, _) => Container(
                      padding: EdgeInsets.only(right: 8.w),
                      alignment: Alignment.centerRight,
                      child: Text(
                        l10n.askPriestCharacterCount(
                          value.text.length,
                          _maxQuestionLength,
                        ),
                        key: AskPriestKey.characterCounter,
                        style: context.textTheme.normal.text5.copyWith(
                          color: placeholderColor,
                        ),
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
