import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/ask_read_reply_screen.dart';
import 'package:lifelight/presentation/ask_read_reply/bloc/ask_read_reply_bloc.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';
import 'package:share_plus/share_plus.dart';
import 'package:share_plus_platform_interface/platform_interface/share_plus_platform.dart';

void main() {
  testWidgets('renders the inquiry, full reply, and reader actions', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = AskReadReplyBloc(_AskRepository())
      ..add(const AskReadReplyEvent.started('turn-1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc: bloc));
    await tester.pump();

    expect(find.byKey(AskReadReplyKey.screen), findsOneWidget);
    final background = tester.widget<Image>(
      find.byKey(AskReadReplyKey.background),
    );
    expect(background.fit, BoxFit.fill);
    expect(find.byKey(AskReadReplyKey.backgroundGlowOne), findsOneWidget);
    expect(find.byKey(AskReadReplyKey.backgroundGlowTwo), findsOneWidget);
    expect(find.byKey(AskReadReplyKey.inquiryCard), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AskReadReplyKey.question)).data,
      '“What should I focus on?”',
    );
    expect(find.byKey(AskReadReplyKey.replyCard), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AskReadReplyKey.answer)).data,
      'Focus on steady work.',
    );
    expect(find.byKey(AskReadReplyKey.reportButton), findsOneWidget);
    expect(find.byKey(AskReadReplyKey.shareButton), findsOneWidget);
  });

  testWidgets('shares the question and answer separated by a newline', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final sharePlatform = _RecordingSharePlatform();
    final bloc = AskReadReplyBloc(_AskRepository())
      ..add(const AskReadReplyEvent.started('turn-1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _harness(bloc: bloc, sharePlus: SharePlus.custom(sharePlatform)),
    );
    await tester.pump();

    await tester.tap(find.byKey(AskReadReplyKey.shareButton));
    await tester.pump();

    expect(
      sharePlatform.params?.text,
      'What should I focus on?\nFocus on steady work.',
    );
  });

  testWidgets('keeps reader actions visible above a notched safe area', (
    tester,
  ) async {
    _setNotchedViewport(tester);
    final bloc = AskReadReplyBloc(_AskRepository())
      ..add(const AskReadReplyEvent.started('turn-1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc: bloc));
    await tester.pump();

    final scrollBounds = tester.getRect(find.byKey(AskReadReplyKey.scrollable));
    final shareBounds = tester.getRect(find.byKey(AskReadReplyKey.shareButton));
    expect(shareBounds.bottom, lessThanOrEqualTo(scrollBounds.bottom));
  });
}

Widget _harness({required AskReadReplyBloc bloc, SharePlus? sharePlus}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 896),
      builder: (context, _) => MaterialApp(
        navigatorKey: rootNavigatorKey,
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: AskReadReplyScreen(sharePlus: sharePlus),
        ),
      ),
    );

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 896)
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
  });
}

void _setNotchedViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(430, 932)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 59, bottom: 34);
  addTearDown(() {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1
      ..padding = FakeViewPadding.zero;
  });
}

final _turn = AskTurnEntity(
  id: 'turn-1',
  sessionId: 'session-1',
  question: 'What should I focus on?',
  answer: 'Focus on steady work.',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  envelopeOpenedAt: DateTime.utc(2026, 9, 14, 9),
  answeredAt: DateTime.utc(2026, 9, 14, 8, 30),
  createdAt: DateTime.utc(2026, 9, 14, 8),
);

final class _AskRepository implements IAskRepository {
  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<AskTurnEntity> openTurn(String turnId) async => _turn;

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _RecordingSharePlatform extends SharePlatform {
  ShareParams? params;

  @override
  Future<ShareResult> share(ShareParams params) async {
    this.params = params;
    return const ShareResult('shared', ShareResultStatus.success);
  }
}
