import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_reporting.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';

/// Route arguments for the post-onboarding first-reading transition.
final class AhaMomentRouteArgs {
  const AhaMomentRouteArgs({required this.openPaywallAfterDelay});

  /// Whether the mandatory delay should be followed by the onboarding paywall.
  final bool openPaywallAfterDelay;
}

/// First-reading screen shown during the post-onboarding transition.
class AhaMomentScreen extends StatefulWidget {
  const AhaMomentScreen({
    this.onDelayComplete,
    this.analytics = const NoopAnalyticsService(),
    super.key,
  });

  /// Called once after the mandatory first-reading delay completes.
  final VoidCallback? onDelayComplete;

  /// Records Sheet 1 #6. Defaults to a no-op so a bare mount — widget tests,
  /// previews — needs no DI, while the route supplies the real service.
  final IAnalyticsService analytics;

  @override
  State<AhaMomentScreen> createState() => _AhaMomentScreenState();
}

class _AhaMomentScreenState extends State<AhaMomentScreen> {
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _reportViewed();
    final callback = widget.onDelayComplete;
    if (callback != null) {
      _delayTimer = Timer(const Duration(seconds: 2), callback);
    }
  }

  /// Sheet 1 #6 `aha_moment_viewed`, and the `aha_moment_consumed` property.
  ///
  /// Reported from `initState`, not from the delay callback: the row measures
  /// that the free reading was shown, and it has been shown whether or not the
  /// user stays the full two seconds.
  ///
  /// `AuthBloc` is app-scoped and read through this widget's own context, so
  /// nothing about the route has to supply the identity. It is read optionally
  /// because widget tests and previews mount this screen bare.
  void _reportViewed() {
    final user = context.read<AuthBloc?>()?.state.user;
    final interest = user?.interests?.firstOrNull;
    unawaited(
      widget.analytics.logEvent(
        AnalyticsEvent.ahaMomentViewed,
        parameters: {
          if (interest != null) AnalyticsParam.interest: interest.analyticsValue,
          if (user != null)
            AnalyticsParam.accountId: AnalyticsValue.text(user.id),
        },
      ),
    );
    unawaited(
      widget.analytics.setUserProperty(
        AnalyticsUserProperty.ahaMomentConsumed,
        const AnalyticsValue.flag(value: true),
      ),
    );
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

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
