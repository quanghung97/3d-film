import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:lifelight/presentation/onboarding/widgets/onboarding_slide.dart';

/// A 3-slide introduction carousel shown once to a fresh install at
/// [Routes.onboarding]. "Skip"/finishing the last slide both mark onboarding
/// as seen (via the app-scoped `AuthBloc`) and continue to [Routes.login].
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  static const _pageCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    context.read<OnboardingBloc>().add(OnboardingEvent.pageChanged(index));
  }

  void _onNext(int currentPage) {
    if (currentPage == _pageCount - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _finish() {
    context.read<AuthBloc>().add(const AuthEvent.onboardingSeen());
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slides = [
      OnboardingSlide(
        illustration: Assets.images.imageSplashWelcome.image(height: 200.h),
        title: l10n.onboardingSlide1Title,
        description: l10n.onboardingSlide1Description,
      ),
      OnboardingSlide(
        illustration: Assets.images.imageSplashWelcome.image(height: 200.h),
        title: l10n.onboardingSlide2Title,
        description: l10n.onboardingSlide2Description,
      ),
      OnboardingSlide(
        illustration: Assets.images.imageSplashWelcome.image(height: 200.h),
        title: l10n.onboardingSlide3Title,
        description: l10n.onboardingSlide3Description,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    l10n.onboardingSkip,
                    style: AppTypography.of(context).body.compact,
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: slides,
              ),
            ),
            BlocBuilder<OnboardingBloc, OnboardingState>(
              buildWhen: (previous, current) =>
                  previous.currentPage != current.currentPage,
              builder: (context, state) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: OnboardingPageIndicator(
                    pageCount: _pageCount,
                    currentPage: state.currentPage,
                  ),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: BlocBuilder<OnboardingBloc, OnboardingState>(
                buildWhen: (previous, current) =>
                    previous.currentPage != current.currentPage,
                builder: (context, state) {
                  final isLast = state.currentPage == _pageCount - 1;
                  return SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: isLast
                          ? l10n.onboardingGetStarted
                          : l10n.onboardingNext,
                      size: AppButtonSize.l,
                      onPressed: () => _onNext(state.currentPage),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
