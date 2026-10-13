import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_card.dart';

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

    // Figma `1093:12046` with a two-line preview: 16 + 18 + 4 + 30 + 24.
    expect(tester.getSize(card).width, 350);
    expect(tester.getSize(card).height, closeTo(92, 0.1));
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

    // An opened letter is taller: it shows a third preview line (Figma
    // `1093:12083`: 16 + 18 + 4 + 45 + 24).
    expect(tester.getSize(card).width, 350);
    expect(tester.getSize(card).height, closeTo(107, 0.1));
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

  testWidgets(
    'scheduled notices display time since release rather than planning',
    (tester) async {
      _setFigmaViewport(tester);
      final now = DateTime.now().toUtc();
      await tester.pumpWidget(
        _harness(
          _openedTurn(now).copyWith(
            createdAt: now.subtract(const Duration(days: 7)),
            sentAt: now.subtract(const Duration(hours: 1)),
          ),
        ),
      );
      await tester.pump();
      final metadata = find.byKey(NotificationKey.turnMetadata('opened-turn'));
      final l10n = AppLocalizations.of(tester.element(metadata))!;
      expect(
        tester.widget<Text>(metadata).data,
        l10n.notificationElapsedHours(1),
      );
    },
  );

  testWidgets('uses a distinct envelope image per read state', (tester) async {
    // Regression: the previous single asset had the unread dot baked in, so a
    // read notice still showed a dot and an unread one showed two.
    _setFigmaViewport(tester);
    final now = DateTime.now().toUtc();

    await tester.pumpWidget(_harness(_unreadTurn(now)));
    await tester.pump();
    final unreadImage = tester.widget<Image>(
      find.descendant(
        of: find.byKey(NotificationKey.turnItem('unread-turn')),
        matching: find.byType(Image),
      ),
    );

    await tester.pumpWidget(_harness(_openedTurn(now)));
    await tester.pump();
    final openedImage = tester.widget<Image>(
      find.descendant(
        of: find.byKey(NotificationKey.turnItem('opened-turn')),
        matching: find.byType(Image),
      ),
    );

    expect(
      (unreadImage.image as AssetImage).assetName,
      isNot((openedImage.image as AssetImage).assetName),
    );
  });

  testWidgets('lays a letter out as a bare row on the notice board', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final now = DateTime.now().toUtc();
    await tester.pumpWidget(_harness(_unreadTurn(now)));
    await tester.pump();

    final origin = tester.getTopLeft(
      find.byKey(NotificationKey.turnItem('unread-turn')),
    );
    Offset at(Key key) => tester.getTopLeft(find.byKey(key)) - origin;

    // Figma `1093:12046`: padding 12/16/12/24, an 8px gap after the 36px
    // envelope, and a 4px gap between the title row and the preview.
    expect(at(NotificationKey.turnEnvelope('unread-turn')).dx, 12);
    expect(
      tester.getSize(find.byKey(NotificationKey.turnEnvelope('unread-turn'))),
      const Size(36, 28.86),
    );
    expect(at(NotificationKey.turnTitle('unread-turn')), const Offset(56, 16));
    // Figma `533:13286`: y = 38 (the 17.92px title line lays out at 18).
    expect(at(NotificationKey.turnPreview('unread-turn')).dy, closeTo(38, 0.1));
    expect(
      tester
              .getTopRight(
                find.byKey(NotificationKey.turnMetadata('unread-turn')),
              )
              .dx -
          origin.dx,
      338,
    );
    // The dot sits on the envelope's top-right corner (Figma `537:13396`).
    expect(
      at(NotificationKey.turnUnreadDot('unread-turn')) -
          at(NotificationKey.turnEnvelope('unread-turn')),
      offsetMoreOrLessEquals(const Offset(27, -2.568), epsilon: 0.01),
    );
  });

  testWidgets('separates letters with a bottom rule instead of a card', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final now = DateTime.now().toUtc();

    await tester.pumpWidget(_harness(_unreadTurn(now)));
    await tester.pump();
    final colors = tester
        .element(find.byKey(NotificationKey.turnItem('unread-turn')))
        .appColors;
    final unread = _decorationOf(tester, 'unread-turn');

    await tester.pumpWidget(_harness(_openedTurn(now)));
    await tester.pump();
    final opened = _decorationOf(tester, 'opened-turn');

    // Figma strokes `Stroke/stroke-color 3` on the bottom edge only: 1.5px
    // for an unread letter, 1px once opened. The card fill is hidden.
    expect(
      unread.border,
      Border(bottom: BorderSide(color: colors.stroke.strokeColor3, width: 1.5)),
    );
    expect(
      opened.border,
      Border(bottom: BorderSide(color: colors.stroke.strokeColor3)),
    );
    expect(unread.gradient, isNull);
    expect(unread.color, isNull);
    expect(unread.boxShadow, isNull);
  });

  testWidgets('colours the timestamp with the white-secondary token', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(_openedTurn(DateTime.now().toUtc())));
    await tester.pump();

    final metadata = find.byKey(NotificationKey.turnMetadata('opened-turn'));
    final colors = tester.element(metadata).appColors;

    // Figma binds `Text/tx-base-white secondary` (VariableID:363:12017).
    expect(
      tester.widget<Text>(metadata).style?.color,
      colors.text.base.whiteSecondary,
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

NotificationEntity _unreadTurn(DateTime now) => NotificationEntity(
  id: 'unread-turn',
  type: NotificationType.inspirational,
  title: 'Tử vi hôm nay: Sư Tử',
  body:
      'Năng lượng sáng tạo dồi dào sẽ giúp bạn hoàn thành tốt các mục tiêu tài chính mới trong ...',
  createdAt: now,
);

NotificationEntity _openedTurn(DateTime now) => NotificationEntity(
  id: 'opened-turn',
  type: NotificationType.inspirational,
  title: 'Trăng tròn tại cung Cự Giải',
  body:
      'Đêm nay Trăng tròn soi sáng các vấn đề về gia đình. Hãy dành thời gian để chăm sóc ngôi nhà và kết nối cảm xúc.',
  createdAt: now.subtract(const Duration(hours: 5)),
  readAt: now,
);

BoxDecoration _decorationOf(WidgetTester tester, String turnId) =>
    tester
            .widget<DecoratedBox>(
              find.byKey(NotificationKey.turnDivider(turnId)),
            )
            .decoration
        as BoxDecoration;

Widget _harness(NotificationEntity turn, {VoidCallback? onTap}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            // The card fills its parent's width; the list gives it 350 via
            // horizontal padding, so the harness reproduces that constraint.
            child: SizedBox(
              width: 350,
              child: NotificationCard(
                notification: turn,
                onTap: onTap ?? () {},
              ),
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
