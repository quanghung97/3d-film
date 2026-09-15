import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_priest/ask_priest_screen.dart';
import 'package:lifelight/presentation/ask_priest/bloc/ask_priest_bloc.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';

void main() {
  testWidgets('renders the sacred letter composer with an empty counter', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(_askScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(AskPriestKey.screen), findsOneWidget);
    expect(find.byKey(AskPriestKey.questionField), findsOneWidget);
    expect(find.byKey(AskPriestKey.questionPlaceholder), findsOneWidget);
    expect(find.byKey(AskPriestKey.sendButton), findsOneWidget);
    expect(find.byKey(AskPriestKey.sendIcon), findsOneWidget);
    expect(
      tester.widget<Image>(find.byKey(AskPriestKey.sendIcon)).image,
      isA<AssetImage>(),
    );
    expect(find.byKey(AskPriestKey.cancelButton), findsOneWidget);
    expect(find.byKey(AskPriestKey.replyNote), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AskPriestKey.characterCounter)).data,
      '0 / 500 characters',
    );

    final counterContext = tester.element(
      find.byKey(AskPriestKey.characterCounter),
    );
    final counterStyle = tester
        .widget<Text>(find.byKey(AskPriestKey.characterCounter))
        .style!;
    expect(counterStyle.fontSize, counterContext.textTheme.body.text5.fontSize);
    expect(counterStyle.height, counterContext.textTheme.body.text5.height);

    final fieldContext = tester.element(find.byKey(AskPriestKey.questionField));
    final fieldStyle = tester
        .widget<TextField>(find.byKey(AskPriestKey.questionField))
        .style!;
    expect(fieldStyle.fontSize, fieldContext.textTheme.body.text4.fontSize);
    expect(fieldStyle.height, fieldContext.textTheme.body.text4.height);
  });

  testWidgets('limits the question to 500 characters and updates the counter', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(_askScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(AskPriestKey.questionField), 'a' * 500);
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(AskPriestKey.questionField),
    );
    expect(field.maxLength, 500);
    expect(field.controller!.text.length, 500);
    expect(
      tester.widget<Text>(find.byKey(AskPriestKey.characterCounter)).data,
      '500 / 500 characters',
    );
  });

  testWidgets('submits the entered letter through the compose BLoC', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final repository = _RecordingAskRepository();
    final bloc = AskPriestBloc(repository);
    addTearDown(bloc.close);
    await tester.pumpWidget(
      _harness(
        BlocProvider.value(value: bloc, child: const AskThePriestScreen()),
      ),
    );

    await tester.enterText(
      find.byKey(AskPriestKey.questionField),
      'What should I focus on?',
    );
    await tester.tap(find.byKey(AskPriestKey.sendButton));
    await tester.pump();

    expect(repository.submittedQuestion, 'What should I focus on?');
  });

  testWidgets('rejects a blank letter without submitting it', (tester) async {
    _setFigmaViewport(tester);
    final repository = _RecordingAskRepository();
    final bloc = AskPriestBloc(repository);
    addTearDown(bloc.close);
    await tester.pumpWidget(
      _harness(
        BlocProvider.value(value: bloc, child: const AskThePriestScreen()),
      ),
    );

    await tester.tap(find.byKey(AskPriestKey.sendButton));
    await tester.pump();

    final error = find.byKey(AskPriestKey.errorMessage);
    expect(error, findsOneWidget);
    expect(tester.widget<Text>(error).data, 'Question cannot be empty');
    expect(repository.submittedQuestion, isNull);
    await tester.pump(const Duration(seconds: 3));
  });
}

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

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

Widget _askScreen() => BlocProvider(
  create: (_) => AskPriestBloc(_RecordingAskRepository()),
  child: const AskThePriestScreen(),
);

final class _RecordingAskRepository implements IAskRepository {
  String? submittedQuestion;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) async {
    submittedQuestion = question;
    return AskTurnEntity(
      id: 'turn-1',
      sessionId: 'session-1',
      question: question,
      status: AskTurnStatus.pending,
      mode: AskMode.vedic,
      createdAt: DateTime.utc(2026, 9, 14),
    );
  }
}
