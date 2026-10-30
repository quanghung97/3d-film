import 'dart:ui' show Tristate;
import 'package:flutter/rendering.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import '../../../visual/ui_evidence_capture.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_gradients.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_length_card.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_voice_card.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

final _captureBoundary = GlobalKey();

void main() {
  for (final language in ['en', 'vi', 'ko', 'fr', 'es']) {
    testWidgets('deep reading copy renders at 200% in $language', (
      tester,
    ) async {
      await tester.runAsync(loadUiEvidenceFonts);
      final locale = Locale(language);
      final l10n = await AppLocalizations.delegate.load(locale);
      final titleKey = OnboardingKey.readingLengthTitle('deep');
      final descriptionKey = OnboardingKey.readingLengthDescription('deep');
      await tester.pumpWidget(
        _harness(
          locale,
          RepaintBoundary(
            key: _captureBoundary,
            child: OnboardingReadingDepthCard(
              cardKey: OnboardingKey.readingLengthOption('deep'),
              lockKey: OnboardingKey.readingLengthLock('deep'),
              titleKey: titleKey,
              descriptionKey: descriptionKey,
              selectionIndicatorKey:
                  OnboardingKey.readingLengthSelectionIndicator('deep'),
              title: ReadingDepthEnum.deep.title(l10n),
              description: ReadingDepthEnum.deep.description(l10n),
              selected: true,
              pro: false,
              locked: false,
              onTap: _noop,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(titleKey)).data,
        ReadingDepthEnum.deep.title(l10n),
      );
      for (final key in [titleKey, descriptionKey]) {
        final paragraph = tester.renderObject<RenderParagraph>(find.byKey(key));
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: '$language must show the complete approved text',
        );
        expect(
          paragraph.size.height,
          greaterThanOrEqualTo(
            paragraph.getMaxIntrinsicHeight(paragraph.size.width),
          ),
        );
      }
      expect(tester.takeException(), isNull);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _captureBoundary,
          screen: 'onboarding-depth-choice',
          state: 'deep-selected-text200',
          locale: language,
          theme: 'western',
        ),
      );
      // Keep the same card mounted while viewport metrics change.
      for (final size in const [
        Size(390, 844),
        Size(700, 320),
        Size(768, 1024),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        for (final key in [titleKey, descriptionKey]) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.byKey(key),
          );
          expect(paragraph.didExceedMaxLines, isFalse);
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(320, 700);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  for (final locale in const [Locale('en'), Locale('vi')]) {
    testWidgets(
      'voice card uses semantic tokens and selected semantics at 200% in ${locale.languageCode}',
      (tester) async {
        final titleKey = OnboardingKey.readingVoiceTitle('test');
        final descriptionKey = OnboardingKey.readingVoiceDescription('test');
        final indicatorKey = OnboardingKey.readingVoiceSelectionIndicator(
          'test',
        );
        final optionKey = OnboardingKey.readingVoiceOption('test');

        await tester.pumpWidget(
          _harness(
            locale,
            OnboardingReadingVoiceCard(
              key: optionKey,
              titleKey: titleKey,
              descriptionKey: descriptionKey,
              selectionIndicatorKey: indicatorKey,
              title: _title(locale),
              description: _description(locale),
              selected: true,
              onTap: _noop,
            ),
          ),
        );

        final context = tester.element(find.byKey(titleKey));
        expect(
          tester.widget<Text>(find.byKey(titleKey)).style,
          AppTypography.of(context).body.text3Intrinsic.semibold.copyWith(
            color: context.appColors.text.onPrimary,
          ),
        );
        expect(
          tester.widget<Text>(find.byKey(descriptionKey)).style,
          AppTypography.of(
            context,
          ).body.text4Intrinsic.copyWith(color: context.appColors.text.muted),
        );
        expect(_gradient(tester, indicatorKey), AppGradients.primaryBorder);
        expect(
          tester.getSemantics(find.byKey(optionKey)).flagsCollection.isSelected,
          Tristate.isTrue,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'depth card uses semantic tokens and hides selected accent when unselected in ${locale.languageCode}',
      (tester) async {
        final titleKey = OnboardingKey.readingLengthTitle('test');
        final descriptionKey = OnboardingKey.readingLengthDescription('test');
        final indicatorKey = OnboardingKey.readingLengthSelectionIndicator(
          'test',
        );
        final optionKey = OnboardingKey.readingLengthOption('test');

        await tester.pumpWidget(
          _harness(
            locale,
            OnboardingReadingDepthCard(
              cardKey: optionKey,
              lockKey: OnboardingKey.readingLengthLock('test'),
              titleKey: titleKey,
              descriptionKey: descriptionKey,
              selectionIndicatorKey: indicatorKey,
              title: _title(locale),
              description: _description(locale),
              selected: false,
              pro: false,
              locked: false,
              onTap: _noop,
            ),
          ),
        );

        final context = tester.element(find.byKey(titleKey));
        expect(
          tester.widget<Text>(find.byKey(titleKey)).style,
          AppTypography.of(context).body.text3Intrinsic.semibold.copyWith(
            color: context.appColors.text.onOverlaySecondary,
          ),
        );
        expect(
          tester.widget<Text>(find.byKey(descriptionKey)).style,
          AppTypography.of(context).body.text4Intrinsic.copyWith(
            color: context.appColors.text.onOverlaySecondary,
          ),
        );
        expect(find.byKey(indicatorKey), findsNothing);
        expect(
          tester.getSemantics(find.byKey(optionKey)).flagsCollection.isSelected,
          Tristate.isFalse,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Widget _harness(Locale locale, Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme:
        const bool.fromEnvironment('CAPTURE_UI_EVIDENCE') &&
            const String.fromEnvironment('UI_EVIDENCE_FALLBACK_FONT').isNotEmpty
        ? AppTheme.western.copyWith(
            textTheme: AppTheme.western.textTheme.apply(
              fontFamilyFallback: const ['UiEvidenceFallback'],
            ),
          )
        : AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: const TextScaler.linear(2)),
      child: child!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: child,
          ),
        ),
      ),
    ),
  ),
);

LinearGradient? _gradient(WidgetTester tester, Key key) =>
    (tester.widget<Container>(find.byKey(key)).decoration! as BoxDecoration)
            .gradient
        as LinearGradient?;

String _title(Locale locale) =>
    locale.languageCode == 'vi' ? 'Người hướng dẫn thực tế' : 'Practical Coach';

String _description(Locale locale) => locale.languageCode == 'vi'
    ? 'Hướng đến hành động & thẳng thắn'
    : 'Action-oriented & direct';

void _noop() {}
