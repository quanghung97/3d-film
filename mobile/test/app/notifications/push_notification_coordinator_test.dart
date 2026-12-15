import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/notifications/push_notification_coordinator.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/keys/app_toast_key.dart';
import 'package:astara/core/notifications/push_message.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';

import '../../visual/ui_evidence_capture.dart';

/// The app, not the FCM transport, decides what a push does: a toast for one
/// received in the foreground and a route for one the user tapped.
void main() {
  setUpAll(loadUiEvidenceFonts);
  testWidgets('Film readiness toasts once and a tapped push opens Film', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final harness = await _pump(tester);
    const message = PushMessage(
      data: {
        'type': 'film-ready',
        'recipientUserId': 'a',
        'notificationId': 'film-1',
      },
      title: 'Your Film is ready',
      body: 'Open Birth Chart to watch it.',
    );
    harness.foreground(message);
    harness.foreground(message);
    await _settleToast(tester);
    expect(find.byKey(AppToastKey.message), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AppToastKey.message)).data,
      'Your Film is ready — Open Birth Chart to watch it.',
    );
    expect(find.byKey(_filmKey), findsNothing);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _captureKey,
        screen: 'film-ready-toast',
        state: 'foreground',
        locale: 'en',
        theme: 'western',
      ),
    );
    await _dismissToast(tester);
    harness.tap(message);
    await tester.pumpAndSettle();
    expect(find.byKey(_filmKey), findsOneWidget);
  });
  for (final recipient in <String?>['a', null, '']) {
    testWidgets(
      'foreign or legacy foreground and tapped pushes are ignored: $recipient',
      (tester) async {
        final navigation = _SlowNavigationService();
        addTearDown(navigation.release);
        final harness = await _pump(
          tester,
          navigationService: navigation,
          readAuthState: () => AuthState.authenticated(_user('b')),
        );
        final message = PushMessage(
          data: {
            'type': 'dasha-upcoming',
            'notificationId': 'old-a',
            'recipientUserId': ?recipient,
          },
          title: 'Account A private preview',
        );
        harness.foreground(message);
        harness.tap(message);
        await _settleToast(tester);
        await tester.pumpAndSettle();
        expect(find.byKey(AppToastKey.message), findsNothing);
        expect(navigation.followedPayloads, isEmpty);
        await _dismissToast(tester);
      },
    );
  }

  testWidgets('a cold tap for A is discarded after B signs in', (tester) async {
    var state = const AuthState.loading();
    final states = StreamController<AuthState>.broadcast();
    addTearDown(states.close);
    final navigation = _SlowNavigationService();
    addTearDown(navigation.release);
    final harness = await _pump(
      tester,
      navigationService: navigation,
      readAuthState: () => state,
      authChanges: states.stream,
    );
    harness.tap(
      const PushMessage(
        data: {
          'recipientUserId': 'a',
          'type': 'dasha-upcoming',
          'notificationId': 'cold-a',
        },
      ),
    );
    await tester.pumpAndSettle();
    state = AuthState.authenticated(_user('b'));
    states.add(state);
    await tester.pumpAndSettle();
    expect(navigation.followedPayloads, isEmpty);
  });

  testWidgets('foreground pushes stay hidden while signed out', (tester) async {
    final harness = await _pump(
      tester,
      readAuthState: () => const AuthState.unauthenticated(),
    );
    harness.foreground(
      const PushMessage(
        data: {'recipientUserId': 'a'},
        title: 'Private preview',
      ),
    );
    await _settleToast(tester);
    expect(find.byKey(AppToastKey.message), findsNothing);
    await _dismissToast(tester);
  });

  for (final (locale, body) in [
    ('en', 'Open Astara to view your updates.'),
    ('vi', 'Mở Astara để xem các cập nhật của bạn.'),
  ]) {
    testWidgets('owned generic push renders safely in $locale', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final harness = await _pump(tester, locale: Locale(locale));
      harness.foreground(
        PushMessage(
          data: const {'recipientUserId': 'a'},
          title: 'Astara',
          body: body,
        ),
      );
      await _settleToast(tester);
      expect(
        tester.widget<Text>(find.byKey(AppToastKey.message)).data,
        'Astara — $body',
      );
      expect(tester.takeException(), isNull);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _captureKey,
          screen: 'push-toast',
          state: 'owned-generic-preview',
          locale: locale,
          theme: 'western',
        ),
      );
      await _dismissToast(tester);
      harness.foreground(
        const PushMessage(
          data: {'recipientUserId': 'previous-user'},
          title: 'Old account preview',
        ),
      );
      await _settleToast(tester);
      expect(find.byKey(AppToastKey.message), findsNothing);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _captureKey,
          screen: 'push-toast',
          state: 'foreign-recipient-ignored',
          locale: locale,
          theme: 'western',
        ),
      );
      await _dismissToast(tester);
    });
  }

  group('a tapped push', () {
    testWidgets('navigates to the destination named in the data payload', (
      tester,
    ) async {
      final harness = await _pump(tester);

      harness.tap(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'aha-moment-ready'},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(_ahaKey), findsOneWidget);
    });

    testWidgets('does not stack duplicate deliveries while the route is open', (
      tester,
    ) async {
      final harness = await _pump(tester);

      const message = PushMessage(
        data: {'recipientUserId': 'a', 'type': 'aha-moment-ready'},
      );
      harness
        ..tap(message)
        ..tap(message);
      await tester.pumpAndSettle();

      expect(find.byKey(_ahaKey), findsOneWidget);
      // One entry deep, so popping once returns to Home: a second pushed copy
      // would leave the user tapping back through the same screen twice.
      harness.router.pop();
      await tester.pumpAndSettle();
      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_ahaKey), findsNothing);
    });

    testWidgets('resolves a stateful destination only once per delivery', (
      tester,
    ) async {
      // The router's own same-location check cannot deduplicate here: the
      // navigation service resolves the turn asynchronously, so two deliveries
      // would both be in flight before either reaches a route.
      final navigation = _SlowNavigationService();
      addTearDown(navigation.release);
      final harness = await _pump(tester, navigationService: navigation);

      const message = PushMessage(
        data: {
          'recipientUserId': 'a',
          'type': 'synastry-answered',
          'turnId': 't1',
        },
      );
      harness
        ..tap(message)
        ..tap(message);
      await tester.pumpAndSettle();

      expect(navigation.followedPayloads, hasLength(1));
    });

    testWidgets('stays put for a push whose type has no destination', (
      tester,
    ) async {
      final harness = await _pump(tester);

      harness.tap(
        const PushMessage(data: {'recipientUserId': 'a', 'type': 'vedic-tip'}),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_ahaKey), findsNothing);
    });

    testWidgets('stays put for a type this build does not recognise', (
      tester,
    ) async {
      final harness = await _pump(tester);

      harness.tap(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'invented-by-the-server'},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_ahaKey), findsNothing);
    });

    testWidgets('holds the link without crashing when no navigator exists', (
      tester,
    ) async {
      // A terminated-app launch resolves the tap before the navigator mounts;
      // that must not take the app down.
      final service = _FakePushService();
      final coordinator = PushNotificationCoordinator(
        service: service,
        resolveContext: () => null,
      )..start();
      addTearDown(coordinator.dispose);

      service.emitOpened(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'aha-moment-ready'},
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('replays once when a navigator becomes ready after the tap', (
    tester,
  ) async {
    final harness = await _pump(tester);
    harness.coordinator.dispose();
    var ready = false;
    final navigation = _SlowNavigationService();
    addTearDown(navigation.release);
    final coordinator = PushNotificationCoordinator(
      service: harness.service,
      resolveContext: () => ready ? rootNavigatorKey.currentContext : null,
      navigationService: navigation,
      readAuthState: () => AuthState.authenticated(_user('a')),
    )..start();
    addTearDown(coordinator.dispose);
    harness.tap(
      const PushMessage(
        data: {
          'recipientUserId': 'a',
          'type': 'dasha-upcoming',
          'notificationId': 'n1',
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(navigation.followedPayloads, isEmpty);
    ready = true;
    coordinator.navigationReady();
    await tester.pumpAndSettle();
    expect(navigation.followedPayloads, hasLength(1));
    coordinator.navigationReady();
    await tester.pumpAndSettle();
    expect(navigation.followedPayloads, hasLength(1));
  });

  testWidgets(
    'suppresses repeated resource delivery after resolution completes',
    (tester) async {
      final navigation = _SlowNavigationService();
      final harness = await _pump(tester, navigationService: navigation);
      harness.tap(
        const PushMessage(
          messageId: 'fcm-first',
          data: {
            'recipientUserId': 'a',
            'type': 'dasha-upcoming',
            'notificationId': 'n1',
          },
        ),
      );
      await tester.pumpAndSettle();
      navigation.release();
      await tester.pumpAndSettle();
      harness.tap(
        const PushMessage(
          messageId: 'fcm-repeated',
          data: {
            'recipientUserId': 'a',
            'type': 'dasha-upcoming',
            'notificationId': 'n1',
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(navigation.followedPayloads, hasLength(1));
    },
  );

  testWidgets('async actions bypass the static mapper gate', (tester) async {
    final navigation = _SlowNavigationService();
    addTearDown(navigation.release);
    final harness = await _pump(tester, navigationService: navigation);
    harness.tap(
      const PushMessage(
        data: {
          'recipientUserId': 'a',
          'type': 'dasha-upcoming',
          'notificationId': 'n1',
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(navigation.followedPayloads, hasLength(1));
  });

  testWidgets(
    'one tap survives loading login and onboarding then executes once',
    (tester) async {
      var state = const AuthState.loading();
      final states = StreamController<AuthState>.broadcast();
      addTearDown(states.close);
      final navigation = _SlowNavigationService();
      addTearDown(navigation.release);
      final harness = await _pump(
        tester,
        navigationService: navigation,
        readAuthState: () => state,
        authChanges: states.stream,
      );
      const tap = PushMessage(
        data: {
          'recipientUserId': 'a',
          'type': 'dasha-upcoming',
          'notificationId': 'n1',
        },
      );
      harness
        ..tap(tap)
        ..tap(tap);
      await tester.pumpAndSettle();
      expect(navigation.followedPayloads, isEmpty);
      state = const AuthState.unauthenticated();
      states.add(state);
      await tester.pumpAndSettle();
      state = AuthState.onboardingRequired(_user('a'));
      states.add(state);
      await tester.pumpAndSettle();
      expect(navigation.followedPayloads, isEmpty);
      state = AuthState.authenticated(_user('a'));
      states.add(state);
      await tester.pumpAndSettle();
      expect(navigation.followedPayloads, hasLength(1));
      states.add(state);
      await tester.pumpAndSettle();
      expect(navigation.followedPayloads, hasLength(1));
    },
  );

  testWidgets('logout and account switch clear a pending intent', (
    tester,
  ) async {
    var state = AuthState.onboardingRequired(_user('a'));
    final states = StreamController<AuthState>.broadcast();
    addTearDown(states.close);
    final navigation = _SlowNavigationService();
    addTearDown(navigation.release);
    final harness = await _pump(
      tester,
      navigationService: navigation,
      readAuthState: () => state,
      authChanges: states.stream,
    );
    harness.tap(
      const PushMessage(
        data: {
          'recipientUserId': 'a',
          'type': 'upcoming-event',
          'notificationId': 'n1',
        },
      ),
    );
    await tester.pumpAndSettle();
    state = const AuthState.unauthenticated();
    states.add(state);
    await tester.pumpAndSettle();
    state = AuthState.authenticated(_user('b'));
    states.add(state);
    await tester.pumpAndSettle();
    expect(navigation.followedPayloads, isEmpty);
    expect(navigation.resets, 1);
  });

  group('a foregrounded push', () {
    testWidgets(
      'hides completion for any conversation while a detail is visible',
      (tester) async {
        var visible = true;
        final harness = await _pump(
          tester,
          isConversationDetailVisible: () => visible,
        );
        harness.foreground(
          const PushMessage(
            data: {
              'recipientUserId': 'a',
              'type': 'ask-answered',
              'conversationId': 'different-conversation',
            },
            title: 'Ready',
          ),
        );
        await _settleToast(tester);
        expect(find.byKey(AppToastKey.message), findsNothing);
        visible = false;
        harness.foreground(
          const PushMessage(
            data: {'recipientUserId': 'a', 'type': 'ask-answered'},
            title: 'Ready',
          ),
        );
        await _settleToast(tester);
        expect(
          tester.widget<Text>(find.byKey(AppToastKey.message)).data,
          'Ready',
        );
        await _dismissToast(tester);
      },
    );

    testWidgets('keeps other notification types visible inside a detail', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        isConversationDetailVisible: () => true,
      );
      harness.foreground(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'ask-failed'},
          title: 'Try again',
        ),
      );
      await _settleToast(tester);
      expect(
        tester.widget<Text>(find.byKey(AppToastKey.message)).data,
        'Try again',
      );
      await _dismissToast(tester);
    });
    testWidgets('surfaces its title and body as a toast', (tester) async {
      final harness = await _pump(tester);

      harness.foreground(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'ask-answered'},
          title: 'Your answer is ready',
          body: 'Open it now',
        ),
      );
      await _settleToast(tester);

      expect(
        tester.widget<Text>(find.byKey(AppToastKey.message)).data,
        'Your answer is ready — Open it now',
      );
      await _dismissToast(tester);
    });

    testWidgets('shows nothing for a data-only push', (tester) async {
      // A silent data push has no copy to show, only a payload to react to.
      final harness = await _pump(tester);

      harness.foreground(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'ask-answered'},
        ),
      );
      await _settleToast(tester);

      expect(find.byKey(AppToastKey.message), findsNothing);
    });

    testWidgets('never navigates on its own', (tester) async {
      final harness = await _pump(tester);

      harness.foreground(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'aha-moment-ready'},
          title: 'A new insight',
        ),
      );
      await _settleToast(tester);

      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_ahaKey), findsNothing);
      await _dismissToast(tester);
    });
  });

  group('lifecycle', () {
    testWidgets(
      'a repeated start subscribes once, so no push is handled twice',
      (tester) async {
        final harness = await _pump(tester);

        harness.coordinator.start();
        harness.foreground(
          const PushMessage(
            data: {'recipientUserId': 'a', 'type': 'ask-answered'},
            title: 'Your answer is ready',
          ),
        );
        await _settleToast(tester);

        expect(find.byKey(AppToastKey.message), findsOneWidget);
        await _dismissToast(tester);
      },
    );

    testWidgets('a disposed coordinator ignores further pushes', (
      tester,
    ) async {
      final harness = await _pump(tester);

      harness.coordinator.dispose();
      harness.tap(
        const PushMessage(
          data: {'recipientUserId': 'a', 'type': 'aha-moment-ready'},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_ahaKey), findsNothing);
    });
  });
}

