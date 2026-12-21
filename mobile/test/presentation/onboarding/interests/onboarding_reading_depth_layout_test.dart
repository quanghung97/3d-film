import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../visual/ui_evidence_capture.dart';

final class _UnusedRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => throw UnimplementedError();
}

void main() {
  setUpAll(() async {
    for (final entry in {
      'Lora': 'assets/fonts/Lora-Variable.ttf',
      'IBM Plex Mono': 'assets/fonts/IBMPlexMono-Regular.ttf',
      'Cormorant Garamond': 'assets/fonts/CormorantGaramond-Variable.ttf',
      'Manjari': 'assets/fonts/Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load(entry.value));
      await loader.load();
    }
  });
  for (final locale in ['en', 'vi']) {
    testWidgets(
      'step seven positions cards and scrolls after resize in $locale',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final bloc = OnboardingBloc(
          _UnusedRepository(),
          const NoopAnalyticsService(),
        );
        addTearDown(bloc.close);
        await tester.pumpWidget(
          ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            autoRebuild: false,
            builder: (_, _) => MaterialApp(
              theme: AppTheme.western,
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: RepaintBoundary(
                  key: OnboardingKey.captureBoundary,
                  child: BlocProvider.value(
                    value: bloc,
                    child: OnboardingReadingDepth(
                      step: 7,
                      totalSteps: 8,
                      selected: ReadingDepthEnum.brief,
                      isPro: false,
                      onBriefSelected: (_) {},
                      onPaidOptionSelected: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        void expectCentered() {
          final viewport = tester.getRect(
            find.byKey(OnboardingKey.readingLengthList),
          );
          final first = tester.getRect(
            find.byKey(OnboardingKey.readingLengthOption('brief')),
          );
          final last = tester.getRect(
            find.byKey(OnboardingKey.readingLengthOption('deep')),
          );
          expect(
            first.top,
            closeTo(
              viewport.top +
                  tester
                      .element(find.byKey(OnboardingKey.readingLengthList))
                      .h(48),
              1,
            ),
          );
          expect(last.bottom, greaterThan(first.bottom));
          expect(first.center.dx, closeTo(viewport.center.dx, 1));
        }

        expectCentered();
        if (locale == 'en') {
          final brief = tester.getRect(
            find.byKey(OnboardingKey.readingLengthOption('brief')),
          );
          final balanced = tester.getRect(
            find.byKey(OnboardingKey.readingLengthOption('balanced')),
          );
          final deep = tester.getRect(
            find.byKey(OnboardingKey.readingLengthOption('deep')),
          );
          expect(brief.height, closeTo(68, 0.7));
          expect(balanced.height, closeTo(66, 0.7));
          expect(deep.height, closeTo(66, 0.7));
          expect(balanced.top - brief.bottom, closeTo(12, 0.5));
          expect(deep.top - balanced.bottom, closeTo(12, 0.5));

          final check = tester.getRect(
            find.byKey(OnboardingKey.readingLengthSelectionIndicator('brief')),
          );
          expect(brief.right - check.right, closeTo(16, 0.5));
          expect(check.center.dy, closeTo(brief.center.dy, 0.5));

          final badgeLabel = find.byKey(
            OnboardingKey.readingLengthProLabel('balanced'),
          );
          expect(badgeLabel, findsOneWidget);
          final label = tester.widget<Text>(badgeLabel);
          expect(label.data, 'PRO');
          expect(
            label.style?.fontFamily,
            tester.element(badgeLabel).textTheme.body.text5Mono.fontFamily,
          );
          expect(
            balanced.right - tester.getRect(badgeLabel).right,
            closeTo(22, 0.5),
          );
        }
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            OnboardingKey.captureBoundary,
            screen: 'onboarding-reading-depth',
            state: 'after-centered',
            locale: locale,
            theme: 'western',
          ),
        );
        tester.view.physicalSize = const Size(800, 1000);
        await tester.pumpAndSettle();
        expectCentered();
        expect(tester.takeException(), isNull);
        tester.view.physicalSize = const Size(320, 480);
        await tester.pumpAndSettle();
        final last = find.byKey(OnboardingKey.readingLengthOption('deep'));
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        final viewport = tester.getRect(
          find.byKey(OnboardingKey.readingLengthList),
        );
        expect(
          tester.getRect(last).bottom,
          lessThanOrEqualTo(viewport.bottom + 1),
        );
        expect(tester.takeException(), isNull);
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            OnboardingKey.captureBoundary,
            screen: 'onboarding-reading-depth',
            state: 'after-short-scrolled',
            locale: locale,
            theme: 'western',
          ),
        );
      },
    );
  }
}
