import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_screen.dart';

void main() {
  testWidgets('renders Ask turns in the notification card list', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_AskRepository.withTurn()));
    await tester.pump();

    final item = find.byKey(NotificationKey.turnItem('turn-1'));
    expect(item, findsOneWidget);
    expect(tester.widget<InkWell>(item).onTap, isNotNull);
  });

  testWidgets('renders unread and opened Figma card variants', (tester) async {
    _setFigmaViewport(tester);
    final now = DateTime.now().toUtc();
    await tester.pumpWidget(_harness(_AskRepository.withCardVariants(now)));
    await tester.pump();

    final screen = find.byKey(NotificationKey.screen);
    final l10n = AppLocalizations.of(tester.element(screen))!;
    final unread = find.byKey(NotificationKey.turnItem('unread-turn'));
    final opened = find.byKey(NotificationKey.turnItem('opened-turn'));

    expect(tester.getSize(unread), const Size(350, 90));
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnMetadata('unread-turn')))
          .data,
      l10n.notificationNew,
    );
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnPreview('unread-turn')))
          .data,
      'Năng lượng sáng tạo dồi dào sẽ giúp bạn hoàn thành tốt các mục tiêu tài chính mới trong ...',
    );
    expect(
      find.byKey(NotificationKey.turnUnreadDot('unread-turn')),
      findsOneWidget,
    );

    expect(tester.getSize(opened), const Size(350, 105));
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnMetadata('opened-turn')))
          .data,
      l10n.notificationElapsedHours(5),
    );
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnPreview('opened-turn')))
          .data,
      'Đêm nay Trăng tròn soi sáng các vấn đề về gia đình. Hãy dành thời gian để chăm sóc ngôi nhà và kết nối cảm xúc.',
    );
    expect(
      find.byKey(NotificationKey.turnUnreadDot('opened-turn')),
      findsNothing,
    );
  });

  testWidgets('renders the notification empty state when Ask has no turns', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_AskRepository.empty()));
    await tester.pump();

    final emptyMessage = find.byKey(NotificationKey.emptyMessage);
    expect(emptyMessage, findsOneWidget);
    expect(
      tester.widget<Text>(emptyMessage).data,
      AppLocalizations.of(
        tester.element(emptyMessage),
      )!.notificationScreenEmpty,
    );
  });

  testWidgets(
    'keeps a tapped Ask reply in notifications until detail is available',
    (tester) async {
      final router = GoRouter(
        initialLocation: Routes.notifications,
        routes: [
          GoRoute(
            path: Routes.notifications,
            builder: (context, state) => BlocProvider<AskLetterListBloc>(
              create: (_) =>
                  AskLetterListBloc(_AskRepository.withTurn())
                    ..add(const AskLetterListEvent.started()),
              child: const NotificationScreen(),
            ),
          ),
          GoRoute(
            path: _legacyAskReadReplyRoute,
            builder: (context, state) => const SizedBox(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(router));
      await tester.pump();

      await tester.tap(find.byKey(NotificationKey.turnItem('turn-1')));
      await tester.pumpAndSettle();

      expect(find.byKey(NotificationKey.screen), findsOneWidget);
    },
  );
}

const _legacyAskReadReplyRoute = '/ask-read-reply/:turnId';

Widget _harness(IAskRepository repository) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AskLetterListBloc>(
      create: (_) =>
          AskLetterListBloc(repository)
            ..add(const AskLetterListEvent.started()),
      child: const NotificationScreen(),
    ),
  ),
);

Widget _routerHarness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
  });
}

final class _AskRepository implements IAskRepository {
  _AskRepository(this._turns);

  factory _AskRepository.withTurn() => _AskRepository(<AskTurnEntity>[
    AskTurnEntity(
      id: 'turn-1',
      sessionId: 'session-1',
      question: 'What should I focus on?',
      status: AskTurnStatus.answered,
      mode: AskMode.vedic,
      createdAt: DateTime.utc(2026, 9, 15, 8),
    ),
  ]);

  factory _AskRepository.empty() => _AskRepository(<AskTurnEntity>[]);

  factory _AskRepository.withCardVariants(DateTime now) => _AskRepository([
    AskTurnEntity(
      id: 'unread-turn',
      sessionId: 'session-1',
      question: 'Tử vi hôm nay: Sư Tử',
      answer:
          'Năng lượng sáng tạo dồi dào sẽ giúp bạn hoàn thành tốt các mục tiêu tài chính mới trong ...',
      status: AskTurnStatus.answered,
      mode: AskMode.vedic,
      createdAt: now,
    ),
    AskTurnEntity(
      id: 'opened-turn',
      sessionId: 'session-1',
      question: 'Trăng tròn tại cung Cự Giải',
      answer:
          'Đêm nay Trăng tròn soi sáng các vấn đề về gia đình. Hãy dành thời gian để chăm sóc ngôi nhà và kết nối cảm xúc.',
      status: AskTurnStatus.answered,
      mode: AskMode.vedic,
      createdAt: now.subtract(const Duration(hours: 5)),
      envelopeOpenedAt: now,
    ),
  ]);

  final List<AskTurnEntity> _turns;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async =>
      AskTurnPageEntity(turns: _turns, hasNextPage: false);

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}
