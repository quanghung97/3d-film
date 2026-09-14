import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/ask_letter_list_screen.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';
import 'package:lifelight/presentation/ask_priest/ask_priest_screen.dart';
import 'package:lifelight/presentation/ask_priest/bloc/ask_priest_bloc.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';
import 'package:lifelight/presentation/home/home_screen.dart';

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
            builder: (context, state) => HomeScreen(
              onAskPressed: () => context.push(Routes.askLetterList),
            ),
          ),
          GoRoute(
            path: Routes.askLetterList,
            builder: (context, state) => BlocProvider(
              create: (_) =>
                  AskLetterListBloc(repository)
                    ..add(const AskLetterListEvent.started()),
              child: const AskLetterListScreen(),
            ),
          ),
          GoRoute(
            path: Routes.askPriest,
            builder: (context, state) => BlocProvider(
              create: (_) => AskPriestBloc(repository),
              child: const AskThePriestScreen(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp.router(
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
      expect(repository.getTurnsCalls, 2);
    },
  );
}

final class _AskRepository implements IAskRepository {
  int getTurnsCalls = 0;

  @override
  Future<List<AskTurnEntity>> getTurns() async {
    getTurnsCalls++;
    final now = DateTime.now().toUtc();
    return [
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
    ];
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
