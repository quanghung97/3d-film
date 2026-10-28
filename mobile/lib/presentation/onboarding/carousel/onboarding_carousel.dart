import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/presentation/onboarding/carousel/onboarding_carousel_slide_data.dart';
import 'package:astara/presentation/onboarding/carousel/widgets/onboarding_carousel_slide.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/widgets/onboarding_page_indicator.dart';

/// The introductory carousel shown before the birth-data onboarding steps.
class OnboardingCarousel extends StatefulWidget {
  const OnboardingCarousel({required this.onComplete, super.key});

  /// Called when the user skips or completes the final carousel slide.
  final VoidCallback onComplete;

  @override
  State<OnboardingCarousel> createState() => _OnboardingCarouselState();
}

class _OnboardingCarouselState extends State<OnboardingCarousel> {
  final _pageController = PageController();
  int _currentPage = 0;
  bool _isChangingPage = false;
  bool _completed = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<OnboardingCarouselSlideData> _slides(AppLocalizations l10n) => [
    OnboardingCarouselSlideData(
      artwork: Assets.videos.onboardingCarouselPriest,
      title: l10n.onboardingSlide1Title,
      description: l10n.onboardingSlide1Description,
    ),
    OnboardingCarouselSlideData(
      artwork: Assets.videos.onboardingCarouselBirthTime,
      title: l10n.onboardingSlide4Title,
      description: l10n.onboardingSlide4Description,
    ),
    OnboardingCarouselSlideData(
      artwork: Assets.videos.onboardingCarouselCompatibility,
      title: l10n.onboardingSlide5Title,
      description: l10n.onboardingSlide5Description,
    ),
    OnboardingCarouselSlideData(
      artwork: Assets.videos.onboardingCarouselTiming,
      title: l10n.onboardingSlide6Title,
      description: l10n.onboardingSlide6Description,
    ),
  ];

  void _complete() {
    if (_completed) return;
    _completed = true;
    widget.onComplete();
  }

  Future<void> _onContinue(int slideCount) async {
    if (_isChangingPage || _pageController.position.isScrollingNotifier.value) {
      return;
    }
    if (_currentPage == slideCount - 1) {
      _complete();
      return;
    }
    _isChangingPage = true;
    try {
      if (MediaQuery.disableAnimationsOf(context)) {
        _pageController.jumpToPage(_currentPage + 1);
        await WidgetsBinding.instance.endOfFrame;
      } else {
        await _pageController.nextPage(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOutCubic,
        );
      }
    } finally {
      _isChangingPage = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slides = _slides(l10n);

    return LayoutBuilder(
      builder: (context, constraints) {
        final topInset = math.max(
          MediaQuery.paddingOf(context).top,
          context.h(44),
        );
        final bottomInset = math.max(
          MediaQuery.paddingOf(context).bottom,
          context.h(49),
        );
        return ColoredBox(
          key: OnboardingKey.carouselBackground,
          color: AppColors.onboardingCarouselBackground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              //* Slides Section: Swipe full-width artwork and its localized copy.
              Positioned.fill(
                bottom: bottomInset + context.h(106),
                child: PageView.builder(
                  key: OnboardingKey.carousel,
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) => OnboardingCarouselSlide(
                    slide: slides[index],
                    index: index,
                    active: index == _currentPage,
                    viewportHeight: constraints.maxHeight,
                  ),
                ),
              ),
              //* Skip Section: Keep the exit action fixed above the artwork.
              Positioned(
                top: topInset + context.h(12),
                right: context.w(24),
                child: TextButton(
                  key: OnboardingKey.carouselSkipButton,
                  onPressed: _complete,
                  style: TextButton.styleFrom(
                    foregroundColor: context.appColors.text.onOverlaySecondary,
                    backgroundColor: Colors.transparent,
                    minimumSize: Size.zero,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(12),
                      vertical: context.h(6),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.onboardingSkip,
                    style: context.textTheme.body.text4Medium.copyWith(
                      color: context.appColors.text.onOverlaySecondary,
                    ),
                  ),
                ),
              ),
              //* Continue Section: Keep pagination and the primary action fixed.
              Positioned(
                left: context.w(24),
                right: context.w(24),
                bottom: bottomInset,
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _pageController,
                      builder: (context, child) => OnboardingPageIndicator(
                        key: OnboardingKey.carouselIndicator,
                        pageCount: slides.length,
                        currentPage: _currentPage,
                        page: _pageController.hasClients
                            ? _pageController.page ?? 0
                            : 0,
                        useCarouselDesign: true,
                        dotKeyBuilder: OnboardingKey.carouselIndicatorDot,
                      ),
                    ),
                    SizedBox(height: context.h(24)),
                    AppButton(
                      label: l10n.onboardingContinue,
                      buttonKey: OnboardingKey.carouselContinueButton,
                      size: AppButtonSize.l,
                      onPressed: () => _onContinue(slides.length),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
