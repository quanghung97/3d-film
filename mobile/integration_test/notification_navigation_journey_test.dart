import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/home/home_page_view.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_screen.dart';

import '../test/support/test_auth_bloc.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens the notification center from the Home bell', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(HomeKey.notificationButton));
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.screen), findsOneWidget);
    expect(find.byKey(NotificationKey.turnItem('unread-turn')), findsOneWidget);
    await binding.takeScreenshot('notification-ask-turn-card');
    if (const bool.fromEnvironment('CAPTURE_NOTIFICATION_ASK_TURN_CARD')) {
      await Future<void>.delayed(const Duration(seconds: 60));
    }
  });
}

Widget _harness() {
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => TestAuthBloc()),
            BlocProvider<AskLetterListBloc>(
              create: (_) => AskLetterListBloc(_AskRepository()),
            ),
            BlocProvider<NotificationBadgeCubit>(
              create: (_) => NotificationBadgeCubit(_NotificationRepository()),
            ),
          ],
          child: const HomePageView(),
        ),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (context, state) => BlocProvider<AskLetterListBloc>(
          create: (_) =>
              AskLetterListBloc(_AskRepository())
                ..add(const AskLetterListEvent.started()),
          child: const NotificationScreen(),
        ),
      ),
    ],
  );

  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp.router(
      theme: AppTheme.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

final class _AskRepository implements IAskRepository {
  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async {
    final now = DateTime.now().toUtc();
    return AskTurnPageEntity(
      turns: [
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
      ],
      hasNextPage: false,
    );
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _NotificationRepository implements INotificationRepository {
  @override
  Future<int> getUnreadCount() async => 0;
}
