import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_lifemap_cta_key.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_lifemap_cta.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders the title', (tester) async {
    await tester.pumpWidget(_harness(const AppLifemapCta(title: 'Life map')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppLifemapCtaKey.title)).data,
      'Life map',
    );
    expect(tester.takeException(), isNull);
  });

  for (final mode in AstrologyMode.values) {
    testWidgets('renders $mode without exception', (tester) async {
      await tester.pumpWidget(
        _harness(AppLifemapCta(title: 'Life map', mode: mode)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppLifemapCtaKey.card), findsOneWidget);
      expect(find.byKey(AppLifemapCtaKey.illustration), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('each mode renders its own illustration', (tester) async {
    await tester.pumpWidget(
      _harness(
        // Vedic is the default, but naming it keeps the contrast with the
        // western case below explicit.
        // ignore: avoid_redundant_argument_values
        const AppLifemapCta(title: 'Life map', mode: AstrologyMode.vedic),
      ),
    );
    await tester.pumpAndSettle();
    final vedic = tester
        .widget<Widget>(find.byKey(AppLifemapCtaKey.illustration))
        .toString();

    await tester.pumpWidget(
      _harness(
        const AppLifemapCta(title: 'Life map', mode: AstrologyMode.western),
      ),
    );
    await tester.pumpAndSettle();
    final western = tester
        .widget<Widget>(find.byKey(AppLifemapCtaKey.illustration))
        .toString();

    expect(vedic, isNot(western));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the subtitle only when given', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppLifemapCta(
          title: 'Rectification',
          subtitle: 'Cập nhật giờ sinh',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(AppLifemapCtaKey.subtitle)).data,
      'Cập nhật giờ sinh',
    );

    await tester.pumpWidget(_harness(const AppLifemapCta(title: 'Life map')));
    await tester.pumpAndSettle();
    expect(find.byKey(AppLifemapCtaKey.subtitle), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(AppLifemapCta(title: 'Life map', onTap: () => taps++)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppLifemapCtaKey.card));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dims itself when no onTap is given, so the refusal is visible', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const AppLifemapCta(title: 'Life map')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Opacity>(
            find.ancestor(
              of: find.byKey(AppLifemapCtaKey.card),
              matching: find.byType(Opacity),
            ),
          )
          .opacity,
      lessThan(1),
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);
