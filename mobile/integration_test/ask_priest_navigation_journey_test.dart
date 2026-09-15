import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';
import 'package:lifelight/presentation/ask_priest/ask_priest_screen.dart';
import 'package:lifelight/presentation/ask_priest/bloc/ask_priest_bloc.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';
import 'package:lifelight/presentation/ask_read_reply/ask_read_reply_screen.dart';
import 'package:lifelight/presentation/ask_read_reply/bloc/ask_read_reply_bloc.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';
import 'package:lifelight/presentation/home/home_page_view.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

import '../test/support/test_auth_bloc.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'navigates Home Ask through list, compose, and processing return',
    (tester) async {
      final repository = _AskRepository();
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: Routes.home,
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (context, state) => MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>(create: (_) => TestAuthBloc()),
                BlocProvider(
                  create: (_) =>
                      AskLetterListBloc(repository)
                        ..add(const AskLetterListEvent.started()),
                ),
                BlocProvider(
                  create: (_) =>
                      NotificationBadgeCubit(_NotificationRepository())..load(),
                ),
              ],
              child: const HomePageView(),
            ),
          ),
          GoRoute(
            path: Routes.askPriest,
            builder: (context, state) => BlocProvider(
              create: (_) => AskPriestBloc(repository),
              child: const AskThePriestScreen(),
            ),
          ),
          GoRoute(
            path: Routes.askReadReply,
            builder: (context, state) => BlocProvider(
              create: (_) => AskReadReplyBloc(repository)
                ..add(
                  AskReadReplyEvent.started(state.pathParameters['turnId']!),
                ),
              child: const AskReadReplyScreen(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
      await tester.pumpAndSettle();
      expect(find.byKey(AskLetterListKey.screen), findsOneWidget);
      await binding.takeScreenshot('ask-letter-list');

      await tester.tap(
        find.byKey(AskLetterListKey.sealedTurnItem('sealed-turn')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AskReadReplyKey.screen), findsOneWidget);
      expect(repository.openedTurnId, 'sealed-turn');
      await binding.takeScreenshot('ask-read-reply');
      if (const bool.fromEnvironment('CAPTURE_ASK_REPLY')) {
        await Future<void>.delayed(const Duration(seconds: 60));
      }

      await tester.tap(find.byKey(AppBarWrapperKey.backButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AskLetterListKey.screen), findsOneWidget);

      await tester.tap(find.byKey(AskLetterListKey.composeButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AskPriestKey.screen), findsOneWidget);

      await tester.enterText(
        find.byKey(AskPriestKey.questionField),
        'What should I focus on?',
      );
      await tester.tap(find.byKey(AskPriestKey.sendButton));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(AskPriestKey.processingOverlay), findsOneWidget);
      await binding.takeScreenshot('ask-processing');

      await tester.tap(find.byKey(AskPriestKey.backToListButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AskLetterListKey.screen), findsOneWidget);
      expect(repository.getTurnsCalls, 3);
    },
  );
}

final class _AskRepository implements IAskRepository {
  int getTurnsCalls = 0;
  String? openedTurnId;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async {
    getTurnsCalls++;
    final now = DateTime.now().toUtc();
    return AskTurnPageEntity(
      turns: [
        AskTurnEntity(
          id: 'sealed-turn',
          sessionId: 'session-1',
          question: 'What should I focus on?',
          status: AskTurnStatus.answered,
          mode: AskMode.vedic,
          createdAt: now,
        ),
        AskTurnEntity(
          id: 'opened-turn',
          sessionId: 'session-1',
          question: 'How can I steady my work?',
          answer: 'Focus on steady work.',
          status: AskTurnStatus.answered,
          mode: AskMode.vedic,
          envelopeOpenedAt: now,
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      ],
      hasNextPage: false,
    );
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) async {
    openedTurnId = turnId;
    const captureFigmaContent = bool.fromEnvironment('CAPTURE_ASK_REPLY');
    final createdAt = captureFigmaContent
        ? DateTime.now().toUtc().subtract(const Duration(hours: 2))
        : DateTime.now().toUtc();

    return AskTurnEntity(
      id: turnId,
      sessionId: 'session-1',
      question: captureFigmaContent
          ? "I'm feeling stagnant in my creative work. Is there a planetary blockage currently affecting my drive, and how can I remedy this?"
          : 'What should I focus on?',
      answer: captureFigmaContent
          ? "Your creative stagnation is indeed aligned with a temporary dust-storm in Mars' transit. Do not force progress. Like deep roots in winter, your energy must conserve its essence.\n\nWe recommend lighting a single clay lamp (diya) at twilight and focusing on the breath for nine minutes. Cleanse your workspace with sandalwood oil to inviting fresh Prana."
          : 'Focus on steady work.',
      status: AskTurnStatus.answered,
      mode: AskMode.vedic,
      envelopeOpenedAt: createdAt,
      createdAt: createdAt,
    );
  }

  @override
  Future<AskTurnEntity> submitTurn(String question) async => AskTurnEntity(
    id: 'turn-1',
    sessionId: 'session-1',
    question: question,
    status: AskTurnStatus.pending,
    mode: AskMode.vedic,
    createdAt: DateTime.now().toUtc(),
  );
}

final class _NotificationRepository implements INotificationRepository {
  @override
  Future<int> getUnreadCount() async => 0;
}
