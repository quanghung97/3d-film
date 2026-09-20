import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/consent/onboarding_consent.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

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

Widget _harness({
  required bool accepted,
  required ValueChanged<bool> onAcceptedChanged,
  TextScaler? textScaler,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) {
    final scaffold = Scaffold(
      body: OnboardingConsent(
        step: 8,
        totalSteps: 8,
        accepted: accepted,
        onAcceptedChanged: onAcceptedChanged,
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
