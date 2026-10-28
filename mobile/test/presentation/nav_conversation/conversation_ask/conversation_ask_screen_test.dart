import 'dart:async';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';

import 'package:flutter/material.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import '../../../support/test_auth_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/conversation_ask_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/cubit/conversation_ask_cubit.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';

import '../../../support/conversation_location_test_doubles.dart';

void main() {
  for (final loading in [false, true]) {
    testWidgets(
      'preserves ${loading ? 'loading' : 'Pro exhausted'} Ask behavior',
      (tester) async {
        final location = FakeLocationManager()
          ..checkedPermission = LocationPermissionState.whileInUse;
        final router = _router(ConversationAskCubit(_Repository(), location));
        addTearDown(router.dispose);
        final auth = TestAuthBloc(
          paymentState: loading
              ? null
              : const PaymentStateSnapshotEntity(
                  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
                ),
        );
        await tester.pumpWidget(_routerHarness(router, auth: auth));
        await tester.pumpAndSettle();
        expect(find.byKey(ConversationComposeKey.askQuotaAction), findsNothing);
        await tester.enterText(
          find.byKey(ConversationComposeKey.askQuestionField),
          'A question',
        );
        await tester.pump();
        await tester.tap(find.byKey(ConversationComposeKey.askSend));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, Routes.conversationDraft);
      },
    );
  }
  for (final limit in [0, 3]) {
    testWidgets('exhausted Free quota $limit opens paywall without a draft', (
      tester,
    ) async {
      final location = FakeLocationManager()
        ..checkedPermission = LocationPermissionState.whileInUse;
      var drafts = 0;
      final router = _router(
        ConversationAskCubit(_Repository(), location),
        onDraft: (_) => drafts++,
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _routerHarness(router, remaining: 0, limit: limit),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
        limit == 0
            ? 'Upgrade to Astara Pro to talk with The Priest and receive guidance just for you.'
            : 'You’ve used all your questions for The Priest today',
      );
      await tester.tap(find.byKey(ConversationComposeKey.askQuotaAction));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.paywall);
      router.pop();
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(ConversationComposeKey.askQuestionField),
        'Keep this question',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.askSend));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.paywall);
      expect(drafts, 0);
      router.pop();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(
              find.byKey(ConversationComposeKey.askQuestionField),
            )
            .controller!
            .text,
        'Keep this question',
      );
    });
  }
  setUp(() {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .implicitView!;
    view.physicalSize = const Size(390, 844);
    view.devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);
  });

  testWidgets(
    'PageView keeps Ask controller and typed question across distant tabs',
    (tester) async {
      final repository = _Repository();
      final location = FakeLocationManager()
        ..checkedPermission = LocationPermissionState.whileInUse;
      var creations = 0;
      final controller = PageController(initialPage: 2);
      addTearDown(controller.dispose);
      final active = ValueNotifier(true);
      addTearDown(active.dispose);
      await tester.pumpWidget(
        _harness(
          ValueListenableBuilder<bool>(
            valueListenable: active,
            builder: (_, value, _) => PageView(
              controller: controller,
              children: [
                const SizedBox.shrink(),
                const SizedBox.shrink(),
                ConversationAskScreen(
                  createCubit: () {
                    creations++;
                    return ConversationAskCubit(repository, location);
                  },
                  isActive: value,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(ConversationComposeKey.askQuestionField),
        'Keep this draft',
      );
      await tester.pump();
      active.value = false;
      controller.jumpToPage(0);
      await tester.pumpAndSettle();
      active.value = true;
      controller.jumpToPage(2);
      await tester.pumpAndSettle();

      expect(creations, 1);
      expect(
        tester
            .widget<TextField>(
              find.byKey(ConversationComposeKey.askQuestionField),
            )
            .controller
            ?.text,
        'Keep this draft',
      );
      expect(repository.requests, 2);
    },
  );

  testWidgets('pending permission retry gates previously granted input', (
    tester,
  ) async {
    final location = FakeLocationManager()
      ..checkedPermission = LocationPermissionState.whileInUse;
    final cubit = ConversationAskCubit(_Repository(), location);
    await tester.pumpWidget(
      _harness(ConversationAskScreen(createCubit: () => cubit, isActive: true)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askQuestionField), findsOneWidget);
    location.pendingPermission = Completer<LocationPermissionState>();
    final request = cubit.requestPermission(retry: true);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(ConversationComposeKey.askQuestionField), findsNothing);
    location.pendingPermission!.complete(LocationPermissionState.denied);
    await request;
    await tester.pump();
    expect(find.byKey(ConversationComposeKey.askQuestionField), findsNothing);
  });

  testWidgets(
    'inactive adjacent Ask does not probe or prompt until activated',
    (tester) async {
      final repository = _Repository();
      final location = FakeLocationManager();
      final cubit = ConversationAskCubit(repository, location);
      final active = ValueNotifier(false);
      addTearDown(active.dispose);
      await tester.pumpWidget(
        _harness(
          ValueListenableBuilder<bool>(
            valueListenable: active,
            builder: (_, value, _) => ConversationAskScreen(
              createCubit: () => cubit,
              isActive: value,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(repository.requests, 0);
      expect(location.ensurePermissionCalls, 0);

      active.value = true;
      await tester.pump();
      await tester.pump();
      expect(repository.requests, 1);
      expect(location.ensurePermissionCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(cubit.isClosed, isTrue);
    },
  );

  testWidgets(
    'resume checks permission without reprompting and ignores inactive Ask',
    (tester) async {
      final repository = _Repository();
      final location = FakeLocationManager(
        null,
        LocationPermissionState.denied,
      );
      final cubit = ConversationAskCubit(repository, location);
      final active = ValueNotifier(true);
      addTearDown(active.dispose);
      await tester.pumpWidget(
        _harness(
          ValueListenableBuilder<bool>(
            valueListenable: active,
            builder: (_, value, _) => ConversationAskScreen(
              createCubit: () => cubit,
              isActive: value,
            ),
          ),
        ),
      );
      await tester.pump();
      final calls = repository.requests;
      location.checkedPermission = LocationPermissionState.whileInUse;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(repository.requests, calls + 1);
      expect(location.ensurePermissionCalls, 1);
      expect(cubit.state.permission?.isGranted, isTrue);

      active.value = false;
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(repository.requests, calls + 1);
    },
  );

  testWidgets('history return refreshes unread without acknowledging replies', (
    tester,
  ) async {
    final repository = _Repository()..unread = true;
    final location = FakeLocationManager()
      ..checkedPermission = LocationPermissionState.whileInUse;
    final cubit = ConversationAskCubit(repository, location);
    final list = _RecordingListBloc(repository);
    addTearDown(list.close);
    final router = _router(cubit);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider<ConversationListBloc>.value(
        value: list,
        child: _routerHarness(router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askHistoryBadge), findsOneWidget);
    expect(list.events, isEmpty);

    await tester.tapAt(
      tester.getCenter(find.byKey(ConversationComposeKey.askHistoryBadge)),
    );
    expect(
      list.events,
      isEmpty,
      reason: 'Ask must navigate before destination-owned loading starts',
    );
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.conversationHistory);
    final calls = repository.requests;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(repository.requests, calls);

    repository.unread = false;
    router.pop();
    await tester.pumpAndSettle();
    expect(repository.requests, calls + 1);
    expect(find.byKey(ConversationComposeKey.askHistoryBadge), findsNothing);
  });

  testWidgets(
    'typed question opens one immediate draft and suggestions do not request permission',
    (tester) async {
      final repository = _Repository();
      final location = FakeLocationManager()
        ..checkedPermission = LocationPermissionState.whileInUse;
      final cubit = ConversationAskCubit(repository, location);
      ConversationDraftArgs? args;
      final router = _router(cubit, onDraft: (value) => args = value);
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerHarness(router));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(ConversationComposeKey.askQuestionField),
        'A question',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.askSend));
      await tester.tap(find.byKey(ConversationComposeKey.askSend));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(args?.question, 'A question');
      expect(args?.submitImmediately, isTrue);
      router.pop();
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(ConversationComposeKey.askQuestionField),
        'Another question',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.askSend));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(args?.question, 'Another question');
      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ConversationComposeKey.askHistory));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationHistory);
      router.pop();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(
              find.byKey(ConversationComposeKey.askQuestionField),
            )
            .controller
            ?.text,
        isEmpty,
      );

      await tester.tap(find.byKey(ConversationComposeKey.askSuggestions));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationQuestions);
      expect(location.ensurePermissionCalls, 0);
    },
  );
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp(
    theme: AppTheme.vedic,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AuthBloc>(
      create: (_) => TestAuthBloc.withQuota(remaining: 3, limit: 3),
      child: Scaffold(body: child),
    ),
  ),
);

