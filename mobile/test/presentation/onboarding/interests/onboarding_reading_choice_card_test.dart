import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/interests/widgets/onboarding_reading_length_card.dart';
import 'package:lifelight/presentation/onboarding/interests/widgets/onboarding_reading_voice_card.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

void main() {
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
    theme: AppTheme.western,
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
      body: Center(child: SizedBox(width: 288, child: child)),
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
