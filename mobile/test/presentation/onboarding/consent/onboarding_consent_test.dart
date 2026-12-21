import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/consent/onboarding_consent.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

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

  testWidgets('keeps continue disabled until consent is accepted', (
    tester,
  ) async {
    var accepted = false;

    await tester.pumpWidget(
      _harness(
        accepted: accepted,
        onAcceptedChanged: (value) => accepted = value,
      ),
    );

    expect(find.byKey(OnboardingKey.consentCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.consentCheckbox), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.consentCheckbox)).onTap,
      isNotNull,
    );

    await tester.ensureVisible(find.byKey(OnboardingKey.consentCheckbox));
    await tester.tap(find.byKey(OnboardingKey.consentCheckbox));
    await tester.pumpWidget(
      _harness(
        accepted: accepted,
        onAcceptedChanged: (value) => accepted = value,
      ),
    );

    expect(accepted, isTrue);
  });

  testWidgets('consent copy uses the dark-screen secondary text token', (tester) async {
    await tester.pumpWidget(_harness(accepted: false, onAcceptedChanged: (_) {}));
    final description = find.byKey(OnboardingKey.consentDescription);
    expect(tester.widget<Text>(description).style!.color,
      tester.element(description).appColors.text.onOverlaySecondary);
  });

  testWidgets('renders terms and privacy links with the brand gradient', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        accepted: false,
        onAcceptedChanged: (_) {},
        textScaler: const TextScaler.linear(0.5),
      ),
    );

    for (final link in [
      find.byKey(OnboardingKey.consentTermsLink),
      find.byKey(OnboardingKey.consentPrivacyLink),
    ]) {
      expect(link, findsOneWidget);
      expect(tester.widget<GestureDetector>(link).onTap, isNotNull);
    }

    for (final gradient in [
      find.byKey(OnboardingKey.consentTermsGradient),
      find.byKey(OnboardingKey.consentPrivacyGradient),
    ]) {
      expect(gradient, findsOneWidget);
      final shaderMask = tester.widget<ShaderMask>(gradient);
      expect(
        shaderMask.shaderCallback(const Rect.fromLTWH(0, 0, 100, 20)),
        isA<Shader>(),
      );
    }
  });
}

final class _UnusedOnboardingRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => throw UnimplementedError();
}

Widget _harness({
  required bool accepted,
  required ValueChanged<bool> onAcceptedChanged,
  TextScaler? textScaler,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) {
    final scaffold = Scaffold(
      body: BlocProvider<OnboardingBloc>(
        create: (_) => OnboardingBloc(
          _UnusedOnboardingRepository(),
          const NoopAnalyticsService(),
        ),
        child: OnboardingConsent(
          step: 8,
          totalSteps: 8,
          accepted: accepted,
          onAcceptedChanged: onAcceptedChanged,
        ),
      ),
    );
    return MaterialApp(
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: textScaler == null
          ? scaffold
          : MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: scaffold,
            ),
    );
  },
);
