import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/user/i_interpretation_preferences_repository.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/setting_reading_voice_screen.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import '../../../../../support/test_auth_bloc.dart';
import '../../../../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  for (final pro in [false, true]) {
    for (final voice in ReadingVoiceEnum.values) {
      testWidgets('settings $voice requires Pro: $pro', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repository = VoiceRepository();
        final auth = TestAuthBloc(
          user: UserEntity(
            id: 'voice-test',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'en',
            plan: pro ? PaymentPlan.pro : PaymentPlan.free,
            readingVoice: voice == ReadingVoiceEnum.beginnerFriendly
                ? ReadingVoiceEnum.digitalSoulmate
                : ReadingVoiceEnum.beginnerFriendly,
          ),
        );
        addTearDown(auth.close);
        final router = GoRouter(
          navigatorKey: rootNavigatorKey,
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => SettingReadingVoiceScreen(
                createPreferences: () => InterpretationPreferencesBloc(
                  repository,
                  const NoopAnalyticsService(),
                ),
              ),
            ),
            GoRoute(
              path: Routes.paywall,
              builder: (context, _) => Scaffold(
                body: TextButton(
                  key: PaywallKey.planTitle('test'),
                  onPressed: () => context.pop(),
                  child: const Text('Cancel'),
                ),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (_, _) => BlocProvider<AuthBloc>.value(
              value: auth,
              child: MaterialApp.router(
                routerConfig: router,
                theme: AppTheme.western,
                builder: (_, child) => RepaintBoundary(
                  key: NavProfileKey.readingVoiceCapture,
                  child: child,
                ),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (voice == ReadingVoiceEnum.digitalSoulmate) {
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              NavProfileKey.readingVoiceCapture,
              screen: 'settings-reading-voice',
              state: pro ? 'pro-unlocked' : 'free-locked',
              locale: 'en',
              theme: 'western',
            ),
          );
        }
        final option = find.byKey(NavProfileKey.readingVoiceOption(voice.name));
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();
        if (!pro && voice != ReadingVoiceEnum.beginnerFriendly) {
          expect(find.byKey(PaywallKey.planTitle('test')), findsOneWidget);
          expect(repository.saved, isEmpty);
          await tester.tap(find.byKey(PaywallKey.planTitle('test')));
          await tester.pumpAndSettle();
          expect(repository.saved, isEmpty);
          await tester.tap(option);
          await tester.pumpAndSettle();
          router.pop(
            const PaywallResult(
              trigger: PaywallTrigger.ordinary,
              verified: true,
              snapshot: PaymentStateSnapshotEntity(
                entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(repository.saved, isEmpty);
          await tester.tap(option);
          await tester.pumpAndSettle();
          router.pop(
            const PaywallResult(
              trigger: PaywallTrigger.ordinary,
              verified: true,
              snapshot: PaymentStateSnapshotEntity(
                entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(repository.saved, [voice]);
          await tester.pump(const Duration(seconds: 4));
        } else {
          expect(repository.saved, [voice]);
          expect(find.byKey(PaywallKey.planTitle('test')), findsNothing);
          await tester.pump(const Duration(seconds: 4));
        }
      });
    }
  }
}

class VoiceRepository implements IInterpretationPreferencesRepository {
  final saved = <ReadingVoiceEnum>[];
  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum voice) async {
    saved.add(voice);
    return UserEntity(
      id: 'voice-test',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      readingVoice: voice,
    );
  }

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) =>
      throw UnimplementedError();
  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum depth) =>
      throw UnimplementedError();
}
