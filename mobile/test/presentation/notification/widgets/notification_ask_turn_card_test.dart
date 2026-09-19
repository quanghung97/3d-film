import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_ask_turn_card.dart';

void main() {
  testWidgets('renders an unread letter with its new-letter treatment', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final now = DateTime.now().toUtc();
    await tester.pumpWidget(_harness(_unreadTurn(now)));
    await tester.pump();

    final card = find.byKey(NotificationKey.turnItem('unread-turn'));
    final l10n = AppLocalizations.of(tester.element(card))!;

    expect(tester.getSize(card), const Size(350, 90));
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnMetadata('unread-turn')))
          .data,
      l10n.notificationNew,
    );
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnPreview('unread-turn')))
          .data,
      'Năng lượng sáng tạo dồi dào sẽ giúp bạn hoàn thành tốt các mục tiêu tài chính mới trong ...',
    );
    expect(
      find.byKey(NotificationKey.turnUnreadDot('unread-turn')),
      findsOneWidget,
    );
  });

  testWidgets('renders an opened letter with its elapsed-time treatment', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final now = DateTime.now().toUtc();
    await tester.pumpWidget(_harness(_openedTurn(now)));
    await tester.pump();

    final card = find.byKey(NotificationKey.turnItem('opened-turn'));
    final l10n = AppLocalizations.of(tester.element(card))!;

    // An opened letter is taller: it shows a third preview line.
    expect(tester.getSize(card), const Size(350, 105));
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnMetadata('opened-turn')))
          .data,
      l10n.notificationElapsedHours(5),
    );
    expect(
      tester
          .widget<Text>(find.byKey(NotificationKey.turnPreview('opened-turn')))
          .data,
      'Đêm nay Trăng tròn soi sáng các vấn đề về gia đình. Hãy dành thời gian để chăm sóc ngôi nhà và kết nối cảm xúc.',
    );
    expect(
      find.byKey(NotificationKey.turnUnreadDot('opened-turn')),
      findsNothing,
    );
  });

  testWidgets('reports taps so the owner can open the letter', (tester) async {
    _setFigmaViewport(tester);
    var taps = 0;
    await tester.pumpWidget(
      _harness(_unreadTurn(DateTime.now().toUtc()), onTap: () => taps++),
    );
    await tester.pump();

    await tester.tap(find.byKey(NotificationKey.turnItem('unread-turn')));
    await tester.pump();

    expect(taps, 1);
  });
}

AskTurnEntity _unreadTurn(DateTime now) => AskTurnEntity(
  id: 'unread-turn',
  sessionId: 'session-1',
  question: 'Tử vi hôm nay: Sư Tử',
  answer:
      'Năng lượng sáng tạo dồi dào sẽ giúp bạn hoàn thành tốt các mục tiêu tài chính mới trong ...',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  createdAt: now,
);

AskTurnEntity _openedTurn(DateTime now) => AskTurnEntity(
  id: 'opened-turn',
  sessionId: 'session-1',
  question: 'Trăng tròn tại cung Cự Giải',
  answer:
      'Đêm nay Trăng tròn soi sáng các vấn đề về gia đình. Hãy dành thời gian để chăm sóc ngôi nhà và kết nối cảm xúc.',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  createdAt: now.subtract(const Duration(hours: 5)),
  envelopeOpenedAt: now,
);

Widget _harness(AskTurnEntity turn, {VoidCallback? onTap}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        // The card fills its parent's width; the list gives it 350 via
        // horizontal padding, so the harness reproduces that constraint.
        child: SizedBox(
          width: 350,
          child: NotificationAskTurnCard(turn: turn, onTap: onTap ?? () {}),
        ),
      ),
    ),
  ),
);

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
