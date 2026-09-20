import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_astrology_mode.dart'
    as legacy;
import 'package:lifelight/core/theme/app_astrology_mode.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/gen/assets.gen.dart';

void main() {
  test('the lifemap_cta re-export resolves to the canonical enum', () {
    expect(legacy.AppAstrologyMode.western, AppAstrologyMode.western);
    expect(legacy.AppAstrologyMode.vedic, AppAstrologyMode.vedic);
  });

  test('western mode resolves to the shared onboarding starfield', () {
    final assets = AppThemeAssets.forMode(AppAstrologyMode.western);

    expect(
      assets.backgroundImage.path,
      Assets.images.imageOnboardingBackground.path,
    );
  });

  test('vedic mode resolves to the red vedic background', () {
    final assets = AppThemeAssets.forMode(AppAstrologyMode.vedic);

    expect(
      assets.backgroundImage.path,
      Assets.images.imageVedicBackground.path,
    );
  });

  test('the two modes resolve to different backgrounds', () {
    expect(
      AppThemeAssets.forMode(AppAstrologyMode.western).backgroundImage.path,
      isNot(
        AppThemeAssets.forMode(AppAstrologyMode.vedic).backgroundImage.path,
      ),
    );
  });

  test('western mode resolves to the western rectification illustration', () {
    final assets = AppThemeAssets.forMode(AppAstrologyMode.western);

    expect(
      assets.rectificationIntroIllustration.path,
      Assets.images.imageRectificationIntroWestern.path,
    );
  });

  test('vedic mode resolves to the vedic rectification illustration', () {
    final assets = AppThemeAssets.forMode(AppAstrologyMode.vedic);

    expect(
      assets.rectificationIntroIllustration.path,
      Assets.images.imageRectificationIntroVedic.path,
    );
  });

  test('the two modes resolve to different rectification illustrations', () {
    expect(
      AppThemeAssets.forMode(
        AppAstrologyMode.western,
      ).rectificationIntroIllustration.path,
      isNot(
        AppThemeAssets.forMode(
          AppAstrologyMode.vedic,
        ).rectificationIntroIllustration.path,
      ),
    );
  });

  testWidgets('AppTheme.western registers the assets extension', (
    tester,
  ) async {
    expect(AppTheme.western.extension<AppThemeAssets>(), isNotNull);
  });

  testWidgets('AppTheme.vedic registers the assets extension', (tester) async {
    expect(AppTheme.vedic.extension<AppThemeAssets>(), isNotNull);
  });

  testWidgets('is reachable from a widget via context.appThemeAssets', (
    tester,
  ) async {
    late AppThemeAssets resolved;

    await tester.pumpWidget(
      Theme(
        data: AppTheme.western,
        child: Builder(
          builder: (context) {
            resolved = context.appThemeAssets;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(
      resolved.backgroundImage.path,
      Assets.images.imageOnboardingBackground.path,
    );
  });
}
