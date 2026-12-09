import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/keys/app_button_key.dart';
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
    var completions = 0;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => BlocBuilder<AppLanguageBloc, AppLanguageState>(
          bloc: bloc,
          buildWhen: (previous, current) => current is AppLanguageReady,
          builder: (_, state) => MaterialApp(
            locale: state is AppLanguageReady
                ? Locale(state.languageCode)
                : null,
            theme:
                const String.fromEnvironment(
                  'UI_EVIDENCE_FALLBACK_FONT',
                ).isEmpty
                ? AppTheme.western
                : AppTheme.western.copyWith(
                    textTheme: AppTheme.western.textTheme.apply(
                      fontFamilyFallback: const ['UiEvidenceFallback'],
                    ),
                  ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider.value(
              value: bloc,
              child: RepaintBoundary(
                key: OnboardingKey.captureBoundary,
                child: Scaffold(
                  body: OnboardingLanguage(onComplete: () => completions++),
                ),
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
    expect(
      tester.getSize(find.byKey(OnboardingKey.languageOption('en'))).height,
      closeTo(52, 1),
    );
    final optionRects = {
      for (final code in ['en', 'es', 'fr', 'zh', 'ja', 'ko', 'vi'])
        code: tester.getRect(find.byKey(OnboardingKey.languageOption(code))),
    };
    final optionStyles = {
      for (final code in optionRects.keys)
        code: Theme.of(
          tester.element(find.byKey(OnboardingKey.languageOption(code))),
        ).textTheme,
    };
    final buttonRect = tester.getRect(
      find.byKey(OnboardingKey.languageContinue),
    );
    for (final code in ['ko', 'ja', 'ko', 'ja', 'en', 'es', 'zh', 'vi', 'fr']) {
      await tester.tap(find.byKey(OnboardingKey.languageOption(code)));
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          tester.getRect(find.byKey(OnboardingKey.languageContinue)),
          buttonRect,
        );
        expect(tester.takeException(), isNull);
        if ((code == 'ko' || code == 'ja') && (frame == 0 || frame == 3)) {
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              OnboardingKey.captureBoundary,
              screen: 'onboarding-language',
              state: 'preview-$code-frame-$frame-stable-options',
              locale: code,
              theme: 'western',
            ),
          );
        }
        for (final option in optionRects.keys) {
          expect(
            tester.getRect(find.byKey(OnboardingKey.languageOption(option))),
            optionRects[option],
            reason: '$option must not jump on $code frame $frame',
          );
        }
      }
      await tester.pumpAndSettle();
      for (final option in optionRects.keys) {
        expect(
          tester.getRect(find.byKey(OnboardingKey.languageOption(option))).size,
          optionRects[option]!.size,
          reason: '$option geometry must remain stable while previewing $code',
        );
        expect(
          Theme.of(
            tester.element(find.byKey(OnboardingKey.languageOption(option))),
          ).textTheme,
          optionStyles[option],
          reason:
              '$option text metrics must remain stable while previewing $code',
        );
      }
      final preview = await AppLocalizations.delegate.load(Locale(code));
      expect(
        tester.widget<Text>(find.byKey(OnboardingKey.languageTitle)).data,
        preview.onboardingChooseLanguage,
      );
      expect(
        tester.widget<Text>(find.byKey(AppButtonKey.label)).data,
        preview.onboardingContinue,
      );
      expect(find.byKey(OnboardingKey.languageSelected(code)), findsOneWidget);
      expect(
        Localizations.localeOf(
          tester.element(find.byKey(OnboardingKey.captureBoundary)),
        ).languageCode,
        'vi',
      );
      expect(bloc.state, isA<AppLanguageInitial>());
      expect(
        tester.binding.platformDispatcher.locales.first.languageCode,
        'vi',
      );
      expect(store.values, isEmpty);
      expect(completions, 0);
      if (code == 'zh') {
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            OnboardingKey.captureBoundary,
            screen: 'onboarding-language',
            state: 'preview-zh-stable-options-global-vi',
            locale: 'zh',
            theme: 'western',
          ),
        );
      }
    }
    final french = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.languageTitle)).data,
      french.onboardingChooseLanguage,
    );
    expect(
      Localizations.localeOf(
        tester.element(find.byKey(OnboardingKey.captureBoundary)),
      ).languageCode,
      'vi',
    );
    expect(bloc.state, isA<AppLanguageInitial>());
    expect(completions, 0);
    expect(store.values, isEmpty);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        OnboardingKey.captureBoundary,
        screen: 'onboarding-language',
        state: 'preview-fr-global-vi',
        locale: 'fr',
        theme: 'western',
      ),
    );
    for (final size in [
      const Size(320, 568),
      const Size(844, 390),
      const Size(768, 1024),
    ]) {
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      final stableRects = {
        for (final code in optionRects.keys)
          code: tester.getRect(find.byKey(OnboardingKey.languageOption(code))),
      };
      for (final language in ['ko', 'ja', 'ko', 'ja']) {
        tester
            .widget<InkWell>(find.byKey(OnboardingKey.languageOption(language)))
            .onTap!();
        for (var frame = 0; frame < 4; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          for (final code in stableRects.keys) {
            expect(
              tester.getRect(find.byKey(OnboardingKey.languageOption(code))),
              stableRects[code],
            );
          }
          expect(tester.takeException(), isNull);
        }
      }
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.languageOption('fr')));
    await tester.pumpAndSettle();
    store.pendingWrite = Completer<void>();
    await tester.tap(find.byKey(OnboardingKey.languageContinue));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.languageContinue));
    await tester.tap(find.byKey(OnboardingKey.languageOption('en')));
    await tester.pumpAndSettle();
    expect(store.writes, 1);
    expect(store.values, isEmpty);
    expect(completions, 0);
    expect(find.byKey(OnboardingKey.languageSelected('fr')), findsOneWidget);
    expect(bloc.state, isA<AppLanguageInitial>());
    store.pendingWrite!.complete();
    await tester.pumpAndSettle();
    expect(store.values[AppLanguageBloc.cacheKey], 'fr');
    expect(completions, 1);
    expect((bloc.state as AppLanguageReady).languageCode, 'fr');
    expect(
      Localizations.localeOf(
        tester.element(find.byKey(OnboardingKey.captureBoundary)),
      ).languageCode,
      'fr',
    );
    expect(tester.binding.platformDispatcher.locales.first.languageCode, 'vi');
  });
}

class LanguageMemoryStore implements SecureStore {
  final values = <String, String>{};
  Completer<void>? pendingWrite;
  int writes = 0;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    writes++;
    await pendingWrite?.future;
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}
