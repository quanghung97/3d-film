import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/rectification/intro/rectification_intro_screen.dart';
import 'package:astara/presentation/rectification/keys/rectification_key.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('renders every intro section', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.introScreen), findsOneWidget);
    expect(find.byKey(RectificationKey.introIllustration), findsOneWidget);
    expect(find.byKey(RectificationKey.introParagraph1), findsOneWidget);
    expect(find.byKey(RectificationKey.introParagraph2), findsOneWidget);
    expect(find.byKey(RectificationKey.introPromoBox), findsOneWidget);
    expect(find.byKey(RectificationKey.introStartButton), findsOneWidget);
    expect(find.text('Birth Time Rectification'), findsOneWidget);
  });

  testWidgets('Start uses the same 32dp screen inset as the swap CTA', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    for (final width in [320.0, 390.0, 430.0]) {
      tester.view.physicalSize = Size(width, 844);
      await tester.pumpAndSettle();
      final button = tester.getRect(
        find.byKey(RectificationKey.introStartButton),
      );
      expect(button.left, closeTo(32.r, 0.01));
      expect(button.width, closeTo(width - 64.r, 0.01));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('introduces birth time accuracy and explains the estimate', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final first = tester.widget<Text>(
      find.byKey(RectificationKey.introParagraph1),
    );
    final second = tester.widget<Text>(
      find.byKey(RectificationKey.introParagraph2),
    );
    expect(
      first.textSpan!.toPlainText(),
      'An accurate birth time helps improve the precision of your birth chart and Life Map.',
    );
    expect(
      second.textSpan!.toPlainText(),
      'Our AI compares important past life events to estimate the birth time that best fits the available information.',
    );
  });

  testWidgets('promo box renders the first-session-free copy', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.introPromoBox), findsOneWidget);
    expect(
      find.text('Your first rectification is completely free.'),
      findsOneWidget,
    );
  });

  testWidgets('Start pushes the screening route', (tester) async {
    await tester.pumpWidget(_routerHarness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.introStartButton));
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.introScreen), findsNothing);
    expect(find.text('screening'), findsOneWidget);
  });

  testWidgets('the illustration differs between western and vedic themes', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(theme: AppTheme.western));
    await tester.pumpAndSettle();
    final westernImage = tester.widget<Image>(
      find.byKey(RectificationKey.introIllustration),
    );

    await tester.pumpWidget(_harness(theme: AppTheme.vedic));
    await tester.pumpAndSettle();
    final vedicImage = tester.widget<Image>(
      find.byKey(RectificationKey.introIllustration),
    );

    expect(
      (westernImage.image as AssetImage).assetName,
      Assets.images.imageRectificationIntroWestern.path,
    );
    expect(
      (vedicImage.image as AssetImage).assetName,
      Assets.images.imageRectificationIntroVedic.path,
    );
    expect(
      (westernImage.image as AssetImage).assetName,
      isNot((vedicImage.image as AssetImage).assetName),
    );
  });
}

Widget _harness({ThemeData? theme}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: theme ?? AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const RectificationIntroScreen(),
  ),
);

/// A minimal `GoRouter` proving the Start button's real navigation, without
/// depending on the full app router's DI/auth wiring.
Widget _routerHarness() => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: GoRouter(
      initialLocation: Routes.rectification,
      routes: [
        GoRoute(
          path: Routes.rectification,
          builder: (context, state) => const RectificationIntroScreen(),
        ),
        GoRoute(
          path: Routes.rectificationScreening,
          builder: (context, state) => const Text('screening'),
        ),
      ],
    ),
  ),
);
