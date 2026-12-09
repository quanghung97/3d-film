import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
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
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final language in AppLanguageChoice.values) ...[
          Semantics(
            selected: selected == language,
            inMutuallyExclusiveGroup: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: OnboardingKey.languageOption(language.code),
                onTap: onChanged == null ? null : () => onChanged!(language),
                borderRadius: BorderRadius.circular(4.r),
                child: Container(
                  constraints: BoxConstraints(minHeight: 52.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 15.h,
                  ),
                  decoration: BoxDecoration(
                    color: selected == language
                        ? AppColors.onboardingSelectedFill
                        : context.appColors.bg.unactive.withValues(alpha: 0.1),
                    border: Border.all(
                      color: selected == language
                          ? AppColors.onboardingSelectedBorder
                          : Colors.transparent,
                    ),
                    borderRadius: BorderRadius.circular(4.r),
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
                          style: context.textTheme.body.text4Mono.copyWith(
                            color: context.appColors.text.onOverlay,
                          ),
                        ),
                      ),
                      if (selected == language)
                        SizedBox(
                          key: OnboardingKey.languageSelected(language.code),
                          width: 16.r,
                          height: 16.r,
                          child: Center(
                            child: Assets.icons.iconCheck.svg(
                              width: 12.r,
                              height: 9.r,
                              colorFilter: ColorFilter.mode(
                                context.appColors.text.onOverlay,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (language != AppLanguageChoice.vi) SizedBox(height: 8.h),
        ],
      ],
    );
  }
}
