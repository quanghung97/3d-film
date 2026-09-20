import 'package:flutter/material.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc_wrapper.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/core/i18n/l10n.dart';

class LanguageBottomSheet extends StatelessWidget {
  const LanguageBottomSheet({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppLanguageBlocWrapper(
      builder: (context, selectedLanguage) {
        return Container(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
          decoration: BoxDecoration(
            color: context.appColors.bg.scaffold,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: context.appColors.text.base.white.withValues(
                      alpha: 0.2,
                    ),
                    borderRadius: BorderRadius.circular(99.r),
                  ),
                ),
              ),
              20.verticalSpace,
              Text(
                l10n.settingsLanguageTitle,
                style: context.textTheme.body.text2.semibold.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
              12.verticalSpace,
              ...AppLanguageManager.supportedLanguages.map(
                (code) => _LanguageTile(
                  code: code,
                  selected: selectedLanguage == code,
                  onTap: () {
                    if (selectedLanguage == code) return;

                    onChanged(code);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        child: Row(
          children: [
            Text(
              AppLanguageManager.mapLanguageCodeToIcon(code),
              style: TextStyle(fontSize: 24.sp),
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                AppLanguageManager.mapLanguageCodeToName(code),
                style: context.textTheme.body.text4.medium.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check,
                size: 20.r,
                color: context.appColors.text.yellow.primary,
              ),
          ],
        ),
      ),
    );
  }
}
