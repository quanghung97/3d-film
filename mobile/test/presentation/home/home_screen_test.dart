import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';
import 'package:lifelight/presentation/home/home_page_view.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

import '../../support/test_auth_bloc.dart';

void main() {
  testWidgets('renders the background, five tabs, and the home page', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const HomePageView()));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(HomeKey.background), findsOneWidget);
    expect(find.byKey(HomeKey.content), findsOneWidget);
    expect(find.byKey(HomeKey.notificationButton), findsOneWidget);
    for (final destination in AppBottomNavDestination.values) {
      expect(find.byKey(AppBottomNavKey.tab(destination.name)), findsOneWidget);
    }
    expect(
      find.byKey(
        HomeKey.tabBody(AppBottomNavDestination.home.name),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      closeTo(AppBottomNavDestination.home.index, 0.01),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the unread marker after a positive badge count', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const HomePageView(), unreadCount: 1));
    await tester.pump();

    expect(find.byKey(HomeKey.notificationBadge), findsOneWidget);
  });

  for (final destination in AppBottomNavDestination.values.skip(1)) {
    testWidgets('selects the ${destination.name} tab', (tester) async {
      await tester.pumpWidget(_harness(const HomePageView()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
      await tester.pumpAndSettle();

      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        closeTo(destination.index, 0.01),
      );
      expect(
        find.byKey(HomeKey.tabBody(destination.name), skipOffstage: false),
        findsOneWidget,
      );
      if (destination == AppBottomNavDestination.ask) {
        expect(find.byKey(AskConversationListKey.screen), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _harness(Widget child, {int unreadCount = 0}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AskLetterListBloc>(
      create: (_) => AskLetterListBloc(_EmptyAskRepository()),
      child: BlocProvider<AuthBloc>(
        create: (_) => TestAuthBloc(),
        child: BlocProvider<NotificationBadgeCubit>(
          create: (_) =>
              NotificationBadgeCubit(_EmptyNotificationRepository(unreadCount))
                ..load(),
          child: child,
        ),
      ),
    ),
  ),
);

final class _EmptyAskRepository implements IAskRepository {
  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async =>
      const AskTurnPageEntity(turns: <AskTurnEntity>[], hasNextPage: false);

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _EmptyNotificationRepository implements INotificationRepository {
  _EmptyNotificationRepository(this._unreadCount);

  final int _unreadCount;

  @override
  Future<int> getUnreadCount() async => _unreadCount;
}
