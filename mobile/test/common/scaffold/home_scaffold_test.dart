import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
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
      const backgroundKey = ValueKey('home_scaffold.background');
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _harness(
          HomeScaffold(
            selectedIndex: 0,
            onNavigationTap: (_) {},
            backgroundKey: backgroundKey,
            body: const SizedBox.shrink(),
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
