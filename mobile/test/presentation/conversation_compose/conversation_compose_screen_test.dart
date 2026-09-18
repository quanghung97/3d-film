import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/bloc/conversation_compose_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/conversation_compose_screen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import '../../support/test_auth_bloc.dart';

import '../../support/conversation_repository_test_stubs.dart';

void main() {
  testWidgets('renders the empty composer content and input bar', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = _bloc(_RecordingConversationRepository());
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));

    expect(find.byKey(ConversationComposeKey.screen), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.content), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.description), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.questionField), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.sendAction), findsOneWidget);
  });

  testWidgets('submits the entered question with the current location', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final repository = _RecordingConversationRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const SizedBox()),
        GoRoute(
          path: '/compose',
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: bloc),
              BlocProvider<AuthBloc>(
                create: (_) => TestAuthBloc.withQuota(remaining: 1, limit: 1),
              ),
            ],
            child: const ConversationComposeScreen(),
          ),
        ),
        GoRoute(
          path: '/conversations/:conversationId',
          builder: (context, state) => Scaffold(
            body: Text((state.extra! as ConversationAcceptedSeed).userMessage),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router));
    router.push('/compose');
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(ConversationComposeKey.questionField),
      'What should I focus on next?',
    );
    await tester.pump();
    final sendAction = find.byKey(ConversationComposeKey.sendAction);
    expect(tester.widget<IconButton>(sendAction).onPressed, isNotNull);
    await tester.tap(sendAction);
    await tester.pumpAndSettle();

    expect(repository.inputs, hasLength(1));
    expect(repository.inputs.single.message, 'What should I focus on next?');
    expect(repository.inputs.single.currentLatitude, 10.8231);
    expect(repository.inputs.single.currentLongitude, 106.6297);
    final detailMatch = router.routerDelegate.currentConfiguration.matches.last;
    expect(detailMatch, isA<ImperativeRouteMatch>());
    expect(
      (detailMatch as ImperativeRouteMatch).matches.uri.path,
      '/conversations/conversation-1',
    );
    expect(find.text('What should I focus on next?'), findsOneWidget);
  });
}

ConversationComposeBloc _bloc(IConversationRepository repository) =>
    ConversationComposeBloc(
      repository,
      _LocationManager(),
      AppLanguageManager()..updateLanguage('en'),
      const _ClientMessageIdGenerator(),
      'user-1',
    );

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(ConversationComposeBloc bloc) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.dark,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
        // The composer gates its send action on a resolved entitlement.
        BlocProvider<AuthBloc>(
          create: (_) => TestAuthBloc.withQuota(remaining: 1, limit: 1),
        ),
      ],
      child: const ConversationComposeScreen(),
    ),
  ),
);

Widget _routerHarness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.dark,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

final class _RecordingConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  final inputs = <CreateConversationInput>[];

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = IConversationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    inputs.add(input);
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }
}

final class _LocationManager implements ILocationManager {
  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async => LocationCoordinate(
    latitude: 10.8231,
    longitude: 106.6297,
    timestamp: DateTime.utc(2026, 9, 16),
  );

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

final class _ClientMessageIdGenerator implements IClientMessageIdGenerator {
  const _ClientMessageIdGenerator();

  @override
  String generate() => '550e8400-e29b-41d4-a716-446655440000';
}
