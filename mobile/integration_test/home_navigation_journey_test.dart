import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('selects each Home tab through the PageView', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    for (final destination in AppBottomNavDestination.values) {
      expect(find.byKey(AppBottomNavKey.tab(destination.name)), findsOneWidget);
      await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
      await tester.pumpAndSettle();
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        closeTo(destination.index, 0.01),
      );
    }
    expect(tester.takeException(), isNull);
  });
}

Widget _harness() => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AskLetterListBloc>(
      create: (_) => AskLetterListBloc(_EmptyAskRepository()),
      child: BlocProvider<NotificationBadgeCubit>(
        create: (_) => NotificationBadgeCubit(_EmptyNotificationRepository()),
        child: const HomePageView(),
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
  @override
  Future<int> getUnreadCount() async => 0;
}
