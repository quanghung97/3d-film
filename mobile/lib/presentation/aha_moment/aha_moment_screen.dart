import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:astara/presentation/aha_moment/widgets/aha_moment_signature_card.dart';
import 'package:astara/presentation/onboarding/widgets/onboarding_page_indicator.dart';

/// Route arguments for the post-onboarding first-reading transition.
final class AhaMomentRouteArgs {
  const AhaMomentRouteArgs({
    required this.openPaywallOnContinue,
    this.signatures = const [],
    this.firstFreeView = false,
  });

  final bool openPaywallOnContinue;
  final List<OnboardingSignature> signatures;
  final bool firstFreeView;
}

/// First-reading carousel, based on Figma frame `2452:18077`.
class AhaMomentScreen extends StatefulWidget {
  const AhaMomentScreen({
    this.signatures = const [],
    this.onContinue,
    this.analytics = const NoopAnalyticsService(),
    this.eventTracking,
    this.firstFreeView = false,
    this.loading = false,
    this.onRetry,
    super.key,
  });

  final List<OnboardingSignature> signatures;
  final Future<void> Function()? onContinue;
  final IAnalyticsService analytics;
  final EventTrackingManager? eventTracking;
  final bool firstFreeView;
  final bool loading;
  final Future<void> Function()? onRetry;

  @override
  State<AhaMomentScreen> createState() => _AhaMomentScreenState();
}

class _AhaMomentScreenState extends State<AhaMomentScreen> {
  bool _continuing = false;
  int _currentPage = 0;
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc?>()?.state.user;
    unawaited(
      (widget.eventTracking ?? EventTrackingManager(widget.analytics))
          .reportAhaMomentViewed(user, firstFreeView: widget.firstFreeView),
    );
  }

  Future<void> _onContinue() async {
    if (_continuing || widget.onContinue == null) return;
    setState(() => _continuing = true);
    try {
      if (_currentPage < widget.signatures.length - 1) {
        await _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        return;
      }
      await widget.onContinue!();
    } finally {
      if (mounted) setState(() => _continuing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final colors = context.appColors;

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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final scale = constraints.maxWidth / 390;
                  return Stack(
                    children: [
                      Positioned(
                        left: -138 * scale,
                        top: 4 * scale,
                        width: 667 * scale,
                        height: 1155 * scale,
                        child: Assets.images.firstGlimpseBackdrop.image(
                          fit: BoxFit.fill,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      //* Reading Header Section: Introduce the personal reading.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * 0.3,
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Text(
                                l10n.ahaMomentEyebrow,
                                key: AhaMomentKey.eyebrow,
                                style: typography.body.text5Intrinsic128
                                    .copyWith(
                                      color: colors.text.yellow.primary,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.ahaMomentTitle,
                                key: AhaMomentKey.title,
                                style: typography.title.displayRegular.copyWith(
                                  color: AppColors.firstGlimpseTitle,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      //* Insight Carousel Section: Display the complete saved reading.
                      Expanded(
                        child: widget.loading
                            ? Padding(
                                padding: EdgeInsets.all(AppSpacing.lg),
                                child: AppShimmerV2(
                                  key: AhaMomentKey.loading,
                                  baseColor: colors.surface.card,
                                  highlightColor: colors.text.base.white,
                                  child: SizedBox.expand(
                                    child: ColoredBox(
                                      color: colors.text.base.white,
                                    ),
                                  ),
                                ),
                              )
                            : widget.signatures.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Center(
                                  child: Text(
                                    l10n.ahaMomentEmpty,
                                    key: AhaMomentKey.emptyState,
                                    style: typography.body.compact.copyWith(
                                      color: colors.text.base.white,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              )
                            : PageView.builder(
                                key: AhaMomentKey.carousel,
                                controller: _pageController,
                                itemCount: widget.signatures.length,
                                onPageChanged: (page) =>
                                    setState(() => _currentPage = page),
                                itemBuilder: (context, index) {
                                  final signature = widget.signatures[index];
                                  return Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      16,
                                      16,
                                      24,
                                    ),
                                    child: AhaMomentSignatureCard(
                                      key: AhaMomentKey.signatureCard(
                                        signature.id,
                                      ),
                                      signature: signature,
                                    ),
                                  );
                                },
                              ),
                      ),
                      //* Continue Section: Leave only after an explicit action.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.signatures.length > 1) ...[
                              OnboardingPageIndicator(
                                key: AhaMomentKey.pageIndicator,
                                pageCount: widget.signatures.length,
                                currentPage: _currentPage,
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (!widget.loading &&
                                widget.signatures.isEmpty &&
                                widget.onRetry != null) ...[
                              AppButton(
                                buttonKey: AhaMomentKey.retryButton,
                                size: AppButtonSize.l,
                                label: l10n.tryAgain,
                                onPressed: widget.onRetry,
                              ),
                              SizedBox(height: AppSpacing.sm),
                            ],
                            AppButton(
                              buttonKey: AhaMomentKey.continueButton,
                              size: AppButtonSize.l,
                              label: l10n.onboardingContinue,
                              enabled: !_continuing,
                              onPressed: widget.onContinue == null
                                  ? null
                                  : _onContinue,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
