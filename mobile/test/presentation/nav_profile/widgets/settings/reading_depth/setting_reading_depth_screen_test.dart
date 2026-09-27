import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/setting_reading_depth_screen.dart';

import '../../../../../support/test_auth_bloc.dart';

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

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'seeds the initial selection from the user readingLength and syncs '
    'AuthBloc after a successful submit',
    (tester) async {
      final repository = _FakeInterpretationPreferencesRepository();
      sl.registerFactory<InterpretationPreferencesBloc>(
        () => InterpretationPreferencesBloc(
          repository,
          const NoopAnalyticsService(),
        ),
      );

      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
        readingLength: ReadingDepthEnum.balanced,
      );
      final authBloc = TestAuthBloc(user: user);
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            navigatorKey: rootNavigatorKey,
            theme: AppTheme.western,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<AuthBloc>.value(
              value: authBloc,
              child: const SettingReadingDepthScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The user's actual preference (balanced) must be selected on entry,
      // not the bloc's own default.
      final balancedCard = tester.widget<Semantics>(
        find
            .ancestor(
              of: find.byKey(
                SettingReadingDepthKey.readingDepthOption('balanced'),
              ),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(balancedCard.properties.selected, isTrue);

      await tester.tap(
        find.byKey(SettingReadingDepthKey.readingDepthOption('brief')),
      );
      await tester.pumpAndSettle();
      // Flush the toast's auto-dismiss timer so it does not leak past the
      // test's widget tree teardown.
      await tester.pump(const Duration(seconds: 4));

      expect(repository.updateReadingDepthCallCount, 1);
      expect(repository.lastReadingDepth, ReadingDepthEnum.brief);
      expect(
        authBloc.dispatchedEvents.whereType<AuthUserUpdated>().length,
        1,
        reason: 'a successful submit must push the new user into AuthBloc',
      );
      expect(authBloc.state.user?.readingLength, ReadingDepthEnum.brief);
    },
  );

  testWidgets('a Pro user can persist a paid reading depth directly', (
    tester,
  ) async {
    final repository = _FakeInterpretationPreferencesRepository();
    sl.registerFactory<InterpretationPreferencesBloc>(
      () => InterpretationPreferencesBloc(
        repository,
        const NoopAnalyticsService(),
      ),
    );

    const user = UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      readingLength: ReadingDepthEnum.brief,
      plan: PaymentPlan.pro,
    );
    final authBloc = TestAuthBloc(user: user);
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          navigatorKey: rootNavigatorKey,
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const SettingReadingDepthScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(SettingReadingDepthKey.readingDepthOption('deep')),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));

    expect(repository.updateReadingDepthCallCount, 1);
    expect(repository.lastReadingDepth, ReadingDepthEnum.deep);
  });
}

final class _FakeInterpretationPreferencesRepository
    implements IInterpretationPreferencesRepository {
  int updateReadingDepthCallCount = 0;
  ReadingDepthEnum? lastReadingDepth;

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) =>
      throw UnimplementedError();

  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice) =>
      throw UnimplementedError();

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth) async {
    updateReadingDepthCallCount++;
    lastReadingDepth = readingDepth;
    return UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      readingLength: readingDepth,
    );
  }
}
