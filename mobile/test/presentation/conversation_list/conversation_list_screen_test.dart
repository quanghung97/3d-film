import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/conversation_list/keys/conversation_list_key.dart';

void main() {
  testWidgets('opens the composer from the empty conversation list', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = ConversationListBloc(_EmptyConversationRepository())
      ..add(const ConversationListEvent.started());
    addTearDown(bloc.close);
    final router = GoRouter(
      initialLocation: '/conversations',
      routes: [
        GoRoute(
          path: '/conversations',
          builder: (context, state) => BlocProvider.value(
            value: bloc,
            child: const Scaffold(body: ConversationListScreen()),
          ),
        ),
        GoRoute(
          path: '/conversations/new',
          builder: (context, state) =>
              const Scaffold(key: ConversationComposeKey.screen),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_harness(router));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    expect(find.byKey(ConversationListKey.emptyState), findsOneWidget);
    final action = find.byKey(ConversationListKey.startAskingButton);
    expect(action, findsOneWidget);

    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();

    expect(find.byKey(ConversationComposeKey.screen), findsOneWidget);
  });
}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.dark,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

final class _EmptyConversationRepository implements IConversationRepository {
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => const ConversationPage(
    conversations: [],
    endCursor: null,
    hasNextPage: false,
  );

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}
