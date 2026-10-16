import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'renders the background resolved from context.appThemeAssets rather than '
    'a hardcoded asset',
    (tester) async {
      const backgroundKey = ValueKey('app_scaffold.background');

      await tester.pumpWidget(
        _harness(
          const AppScaffold(
            title: 'Title',
            body: SizedBox.shrink(),
            backgroundKey: backgroundKey,
          ),
          // Override with a different real asset so the test can prove the
          // rendered image came from the theme extension, not a hardcoded
          // reference to Assets.images.transitOrbit.backgroundMoon.
          themeAssets: AppThemeAssets(
            mode: AstrologyMode.western,
            backgroundImage: Assets.images.imageWelcomeBackground,
            rectificationIntroIllustration:
                Assets.images.imageRectificationIntroWestern,
          ),
        ),
      );

      final image = tester.widget<Image>(find.byKey(backgroundKey));
      expect(
        (image.image as AssetImage).assetName,
        Assets.images.imageWelcomeBackground.path,
      );
    },
  );

  testWidgets('allows a screen sky and restores the default when omitted', (
    tester,
  ) async {
    const sky = ValueKey('app_scaffold.customSky');
    final assets = AppThemeAssets.forMode(AstrologyMode.western);
    await tester.pumpWidget(
      _harness(
        const AppScaffold(
          title: 'Title',
          body: SizedBox.shrink(),
          background: ColoredBox(key: sky, color: Colors.black),
        ),
        themeAssets: assets,
      ),
    );
    expect(
      tester.getSize(find.byKey(sky)),
      tester.view.physicalSize / tester.view.devicePixelRatio,
    );
    await tester.pumpWidget(
      _harness(
        const AppScaffold(title: 'Title', body: SizedBox.shrink()),
        themeAssets: assets,
      ),
    );
    expect(find.byKey(sky), findsNothing);
    expect(find.byKey(AppBarWrapperKey.backButton), findsOneWidget);
  });

  testWidgets('forwards trailing to the app bar', (tester) async {
    const trailingKey = ValueKey('app_scaffold.trailingProbe');

    await tester.pumpWidget(
      _harness(
        const AppScaffold(
          title: 'Title',
          body: SizedBox.shrink(),
          trailing: SizedBox.shrink(key: trailingKey),
        ),
        themeAssets: AppThemeAssets(
          mode: AstrologyMode.western,
          backgroundImage: Assets.images.imageWelcomeBackground,
          rectificationIntroIllustration:
              Assets.images.imageRectificationIntroWestern,
        ),
      ),
    );

    expect(find.byKey(trailingKey), findsOneWidget);
  });

  testWidgets('applies titleTextStyle when given, else the default', (
    tester,
  ) async {
    final themeAssets = AppThemeAssets(
      mode: AstrologyMode.western,
      backgroundImage: Assets.images.imageWelcomeBackground,
      rectificationIntroIllustration:
          Assets.images.imageRectificationIntroWestern,
    );

    await tester.pumpWidget(
      _harness(
        const AppScaffold(title: 'Title', body: SizedBox.shrink()),
        themeAssets: themeAssets,
      ),
    );
    final defaultSize = tester
        .widget<Text>(find.byKey(AppBarWrapperKey.title))
        .style
        ?.fontSize;

    await tester.pumpWidget(
      _harness(
        const AppScaffold(
          title: 'Title',
          body: SizedBox.shrink(),
          titleTextStyle: TextStyle(fontSize: 16),
        ),
        themeAssets: themeAssets,
      ),
    );
    final overriddenSize = tester
        .widget<Text>(find.byKey(AppBarWrapperKey.title))
        .style
        ?.fontSize;

    expect(overriddenSize, 16);
    expect(overriddenSize, isNot(defaultSize));
  });
}

Widget _harness(Widget child, {required AppThemeAssets themeAssets}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western.copyWith(
          extensions: [
            ...AppTheme.western.extensions.values.where(
              (extension) => extension is! AppThemeAssets,
            ),
            themeAssets,
          ],
        ),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
