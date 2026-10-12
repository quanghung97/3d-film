import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/intro/rectification_intro_screen.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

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

  testWidgets('paragraph 1 renders "Life map" as a distinctly styled run', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final richText = tester.widget<Text>(
      find.byKey(RectificationKey.introParagraph1),
    );
    final span = richText.textSpan! as TextSpan;
    expect(
      span.toPlainText(),
      'An accurate birth time is the ultimate key to unlocking your natal '
      'chart and Life map.',
    );

    final highlight = _spanContaining(span, 'Life map');
    final base = _spanContaining(span, 'unlocking your natal chart');
    expect(highlight, isNotNull);
    expect(base, isNotNull);
    expect(highlight!.style!.color, isNot(base!.style!.color));
  });

  testWidgets('paragraph 2 renders "Rectification" as a distinctly styled '
      'run', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final richText = tester.widget<Text>(
      find.byKey(RectificationKey.introParagraph2),
    );
    final span = richText.textSpan! as TextSpan;
    expect(
      span.toPlainText(),
      'Our AI uses the ancient Rectification method, cross-referencing '
      'major life events to pinpoint the exact moment you were born.',
    );

    final highlight = _spanContaining(span, 'Rectification');
    final base = _spanContaining(span, 'cross-referencing');
    expect(highlight, isNotNull);
    expect(base, isNotNull);
    expect(highlight!.style!.color, isNot(base!.style!.color));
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

/// Depth-first search for the leaf [TextSpan] whose own `text` contains
/// [needle]; the production widget renders the paragraph as a small tree of
/// plain-text leaf spans rather than one flat [Text].
TextSpan? _spanContaining(TextSpan root, String needle) {
  if (root.text?.contains(needle) == true) return root;
  for (final child in root.children ?? const <InlineSpan>[]) {
    if (child is TextSpan) {
      final found = _spanContaining(child, needle);
      if (found != null) return found;
    }
  }
  return null;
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
