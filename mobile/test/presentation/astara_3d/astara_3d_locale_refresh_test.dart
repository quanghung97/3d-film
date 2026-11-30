import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen.dart';
import 'package:astara/presentation/astara_3d/audio/astara_3d_audio_controller.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

import '../../support/fake_lifemap_chart_repository.dart';

void main() {
  testWidgets(
    'language-only auth updates refetch the chart and preserve film progress',
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final user = UserEntity.empty().copyWith(
        id: 'locale-refresh-user',
        language: 'en',
      );
      final auth = _MutableAuthBloc(user);
      addTearDown(auth.close);
      final locale = ValueNotifier(const Locale('en'));
      addTearDown(locale.dispose);
      final repository = FakeLifeMapChartRepository(
        chart: const WesternPartnerChartResult(),
      );
      final audio = _RecordingAudioController();
      final frames = <({Astara3dTimeline timeline, int position})>[];

      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => ValueListenableBuilder<Locale>(
            valueListenable: locale,
            builder: (context, activeLocale, _) => MaterialApp(
              theme: AppTheme.western,
              locale: activeLocale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: BlocProvider<AuthBloc>.value(
                value: auth,
                child: Astara3dScreen(
                  isActive: true,
                  isFullscreen: true,
                  createChartBloc: () => LifeMapChartBloc(repository),
                  createAudioController: () => audio,
                  sceneBuilder:
                      (
                        context, {
                        required isActive,
                        required isExploring,
                        required chart,
                        required timeline,
                        required positionMilliseconds,
                        required selectedTargetId,
                        required onSelection,
                        required onError,
                      }) {
                        frames.add((
                          timeline: timeline,
                          position: positionMilliseconds,
                        ));
                        return const SizedBox.expand();
                      },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.loadCallCount, 1);
      expect(frames, isNotEmpty);

      await tester.tap(find.byKey(Astara3dKey.filmMode));
      await tester.pump();
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final beforeFrame = frames.last;
      final beforeCue = _cueAt(beforeFrame.timeline, beforeFrame.position);
      expect(beforeCue.id, 'opening-galaxy');
      final beforeProgress =
          (beforeFrame.position - beforeCue.startMilliseconds) /
          beforeCue.durationMilliseconds;
      final pausesBeforeLanguageChange = audio.pauseCallCount;

      locale.value = const Locale('fr');
      auth.updateUser(user.copyWith(language: 'fr'));
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump();
      }

      expect(repository.loadCallCount, 2);
      expect(audio.pauseCallCount, pausesBeforeLanguageChange);
      final afterFrame = frames.last;
      final afterCue = _cueAt(afterFrame.timeline, afterFrame.position);
      expect(afterCue.id, beforeCue.id);
      expect(afterCue.caption, 'La Voie lactée s’ouvre sur ton ciel.');
      final translatedPosition =
          afterCue.startMilliseconds +
          (afterCue.durationMilliseconds * beforeProgress).round();
      expect(
        afterFrame.position,
        inInclusiveRange(translatedPosition, translatedPosition + 1500),
        reason: 'Playback may advance while the locale and chart reload.',
      );
    },
  );
}

Astara3dTimelineCue _cueAt(Astara3dTimeline timeline, int position) {
  for (final cue in timeline.cues) {
    if (position >= cue.startMilliseconds &&
        position < cue.startMilliseconds + cue.durationMilliseconds) {
      return cue;
    }
  }
  return timeline.cues.last;
}

final class _MutableAuthBloc extends AuthBloc {
  _MutableAuthBloc(UserEntity user)
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_MemorySecureStore()),
        _UnusedUserRepository(),
        _UnusedPaymentRepository(),
      ) {
    emit(AuthState.authenticated(user));
  }

  void updateUser(UserEntity user) => emit(AuthState.authenticated(user));
}

final class _MemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _RecordingAudioController extends Astara3dAudioController {
  int pauseCallCount = 0;

  @override
  Future<void> setActive(bool active) async {}

  @override
  Future<void> play() async {}

  @override
  Future<void> playOpeningCue() async {}

  @override
  Future<void> pause() async {
    pauseCallCount++;
  }

  @override
  Future<void> seekTo(Duration position) async {}
}
