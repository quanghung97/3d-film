import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/notification/models/responses/notification_response.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/notification/keys/notification_key.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';

void main() {
  testWidgets('owned push uses the resource action and leaves letters unread', (
    tester,
  ) async {
    final repository = _Repository(
      notification: _notice('ask-answered', {
        'type': 'letters',
        'conversationId': 'c1',
      }),
    );
    final router = await _pump(tester);
    await NotificationNavigationService(repository).followPushData(
      tester.element(find.byKey(_homeKey)),
      {'type': 'ask-answered', 'notificationId': 'n1', 'turnId': 'untrusted'},
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_askKey), findsOneWidget);
    expect(router.state.uri.path, Routes.conversationHistory);
    expect(repository.requestedIds, ['n1']);
    expect(repository.readIds, isEmpty);
  });

  testWidgets(
    'ownership failure stays put and retry resolves the same owned id',
    (tester) async {
      final repository = _Repository()
        ..failure = const AppFailure(AppFailureReason.resourceNotFound);
      final router = await _pump(tester);
      final service = NotificationNavigationService(repository);
      unawaited(
        service.followPushData(tester.element(find.byKey(_homeKey)), {
          'type': 'ask-answered',
          'notificationId': 'n1',
        }),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(NotificationKey.actionError), findsOneWidget);
      expect(find.byKey(_askKey), findsNothing);
      repository
        ..failure = null
        ..notification = _notice('ask-answered', {'type': 'letters'});
      await tester.tap(find.byKey(NotificationKey.actionRetry));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationHistory);
      expect(repository.requestedIds, ['n1', 'n1']);
    },
  );

  testWidgets('logout invalidates a resource lookup before it navigates', (
    tester,
  ) async {
    final pending = Completer<NotificationEntity>();
    final repository = _Repository()..pending = pending;
    await _pump(tester);
    final service = NotificationNavigationService(repository);
    unawaited(
      service.followPushData(tester.element(find.byKey(_homeKey)), {
        'type': 'ask-answered',
        'notificationId': 'n1',
      }),
    );
    service.resetSession();
    pending.complete(_notice('ask-answered', {'type': 'letters'}));
    await tester.pumpAndSettle();
    expect(find.byKey(_homeKey), findsOneWidget);
    expect(find.byKey(_askKey), findsNothing);
  });

  for (final locale in ['en', 'vi']) {
    for (final mode in AstrologyMode.values) {
      final question = locale == 'vi'
          ? 'Tôi nên chuẩn bị gì cho giai đoạn Mộc Tinh?'
          : 'How can I prepare for my Jupiter period?';
      testWidgets(
        '$locale ${mode.name} Dasha opens an editable prepared draft',
        (tester) async {
          final repository = _Repository();
          final router = await _pump(tester, locale: locale, mode: mode);
          final notification = _notice('dasha-upcoming', {
            'type': 'ask_prefill',
            'question': question,
            'mode': mode.wireValue,
          });
          await NotificationNavigationService(repository).followNotification(
            tester.element(find.byKey(_homeKey)),
            notification,
          );
          await tester.pumpAndSettle();
          expect(find.byKey(_draftKey), findsOneWidget);
          expect(
            (router.state.extra! as ConversationDraftArgs).question,
            question,
          );
          expect((router.state.extra! as ConversationDraftArgs).mode, mode);
          expect(repository.readIds, isEmpty);
          expect(repository.requestedIds, isEmpty);
        },
      );
    }
  }

  testWidgets('unknown action versions and types safely do nothing', (
    tester,
  ) async {
    await _pump(tester);
    final context = tester.element(find.byKey(_homeKey));
    final service = NotificationNavigationService(_Repository());
    for (final action in [
      {'version': 2, 'type': 'letters'},
      {'type': 'future_action'},
    ]) {
      await service.followNotification(
        context,
        _notice('ask-answered', action),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_askKey), findsNothing);
    }
  });
}

NotificationEntity _notice(String type, Map<String, dynamic> action) =>
    NotificationResponse.fromJson({
      'id': 'n1',
      'type': type,
      'title': 'Prepared notice',
      'body': 'Controlled fixture',
      'created_at': '2026-10-13T00:00:00Z',
      'data': {
        'action': {'version': 1, ...action},
      },
    }).toEntity();

const _homeKey = ValueKey<String>('test.home');
const _askKey = ValueKey<String>('test.ask');
const _lettersKey = ValueKey<String>('test.synastry.letters');
const _draftKey = ValueKey<String>('test.draft');

Future<GoRouter> _pump(
  WidgetTester tester, {
  String locale = 'en',
  AstrologyMode mode = AstrologyMode.vedic,
}) async {
  tester.view
    ..physicalSize = const Size(430, 932)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const Scaffold(key: _homeKey),
      ),
      GoRoute(
        path: Routes.conversationHistory,
        builder: (_, _) => const Scaffold(key: _askKey),
      ),
      GoRoute(
        path: Routes.synastryLetters,
        builder: (_, _) => const Scaffold(key: _lettersKey),
      ),
      GoRoute(
        path: Routes.synastryResult,
        builder: (_, _) => const Scaffold(key: SynastryKey.sealedScreen),
      ),
      GoRoute(
        path: Routes.synastryReadingLaunch,
        builder: (_, _) => const Scaffold(key: SynastryKey.readingScreen),
      ),
      GoRoute(
        path: Routes.conversationDetail,
        builder: (_, _) => const Scaffold(key: _draftKey),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        theme: mode == AstrologyMode.vedic ? AppTheme.vedic : AppTheme.western,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

final class _Repository implements INotificationRepository {
  _Repository({this.notification});
  NotificationEntity? notification;
  Completer<NotificationEntity>? pending;
  Exception? failure;
  final requestedIds = <String>[];
  final readIds = <String>[];
  @override
  Future<NotificationEntity> getNotification(String notificationId) async {
    requestedIds.add(notificationId);
    if (failure case final error?) throw error;
    if (pending case final completer?) return completer.future;
    return notification!;
  }

  @override
  Future<void> markRead(String notificationId) async =>
      readIds.add(notificationId);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
