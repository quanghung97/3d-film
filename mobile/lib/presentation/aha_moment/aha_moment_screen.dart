import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';

/// Route arguments for the first-reading continuation.
final class AhaMomentRouteArgs {
  const AhaMomentRouteArgs({required this.openPaywallAfterContinue});

  /// Whether the deferred paid reading selection should resume at the paywall.
  final bool openPaywallAfterContinue;
}

/// Static first-reading screen shown immediately after onboarding.
class AhaMomentScreen extends StatelessWidget {
  const AhaMomentScreen({this.onContinue, super.key});

  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        key: AhaMomentKey.screen,
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Assets.images.imageOnboardingBackground.image(
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 68.h, 16.w, 30.h),
              child: Column(
                children: [
                  Text(
                    l10n.ahaMomentEyebrow,
                    key: AhaMomentKey.eyebrow,
                    style: typography.body.text5.copyWith(
                      color: context.appColors.text.accent,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    l10n.ahaMomentTitle,
                    key: AhaMomentKey.title,
                    style: typography.title.display.regular.copyWith(
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 107.h),
                  const _AhaMomentCard(),
                  if (onContinue != null) ...[
                    SizedBox(height: 20.h),
                    TextButton(
                      key: AhaMomentKey.continueButton,
                      onPressed: onContinue,
                      child: Text(
                        l10n.onboardingContinue,
                        style: typography.body.text1.copyWith(
                          color: context.appColors.text.accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AhaMomentCard extends StatelessWidget {
  const _AhaMomentCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return SizedBox(
      key: AhaMomentKey.card,
      width: double.infinity,
      height: 390.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24.w, 106.h, 24.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.ahaMomentCardTitle,
                    key: AhaMomentKey.cardTitle,
                    style: typography.body.text1.copyWith(
                      color: colors.text.onPrimary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.border.secondary,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    l10n.ahaMomentContent,
                    key: AhaMomentKey.content,
                    style: typography.body.text4.copyWith(
                      color: colors.text.secondary,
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