const _captureKey = ValueKey<String>('test.pushCapture');
const _homeKey = ValueKey<String>('test.home');
const _ahaKey = ValueKey<String>('test.aha');
const _filmKey = ValueKey<String>('test.film');

final class _Harness {
  _Harness(this.service, this.coordinator, this.router);

  final _FakePushService service;
  final PushNotificationCoordinator coordinator;
  final GoRouter router;

  void tap(PushMessage message) => service.emitOpened(message);
  void foreground(PushMessage message) => service.emitForeground(message);
}

Future<_Harness> _pump(
  WidgetTester tester, {
  NotificationNavigationService? navigationService,
  AuthState Function()? readAuthState,
  Stream<AuthState>? authChanges,
  bool Function()? isConversationDetailVisible,
  Locale locale = const Locale('en'),
}) async {
  final router = GoRouter(
    // The real app router owns this key, and `AppToast` inserts its overlay
    // entry through it, so the harness has to route through the same one.
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) =>
            const Scaffold(key: _homeKey, body: SizedBox.shrink()),
      ),
      GoRoute(
        path: Routes.ahaMoment,
        builder: (context, state) =>
            const Scaffold(key: _ahaKey, body: SizedBox.shrink()),
      ),
      GoRoute(
        path: Routes.birthChart,
        builder: (_, _) => const Scaffold(key: _filmKey),
      ),
    ],
  );
  addTearDown(router.dispose);

  final service = _FakePushService();
  final coordinator = PushNotificationCoordinator(
    service: service,
    // The app's own router owns the navigator; the coordinator reads it back
    // rather than the transport holding a static context.
    resolveContext: () => rootNavigatorKey.currentContext,
    navigationService: navigationService,
    readAuthState: readAuthState ?? () => AuthState.authenticated(_user('a')),
    authChanges: authChanges,
    isConversationDetailVisible: isConversationDetailVisible,
  )..start();
  addTearDown(coordinator.dispose);

  await tester.pumpWidget(
    // AppToast reads the app theme, typography and responsive scale, so the
    // harness composes the same wrappers the real app does.
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => RepaintBoundary(
        key: _captureKey,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.western,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  return _Harness(service, coordinator, router);
}

/// Delivers the event, runs the post-frame overlay insert, then builds it.
Future<void> _settleToast(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

/// Lets the toast's self-dismiss timer expire, so it does not outlive the test.
Future<void> _dismissToast(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 4));

/// A navigation service whose resolution stays in flight until the test
/// releases it, so a missing guard shows up as two concurrent resolutions
/// rather than being hidden by the router's own same-location check.
UserEntity _user(String id) => UserEntity(
  id: id,
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
);

final class _SlowNavigationService implements NotificationNavigationService {
  int resets = 0;
  @override
  void resetSession() => resets++;
  final followedPayloads = <Map<String, dynamic>>[];
  final _inFlight = Completer<void>();

  @override
  Future<void> followPushData(BuildContext context, Map<String, dynamic> data) {
    followedPayloads.add(data);
    return _inFlight.future;
  }

  void release() {
    if (!_inFlight.isCompleted) _inFlight.complete();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// A [PushNotificationService] double that lets a test publish either kind of
/// event directly, without any Firebase machinery.
///
/// `implements` (not a subclass) plus `noSuchMethod`, the established way this
/// repository fakes a dependency whose real constructor needs collaborators
/// the test does not care about.
final class _FakePushService implements PushNotificationService {
  final _foreground = StreamController<PushMessage>.broadcast();
  final _opened = StreamController<PushMessage>.broadcast();

  @override
  Stream<PushMessage> get foregroundMessages => _foreground.stream;

  @override
  Stream<PushMessage> get openedMessages => _opened.stream;

  void emitForeground(PushMessage message) => _foreground.add(message);
  void emitOpened(PushMessage message) => _opened.add(message);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
