import 'package:flutter/material.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc_wrapper.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

class LanguageBottomSheet extends StatelessWidget {
  const LanguageBottomSheet({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppLanguageBlocWrapper(
      builder: (context, selectedLanguage) {
        final l10n = AppLocalizations.of(context)!;

        return Stack(
          key: NavProfileKey.languageSheet,
          children: [
            const Positioned.fill(child: AppDialogBg(isDark: true)),
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  40.verticalSpace,
                  Text(
                    l10n.settingsLanguageTitle,
                    style: context.textTheme.body.text2.semibold.copyWith(
                      color: context.appColors.text.base.white,
                    ),
                  ),
                  32.verticalSpace,
                  ...AppLanguageManager.supportedLanguages.map((code) {
                    final isLast =
                        code == AppLanguageManager.supportedLanguages.last;

                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 8.h),
                      child: _LanguageTile(
                        code: code,
                        selected: selectedLanguage == code,
                        name: switch (code) {
                          'vi' => l10n.settingsLanguageOptionVietnamese,
                          _ => l10n.settingsLanguageOptionEnglish,
                        },
                        onTap: () {
                          if (selectedLanguage == code) return;

                          onChanged(code);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  }),
                  24.verticalSpace,
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.code,
    required this.selected,
    required this.name,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: NavProfileKey.languageOption(code),
      onTap: onTap,
      borderRadius: BorderRadius.circular(4.r),
      child: Container(
        key: NavProfileKey.languageSurface(code),
        decoration: BoxDecoration(
          color: selected ? context.appColors.bg.unactive : Colors.transparent,
          borderRadius: BorderRadius.circular(4.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        child: Row(
          children: [
            Text(
              AppLanguageManager.mapLanguageCodeToIcon(code),
              semanticsLabel: name,
              style: TextStyle(fontSize: 24.sp),
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                name,
                style: context.textTheme.body.text4.medium.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
            ),
            16.horizontalSpace,
            if (selected)
              Container(
                key: NavProfileKey.languageSelectionIndicator(code),
                height: 8.r,
                width: 8.r,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.primaryBorder,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
