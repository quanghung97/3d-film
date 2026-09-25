import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_divider_ornament.dart';

/// The decorative rule between the highlights and analysis cards (Figma
/// `493:12322`), a static, non-interactive SVG asset.
void main() {
  testWidgets('renders the divider ornament asset without exception', (
    tester,
  ) async {
    await _pump(tester);

    final svg = tester.widget<SvgPicture>(
      find.byKey(SynastryKey.readingDividerOrnament),
    );
    expect(
      (svg.bytesLoader as SvgAssetLoader).assetName,
      Assets.images.synastry.iconSynastryDividerOrnament.path,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SynastryReadingDividerOrnament()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
