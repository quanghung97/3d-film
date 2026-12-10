import 'dart:ui' as ui;

import 'package:astara/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/home_shell/widgets/home_sidebar.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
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

  testWidgets('Sidebar avatar stays square on resize and fills the circle', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(1170, 2532);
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
        email: 'user@celestial.example',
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
                    selected: AppBottomNavDestination.film,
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
    expect(bounds.size, const Size.square(32));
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
        screen: 'sidebar-avatar',
        state: 'after-fallback',
        locale: 'en',
        theme: 'western',
      ),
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
        screen: 'sidebar-avatar',
        state: 'after-account-photo',
        locale: 'en',
        theme: 'western',
      ),
    );

    tester.view.physicalSize = const Size(960, 1704);
    await tester.pumpAndSettle();
    final resized = tester.getSize(avatar);
    expect(resized.width, lessThan(32));
    expect(resized.width, closeTo(resized.height, 0.001));
    expect(tester.takeException(), isNull);
  });
}

void _ignoreSelection(AppBottomNavDestination _) {}
