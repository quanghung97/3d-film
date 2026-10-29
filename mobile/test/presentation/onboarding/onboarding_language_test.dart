import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/language/onboarding_language.dart';
import '../../visual/ui_evidence_capture.dart';

void main() => onboardingLanguageTests();

void onboardingLanguageTests() {
  setUpAll(loadUiEvidenceFonts);
  testWidgets('defaults to system language and persists the confirmed choice', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('vi')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 44, bottom: 34);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = LanguageMemoryStore();
    final bloc = AppLanguageBloc(store);
    addTearDown(bloc.close);
    var completed = false;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: bloc,
            child: RepaintBoundary(
              key: OnboardingKey.captureBoundary,
              child: Scaffold(
                body: OnboardingLanguage(onComplete: () => completed = true),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.languageSelected('vi')), findsOneWidget);
    await tester.runAsync(
      () => precacheImage(
        Assets.images.onboardingLocationBackground.provider(),
        tester.element(find.byKey(OnboardingKey.languageScreen)),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        OnboardingKey.captureBoundary,
        screen: 'onboarding-language',
        state: 'system-vi',
        locale: 'vi',
        theme: 'western',
      ),
    );
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    for (final code in ['en', 'es', 'fr', 'zh', 'ja', 'ko', 'vi']) {
      expect(find.byKey(OnboardingKey.languageOption(code)), findsOneWidget);
    }
    await tester.tap(find.byKey(OnboardingKey.languageOption('fr')));
    await tester.pump();
    expect(store.values, isEmpty);
    await tester.tap(find.byKey(OnboardingKey.languageContinue));
    await tester.pumpAndSettle();
    expect(store.values[AppLanguageBloc.cacheKey], 'fr');
    expect(completed, isTrue);
    expect((bloc.state as AppLanguageReady).languageCode, 'fr');
  });
}

class LanguageMemoryStore implements SecureStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}
