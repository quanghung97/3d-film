import 'dart:ui' as ui;

import 'package:astara/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/home_shell/widgets/home_sidebar.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/shared/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/test_auth_bloc.dart';
import '../../../../visual/ui_evidence_capture.dart';

const _photoUrl = 'https://example.test/account-avatar.png';
const _fallbackAsset = 'assets/images/home_sidebar_avatar.png';

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('Delete Account is the last item before the logout divider', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final auth = TestAuthBloc();
    addTearDown(auth.close);
    final previousVersion = AppUtils.appVersion;
    AppUtils.appVersion = '2.3.4.56';
    addTearDown(() => AppUtils.appVersion = previousVersion);
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: auth,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          autoRebuild: false,
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: RepaintBoundary(
                key: HomeKey.upcomingEvidenceBoundary,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: HomeSidebar(
                    selected: AppBottomNavDestination.home,
                    onSelected: _ignoreSelection,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final profile = find.byKey(HomeKey.sidebarDestination('profile'));
    final delete = find.byKey(HomeKey.sidebarDeleteAccount);
    final divider = find.byKey(HomeKey.sidebarAccountDivider);
    final logout = find.byKey(HomeKey.sidebarLogout);
    expect(delete.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(profile).dy,
      lessThan(tester.getTopLeft(delete).dy),
    );
    expect(tester.getBottomLeft(delete).dy, tester.getTopLeft(divider).dy);
    expect(tester.getBottomLeft(divider).dy, tester.getTopLeft(logout).dy);
    final version = find.byKey(HomeKey.sidebarVersion);
    expect(version, findsOneWidget);
    final versionText = tester.widget<Text>(version);
    expect(versionText.data, 'v2.3.4.56');
    expect(versionText.style!.fontSize, 10);
    expect(versionText.style!.color!.a, lessThan(1));
    expect(tester.getTopLeft(version).dy, tester.getBottomLeft(logout).dy);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'sidebar-version',
        state: 'after-footer',
        locale: 'vi',
        theme: 'western',
      ),
    );

    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.byKey(NavProfileKey.deleteAccountDialog), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(NavProfileKey.deleteAccountDescription))
          .data,
      contains('30 ngày'),
    );
    await tester.tap(find.byKey(NavProfileKey.deleteAccountCancel));
    await tester.pumpAndSettle();
    expect(find.byKey(NavProfileKey.deleteAccountDialog), findsNothing);
    expect(auth.dispatchedEvents.whereType<AuthDeleteAccount>(), isEmpty);

    tester.view.physicalSize = const Size(320, 450);
    await tester.pumpAndSettle();
    await tester.ensureVisible(logout);
    await tester.pumpAndSettle();
    expect(delete.hitTestable(), findsOneWidget);
    expect(tester.getBottomLeft(delete).dy, tester.getTopLeft(divider).dy);
    await tester.ensureVisible(version);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(version).style!.fontSize, lessThan(10));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sidebar account header follows Figma and adapts on resize', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);

    const photo = NetworkImage(_photoUrl);
    final recorder = ui.PictureRecorder();
    Canvas(
      recorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 80, 40), Paint()..color = Colors.blue);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(80, 40);
    picture.dispose();
    PaintingBinding.instance.imageCache.putIfAbsent(
      photo,
      () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: image))),
    );
    addTearDown(() => PaintingBinding.instance.imageCache.evict(photo));

    final auth = TestAuthBloc(
      user: const UserEntity(
        id: 'sidebar-avatar',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
        email: 'user@celestial.com',
        plan: PaymentPlan.pro,
      ),
    );
    addTearDown(auth.close);
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: auth,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          autoRebuild: false,
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              backgroundColor: Colors.black,
              body: RepaintBoundary(
                key: HomeKey.upcomingEvidenceBoundary,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: HomeSidebar(
                    selected: AppBottomNavDestination.profile,
                    onSelected: _ignoreSelection,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final avatar = find.byKey(HomeKey.sidebarAvatar);
    final bounds = tester.getRect(avatar);
    expect(bounds.width, closeTo(32, 0.001));
    expect(bounds.height, closeTo(32, 0.001));
    final drawer = tester.getRect(find.byKey(HomeKey.sidebar));
    expect(bounds.center.dx, closeTo(drawer.center.dx, 0.001));
    final fallback = tester.widget<CircleAvatar>(avatar);
    expect(fallback.backgroundImage, const AssetImage(_fallbackAsset));
    expect(fallback.foregroundImage, isNull);
    await tester.runAsync(() async {
      await precacheImage(fallback.backgroundImage!, tester.element(avatar));
      await precacheImage(
        const AssetImage('assets/images/film_sidebar_brand.webp'),
        tester.element(avatar),
      );
    });
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'sidebar-profile-header',
        state: 'after-fallback',
        locale: 'en',
        theme: 'western',
      ),
    );

    expect(bounds.top - drawer.top, closeTo(113.33, 0.5));
    final email = find.byKey(HomeKey.sidebarAccountEmail);
    final plan = find.byKey(HomeKey.sidebarAccountPlan);
    expect(tester.widget<Text>(email).data, 'user@celestial.com');
    expect(tester.widget<Text>(email).style?.fontSize, 16);
    expect(tester.widget<Text>(plan).data, 'PRO (Active)');
    expect(tester.getTopLeft(email).dy - bounds.bottom, closeTo(8, 0.1));
    expect(
      tester.getTopLeft(plan).dy - tester.getBottomLeft(email).dy,
      closeTo(4, 0.1),
    );
    expect(
      tester.getTopLeft(find.byKey(HomeKey.sidebarDestination('home'))).dy -
          tester.getBottomLeft(plan).dy,
      closeTo(32, 0.1),
    );

    auth.emit(
      AuthState.authenticated(auth.state.user!.copyWith(avatarUrl: _photoUrl)),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<CircleAvatar>(avatar).foregroundImage, photo);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'sidebar-profile-header',
        state: 'after-account-photo',
        locale: 'en',
        theme: 'western',
      ),
    );

    tester.view
      ..physicalSize = const Size(640, 1120)
      ..padding = const FakeViewPadding(top: 92);
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    final resized = tester.getSize(avatar);
    expect(resized.width, lessThan(32));
    expect(resized.width, closeTo(resized.height, 0.001));
    expect(tester.getTopLeft(avatar).dy, greaterThan(46));
    expect(email.hitTestable(), findsOneWidget);
    expect(plan.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'sidebar-profile-header',
        state: 'after-large-text',
        locale: 'en',
        theme: 'western',
      ),
    );
  });
}

void _ignoreSelection(AppBottomNavDestination _) {}
