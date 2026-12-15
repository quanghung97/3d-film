import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import '../../../support/test_auth_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/common/scaffold/home_scaffold.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';

import '../../../visual/ui_evidence_capture.dart';
import 'package:astara/domain/conversation/entities/send_message_input.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/conversation_ask_page.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_night_backdrop.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('Ask shows the new default questions and a docked composer', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_page()));

    final questions = [
      for (final id in [
        'guide.growthChapter',
        'guide.repeatingPattern',
        'guide.roughPatch',
      ])
        find.byKey(ConversationComposeKey.suggestionText(id)),
    ];
    for (final question in questions) {
      expect(question, findsOneWidget);
    }
    expect(questions.map((finder) => tester.widget<Text>(finder).data).toList(), [
      'Which chapter of my life holds the most growth and reward?',
      'I keep running into the same situation. What pattern am I meant to break?',
      "I've been in a rough patch. What will help me turn the corner?",
    ]);
    final positions = questions.map((finder) => tester.getTopLeft(finder).dy);
    expect(positions, orderedEquals(positions.toList()..sort()));
    for (final id in [
      'guide.textOrMeet',
      'guide.travelOrSave',
      'guide.exReturn',
    ]) {
      expect(
        find.byKey(ConversationComposeKey.suggestionText(id)),
        findsNothing,
      );
    }
    final style = tester.widget<Text>(questions.first).style!;
    expect(style.color, const Color(0xFFFFFFFF));
    expect(style.fontFamily, 'IBM Plex Mono');
    expect(style.height, closeTo(1.4, 0.001));
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    expect(tester.getRect(field), const Rect.fromLTWH(12, 760, 306, 52));
    expect(
      tester.getSize(find.byKey(ConversationComposeKey.askSend)),
      const Size.square(52),
    );
  });

  testWidgets('fits the Figma Sidebar viewport with the night backdrop', (
    tester,
  ) async {
    _viewport(tester);
    tester.view.padding = const FakeViewPadding(top: 44, bottom: 32);
    final auth = TestAuthBloc();
    addTearDown(auth.close);
    await tester.pumpWidget(
      _harness(
        RepaintBoundary(
          key: ConversationComposeKey.askEvidence,
          child: HomeScaffold(
            drawer: const Drawer(),
            edgeToEdge: true,
            selectedIndex: 2,
            onNavigationTap: (_) {},
            background: const ColoredBox(
              color: Colors.black,
              child: ConversationNightBackdrop(showAskStar: true),
            ),
            body: ConversationAskPage(
              hasUnreadReply: false,
              canAsk: true,
              permissionGate: const SizedBox.shrink(),
              onQuestionSubmitted: (_) => false,
              onHistory: () {},
              onSuggestions: () {},
              onBack: () {},
            ),
          ),
        ),
        auth: auth,
        scaffold: false,
      ),
    );
    final context = tester.element(
      find.byKey(ConversationComposeKey.askScreen),
    );
    await tester.runAsync(() async {
      for (final asset in [
        const AssetGenImage('assets/images/conversation_night.webp'),
        const AssetGenImage('assets/images/conversation_guide.webp'),
        Assets.images.conversationHistoryClock,
        Assets.icons.iconMessageStar,
      ]) {
        await precacheImage(asset.provider(), context);
      }
    });
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(ConversationComposeKey.askTitle)).dy,
      closeTo(360, 1),
    );
    expect(
      tester.getRect(find.byKey(ConversationComposeKey.askQuestionField)),
      const Rect.fromLTWH(12, 760, 306, 52),
    );
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        ConversationComposeKey.askEvidence,
        screen: 'sidebar-ask',
        state: 'after-empty',
        locale: 'en',
        theme: 'vedic',
      ),
    );
  });

  testWidgets(
    'shows authoritative remaining quota above the docked Ask field',
    (tester) async {
      _viewport(tester);
      final auth = TestAuthBloc.withQuota(remaining: 2, limit: 3);
      addTearDown(auth.close);
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: auth,
          child: _harness(_page(), auth: auth),
        ),
      );
      expect(find.byKey(ConversationComposeKey.askQuota), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
        '2/3 questions remaining today',
      );
      expect(
        tester.getRect(find.byKey(ConversationComposeKey.askQuota)).bottom,
        lessThan(
          tester
              .getRect(find.byKey(ConversationComposeKey.askQuestionField))
              .top,
        ),
      );
      auth.emit(
        AuthState.authenticated(
          auth.state.user!,
          paymentState: auth.state.paymentState!.copyWith(
            conversationQuota: auth.state.paymentState!.conversationQuota
                .copyWith(remaining: 0),
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
        'You’ve used all your questions for The Priest today',
      );
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: auth,
          child: _harness(
            _page(),
            locale: const Locale('vi'),
            textScale: 1.6,
            auth: auth,
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
        'Bạn đã hết lượt hỏi The Priest hôm nay',
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final limit in [0, 3]) {
    testWidgets('captures exhausted Free allowance $limit in Vietnamese', (
      tester,
    ) async {
      _viewport(tester);
      final auth = TestAuthBloc.withQuota(remaining: 0, limit: limit);
      addTearDown(auth.close);
      await tester.pumpWidget(
        _harness(
          RepaintBoundary(
            key: ConversationComposeKey.askEvidence,
            child: HomeScaffold(
              selectedIndex: 2,
              onNavigationTap: (_) {},
              background: Assets.images.conversationBackground.image(
                fit: BoxFit.cover,
              ),
              body: _page(),
            ),
          ),
          locale: const Locale('vi'),
          auth: auth,
        ),
      );
      final context = tester.element(
        find.byKey(ConversationComposeKey.askScreen),
      );
      await tester.runAsync(() async {
        await precacheImage(
          Assets.images.conversationBackground.provider(),
          context,
        );
        await precacheImage(
          Assets.images.conversationHistoryClock.provider(),
          context,
        );
      });
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
        limit == 0
            ? 'Nâng cấp Astara Pro để trò chuyện cùng The Priest và nhận lời dẫn dành riêng cho bạn.'
            : 'Bạn đã hết lượt hỏi The Priest hôm nay',
      );
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          ConversationComposeKey.askEvidence,
          screen: 'ask-quota',
          state: 'free-exhausted-limit-$limit',
          locale: 'vi',
          theme: 'vedic',
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final narrow in [false, true]) {
    testWidgets(
      'captures ready Ask ${narrow ? 'narrow VI large text' : 'reference shell'}',
      (tester) async {
        _viewport(tester);
        if (narrow) tester.view.physicalSize = const Size(320, 568);
        tester.view.padding = const FakeViewPadding(top: 44, bottom: 21);
        await tester.pumpWidget(
          _harness(
            RepaintBoundary(
              key: ConversationComposeKey.askEvidence,
              child: HomeScaffold(
                selectedIndex: 2,
                onNavigationTap: (_) {},
                background: Assets.images.conversationBackground.image(
                  fit: BoxFit.cover,
                ),
                body: _page(unread: narrow),
              ),
            ),
            locale: Locale(narrow ? 'vi' : 'en'),
            textScale: narrow ? 1.6 : 1,
          ),
        );
        final context = tester.element(
          find.byKey(ConversationComposeKey.askScreen),
        );
        await tester.runAsync(() async {
          await precacheImage(
            Assets.images.conversationBackground.provider(),
            context,
          );
          await precacheImage(
            Assets.images.conversationHistoryClock.provider(),
            context,
          );
        });
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            ConversationComposeKey.askEvidence,
            screen: 'ask-landing',
            state: narrow ? 'ready-unread-large-text' : 'ready',
            locale: narrow ? 'vi' : 'en',
            theme: 'vedic',
          ),
        );
        if (!narrow) {
          final titleRect = tester.getRect(
            find.byKey(ConversationComposeKey.askTitle),
          );
          expect(titleRect.center.dx, closeTo(195, 1));
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('submits typed text and rejects empty and overlong questions', (
    tester,
  ) async {
    _viewport(tester);
    final submitted = <String>[];
    bool record(String question) {
      submitted.add(question);
      return true;
    }

    await tester.pumpWidget(_harness(_page(onSubmit: record)));
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    final send = find.byKey(ConversationComposeKey.askSend);
    expect(field, findsOneWidget);
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    await tester.enterText(field, '   ');
    await tester.pump();
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    await tester.enterText(
      field,
      'a' * (SendMessageInput.maxMessageLength + 1),
    );
    await tester.pump();
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    await tester.enterText(field, 'What should I focus on?');
    await tester.pump();
    await tester.tap(send);
    expect(submitted, ['What should I focus on?']);
  });

  testWidgets('clears the question only after the submission is accepted', (
    tester,
  ) async {
    _viewport(tester);
    final submitted = <String>[];
    var accepted = false;
    await tester.pumpWidget(
      _harness(
        _page(
          onSubmit: (question) {
            submitted.add(question);
            return accepted;
          },
        ),
      ),
    );
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    final send = find.byKey(ConversationComposeKey.askSend);
    await tester.enterText(field, 'Ask me later');
    await tester.pump();
    await tester.tap(send);
    await tester.pump();
    expect(submitted, ['Ask me later']);
    expect(tester.widget<TextField>(field).controller!.text, 'Ask me later');

    accepted = true;
    await tester.tap(send);
    await tester.pump();
    expect(submitted, ['Ask me later', 'Ask me later']);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(tester.widget<IconButton>(send).onPressed, isNull);
  });

  testWidgets('retains text across permission denial and unread rebuilds', (
    tester,
  ) async {
    _viewport(tester);
    final submitted = <String>[];
    bool record(String question) {
      submitted.add(question);
      return true;
    }

    await tester.pumpWidget(_harness(_page(onSubmit: record)));
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    await tester.enterText(field, 'Keep my question');
    await tester.pumpWidget(
      _harness(_page(canAsk: false, unread: true, onSubmit: record)),
    );
    expect(field, findsNothing);
    expect(find.byKey(ConversationComposeKey.askHistoryBadge), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.askSuggestions), findsOneWidget);
    expect(submitted, isEmpty);
    await tester.pumpWidget(_harness(_page(onSubmit: record)));
    expect(
      tester.widget<TextField>(field).controller!.text,
      'Keep my question',
    );
    expect(find.byKey(ConversationComposeKey.askHistoryBadge), findsNothing);
  });

  testWidgets('history and suggestions remain actionable while denied', (
    tester,
  ) async {
    _viewport(tester);
    var histories = 0;
    var suggestions = 0;
    await tester.pumpWidget(
      _harness(
        ConversationAskPage(
          hasUnreadReply: true,
          canAsk: false,
          permissionGate: const SizedBox.shrink(),
          onQuestionSubmitted: (_) => false,
          onHistory: () => histories++,
          onSuggestions: () => suggestions++,
        ),
      ),
    );
    await tester.tap(find.byKey(ConversationComposeKey.askHistory));
    await tester.tap(find.byKey(ConversationComposeKey.askSuggestions));
    expect(histories, 1);
    expect(suggestions, 1);
    expect(
      tester.getCenter(find.byKey(ConversationComposeKey.askHistory)).dx,
      greaterThan(195),
    );
  });

  testWidgets(
    'shell background remains viewport stationary as keyboard opens',
    (tester) async {
      _viewport(tester);
      await tester.pumpWidget(
        _harness(
          RepaintBoundary(
            key: ConversationComposeKey.askEvidence,
            child: HomeScaffold(
              selectedIndex: 2,
              onNavigationTap: (_) {},
              background: Assets.images.conversationBackground.image(
                key: HomeKey.background,
                fit: BoxFit.cover,
              ),
              body: _page(),
            ),
          ),
          scaffold: false,
        ),
      );
      await tester.runAsync(() async {
        final context = tester.element(
          find.byKey(ConversationComposeKey.askScreen),
        );
        await precacheImage(
          Assets.images.conversationBackground.provider(),
          context,
        );
        await precacheImage(
          Assets.images.conversationHistoryClock.provider(),
          context,
        );
      });
      await tester.pump();
      final background = find.byKey(HomeKey.background);
      final before = tester.getRect(background);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          ConversationComposeKey.askEvidence,
          screen: 'ask-background',
          state: 'after-keyboard-closed',
          locale: 'en',
          theme: 'vedic',
        ),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pump();
      expect(tester.getRect(background), before);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          ConversationComposeKey.askEvidence,
          screen: 'ask-background',
          state: 'after-keyboard-inset-open',
          locale: 'en',
          theme: 'vedic',
        ),
      );
    },
  );

  testWidgets('accepted send and History dismiss field focus', (tester) async {
    _viewport(tester);
    var historyOpened = false;
    late FocusNode inputFocus;
    await tester.pumpWidget(
      _harness(
        ConversationAskPage(
          hasUnreadReply: false,
          canAsk: true,
          permissionGate: const SizedBox.shrink(),
          onQuestionSubmitted: (_) {
            return true;
          },
          onHistory: () {
            historyOpened = true;
          },
          onSuggestions: () {},
        ),
      ),
    );
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    await tester.enterText(field, 'A question');
    await tester.pump();
    inputFocus = FocusManager.instance.primaryFocus!;
    expect(inputFocus.hasFocus, isTrue);
    await tester.ensureVisible(find.byKey(ConversationComposeKey.askSend));
    tester
        .widget<IconButton>(find.byKey(ConversationComposeKey.askSend))
        .onPressed!();
    await tester.pump();
    expect(inputFocus.hasFocus, isFalse);
    await tester.enterText(field, 'Retain this draft');
    inputFocus = FocusManager.instance.primaryFocus!;
    tester
        .widget<IconButton>(find.byKey(ConversationComposeKey.askHistory))
        .onPressed!();
    await tester.pump();
    expect(inputFocus.hasFocus, isFalse);
    expect(historyOpened, isTrue);
    expect(
      tester.widget<TextField>(field).controller!.text,
      'Retain this draft',
    );
  });

  testWidgets('keyboard insets keep the question and send reachable', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_page()));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pump();
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    await tester.enterText(field, 'A keyboard question');
    await tester.ensureVisible(find.byKey(ConversationComposeKey.askSend));
    await tester.pump();
    expect(
      find.byKey(ConversationComposeKey.askSend).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'same mounted page retains text through narrow landscape wide and VI large text',
    (tester) async {
      _viewport(tester);
      final page = _page();
      await tester.pumpWidget(_harness(page));
      final field = find.byKey(ConversationComposeKey.askQuestionField);
      await tester.enterText(field, 'A persistent draft');
      for (final size in [
        const Size(320, 568),
        const Size(844, 390),
        const Size(1024, 768),
        const Size(390, 844),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          _harness(page, locale: const Locale('vi'), textScale: 1.6),
        );
        await tester.pump();
        expect(
          tester.widget<TextField>(field).controller!.text,
          'A persistent draft',
        );
        expect(tester.takeException(), isNull);
        expect(find.byKey(ConversationComposeKey.askHistory), findsOneWidget);
      }
    },
  );
}

ConversationAskPage _page({
  bool canAsk = true,
  bool unread = false,
  bool Function(String question)? onSubmit,
}) => ConversationAskPage(
  hasUnreadReply: unread,
  canAsk: canAsk,
  permissionGate: const SizedBox.shrink(),
  onQuestionSubmitted: onSubmit ?? (_) => false,
  onHistory: () {},
  onSuggestions: () {},
);
void _viewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(
  Widget page, {
  Locale locale = const Locale('en'),
  double textScale = 1,
  AuthBloc? auth,
  bool scaffold = true,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  minTextAdapt: true,
  autoRebuild: false,
  builder: (_, _) => MaterialApp(
    theme: AppTheme.vedic,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: auth == null
        ? BlocProvider<AuthBloc>(
            create: (_) => TestAuthBloc.withQuota(remaining: 2, limit: 3),
            child: scaffold ? Scaffold(body: page) : page,
          )
        : BlocProvider<AuthBloc>.value(
            value: auth,
            child: scaffold ? Scaffold(body: page) : page,
          ),
  ),
);