Widget _routerHarness(
  GoRouter router, {
  int remaining = 3,
  int limit = 3,
  TestAuthBloc? auth,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp.router(
    theme: AppTheme.vedic,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
    builder: (_, child) => BlocProvider<AuthBloc>(
      create: (_) =>
          auth ?? TestAuthBloc.withQuota(remaining: remaining, limit: limit),
      child: child,
    ),
  ),
);

GoRouter _router(
  ConversationAskCubit cubit, {
  ValueChanged<ConversationDraftArgs?>? onDraft,
}) => GoRouter(
  routes: [
    GoRoute(path: Routes.paywall, builder: (_, _) => const Scaffold()),
    GoRoute(
      path: '/',
      builder: (_, _) => Scaffold(
        body: ConversationAskScreen(createCubit: () => cubit, isActive: true),
      ),
    ),
    GoRoute(
      path: Routes.conversationHistory,
      builder: (_, _) => const Scaffold(),
    ),
    GoRoute(
      path: Routes.conversationQuestions,
      builder: (_, _) => const Scaffold(),
    ),
    GoRoute(
      path: Routes.conversationDraft,
      builder: (_, state) {
        onDraft?.call(state.extra as ConversationDraftArgs?);
        return const Scaffold();
      },
    ),
  ],
);

final class _RecordingListBloc extends ConversationListBloc {
  _RecordingListBloc(IConversationRepository repository)
    : super(repository, _UnusedCache(), '');

  final events = <ConversationListEvent>[];

  @override
  void add(ConversationListEvent event) => events.add(event);
}

final class _UnusedCache implements IConversationCache {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Repository implements IConversationRepository {
  int requests = 0;
  bool unread = false;

  @override
  Future<bool> hasUnreadReplies() async {
    requests++;
    return unread;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
