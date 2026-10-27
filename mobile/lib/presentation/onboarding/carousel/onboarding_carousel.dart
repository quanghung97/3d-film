import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/carousel/widgets/onboarding_carousel_video.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/widgets/onboarding_page_indicator.dart';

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

  List<_CarouselSlideData> _slides(AppLocalizations l10n) => [
    _CarouselSlideData(
      artwork: Assets.videos.onboardingCarouselPriest,
      title: l10n.onboardingSlide1Title,
      description: l10n.onboardingSlide1Description,
    ),
    _CarouselSlideData(
      artwork: Assets.videos.onboardingCarouselDestiny,
      title: l10n.onboardingSlide2Title,
      description: l10n.onboardingSlide2Description,
    ),
    _CarouselSlideData(
      artwork: Assets.videos.onboardingCarouselLetters,
      title: l10n.onboardingSlide3Title,
      description: l10n.onboardingSlide3Description,
    ),
    _CarouselSlideData(
      artwork: Assets.videos.onboardingCarouselBirthTime,
      title: l10n.onboardingSlide4Title,
      description: l10n.onboardingSlide4Description,
    ),
    _CarouselSlideData(
      artwork: Assets.videos.onboardingCarouselCompatibility,
      title: l10n.onboardingSlide5Title,
      description: l10n.onboardingSlide5Description,
    ),
    _CarouselSlideData(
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
        final topInset = math.max(MediaQuery.paddingOf(context).top, 44.0);
        final bottomInset = math.max(
          MediaQuery.paddingOf(context).bottom,
          49.0,
        );
        return ColoredBox(
          key: OnboardingKey.carouselBackground,
          color: AppColors.onboardingCarouselBackground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              //* Slides Section: Swipe full-width artwork and its localized copy.
              Positioned.fill(
                bottom: bottomInset + 106,
                child: PageView.builder(
                  key: OnboardingKey.carousel,
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) => _OnboardingCarouselSlide(
                    slide: slides[index],
                    index: index,
                    active: index == _currentPage,
                    viewportHeight: constraints.maxHeight,
                  ),
                ),
              ),
              //* Skip Section: Keep the exit action fixed above the artwork.
              Positioned(
                top: topInset + 12,
                right: 24,
                child: TextButton(
                  key: OnboardingKey.carouselSkipButton,
                  onPressed: _complete,
                  style: TextButton.styleFrom(
                    foregroundColor: context.appColors.text.onOverlaySecondary,
                    backgroundColor: context.appColors.surface.assistantBubble
                        .withValues(alpha: 0.65),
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
                left: 24,
                right: 24,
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
                    const SizedBox(height: 24),
                    AppButton(
                      label: _currentPage == slides.length - 1
                          ? l10n.onboardingCreateBirthChart
                          : l10n.onboardingContinue,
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

final class _CarouselSlideData {
  const _CarouselSlideData({
    required this.artwork,
    required this.title,
    required this.description,
  });

  final String artwork;
  final String title;
  final String description;
}

final class _OnboardingCarouselSlide extends StatelessWidget {
  const _OnboardingCarouselSlide({
    required this.slide,
    required this.index,
    required this.active,
    required this.viewportHeight,
  });

  final _CarouselSlideData slide;
  final int index;
  final bool active;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final artworkHeight = math.min(
          constraints.maxWidth * 504 / 390,
          viewportHeight * 504 / 844,
        );
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              children: [
                SizedBox(
                  height: artworkHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      OnboardingCarouselVideo(
                        key: OnboardingKey.carouselArtwork(index),
                        videoReadyKey: OnboardingKey.carouselVideoReady(index),
                        asset: slide.artwork,
                        active: active,
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: artworkHeight * 145 / 504,
                        child: DecoratedBox(
                          key: OnboardingKey.carouselArtworkFade(index),
                          decoration: const BoxDecoration(
                            gradient: AppGradients.onboardingArtworkFade,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 27, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        slide.title,
                        key: OnboardingKey.carouselTitle(index),
                        textAlign: TextAlign.center,
                        style: context.textTheme.title.displayRegular.copyWith(
                          color: AppColors.firstGlimpseTitle,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        slide.description,
                        key: OnboardingKey.carouselDescription(index),
                        textAlign: TextAlign.center,
                        style: context.textTheme.body.text3Intrinsic.copyWith(
                          color: context.appColors.text.onOverlaySecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
