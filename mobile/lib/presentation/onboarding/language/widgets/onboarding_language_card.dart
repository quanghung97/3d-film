import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Language options resolved from Figma frame 3010:6994.
class OnboardingLanguageCard extends StatelessWidget {
  const OnboardingLanguageCard({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final AppLanguageChoice selected;
  final ValueChanged<AppLanguageChoice>? onChanged;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(child: AppDialogBg()),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final language in AppLanguageChoice.values)
              Semantics(
                selected: selected == language,
                inMutuallyExclusiveGroup: true,
                child: InkWell(
                  key: OnboardingKey.languageOption(language.code),
                  onTap: onChanged == null ? null : () => onChanged!(language),
                  child: Container(
                    constraints: BoxConstraints(minHeight: 50.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 15.w,
                      vertical: 14.h,
                    ),
                    margin: EdgeInsets.only(
                      bottom: language == AppLanguageChoice.vi ? 0 : 4.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selected == language
                            ? context.appColors.border.strong
                            : Colors.transparent,
                      ),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                    child: Row(
                      children: [
                        (switch (language) {
                          AppLanguageChoice.en => Assets.icons.flags.us,
                          AppLanguageChoice.es => Assets.icons.flags.es,
                          AppLanguageChoice.fr => Assets.icons.flags.fr,
                          AppLanguageChoice.zh => Assets.icons.flags.cn,
                          AppLanguageChoice.ja => Assets.icons.flags.jp,
                          AppLanguageChoice.ko => Assets.icons.flags.kr,
                          AppLanguageChoice.vi => Assets.icons.flags.vn,
                        }).svg(width: 21.w, height: 15.h),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            switch (language) {
                              AppLanguageChoice.en => 'English (US)',
                              AppLanguageChoice.es => 'Español',
                              AppLanguageChoice.fr => 'Français',
                              AppLanguageChoice.zh => '中文（简体）',
                              AppLanguageChoice.ja => '日本語',
                              AppLanguageChoice.ko => '한국어',
                              AppLanguageChoice.vi => 'Tiếng Việt',
                            },
                            style: context.textTheme.body.text4Intrinsic.medium
                                .copyWith(
                                  color:
                                      context.appColors.text.darkBlue.primary,
                                ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Container(
                          key: selected == language
                              ? OnboardingKey.languageSelected(language.code)
                              : null,
                          width: 16.r,
                          height: 16.r,
                          padding: EdgeInsets.all(3.r),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected == language
                                  ? context.appColors.border.strong
                                  : context.appColors.border.secondary,
                            ),
                          ),
                          child: selected == language
                              ? DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: context.appColors.border.strong,
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
