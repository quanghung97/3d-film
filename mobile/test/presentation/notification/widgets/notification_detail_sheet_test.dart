import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_detail_sheet.dart';

void main() {
  testWidgets('renders the notification title and body on the sheet', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(_notification()));
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(NotificationKey.detailTitle)).data,
      'Tử vi hôm nay: Sư Tử',
    );
    expect(
      tester.widget<Text>(find.byKey(NotificationKey.detailBody)).data,
      'Hôm nay, vũ trụ mở ra một cánh cổng năng lượng vô cùng dồi dào.',
    );
  });

  testWidgets('shows the localized ribbon banner label', (tester) async {
    final handle = tester.ensureSemantics();
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(_notification()));
    await tester.pump();

    final banner = find.byKey(NotificationKey.detailBanner);
    final l10n = AppLocalizations.of(tester.element(banner))!;

    expect(find.byKey(NotificationKey.detailBannerLabel), findsOneWidget);
    expect(
      tester.getSemantics(banner).label,
      l10n.notificationDetailBannerLabel,
    );
    handle.dispose();
  });

  testWidgets('translates the ribbon banner label in Vietnamese', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _setFigmaViewport(tester);
    await tester.pumpWidget(
      _harness(_notification(), locale: const Locale('vi')),
    );
    await tester.pump();

    final banner = find.byKey(NotificationKey.detailBanner);
    final l10n = AppLocalizations.of(tester.element(banner))!;

    expect(l10n.notificationDetailBannerLabel, isNot('Notice detail'));
    expect(tester.getSemantics(banner).label, 'Chi tiết thông báo');
    handle.dispose();
  });

  testWidgets('occupies 0.9 of the available height', (tester) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(_notification()));
    await tester.pump();

    final sheetHeight = tester
        .getSize(find.byKey(NotificationKey.detailSheet))
        .height;

    expect(sheetHeight, moreOrLessEquals(844 * 0.9, epsilon: 1));
  });

  testWidgets('scrolls a body that overflows the sheet', (tester) async {
    _setFigmaViewport(tester);
    // Repeated so the body is unambiguously taller than the sheet: the Figma
    // document (537:13671) overruns its own frame, so overflow is the norm.
    await tester.pumpWidget(_harness(_notification(body: _longBody * 3)));
    await tester.pump();

    final scrollable = find.byKey(NotificationKey.detailScrollable);
    expect(scrollable, findsOneWidget);
    expect(
      tester.widget<SingleChildScrollView>(scrollable).physics,
      isA<ClampingScrollPhysics>(),
    );
    final bannerTop = tester
        .getTopLeft(find.byKey(NotificationKey.detailBanner))
        .dy;

    final before = tester.getTopLeft(find.byKey(NotificationKey.detailBody)).dy;
    await tester.drag(scrollable, const Offset(0, -220));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byKey(NotificationKey.detailBanner)).dy,
      moreOrLessEquals(bannerTop, epsilon: 1),
    );
    expect(
      tester.getTopLeft(find.byKey(NotificationKey.detailBody)).dy,
      lessThan(before),
    );
  });

  testWidgets('close dismisses the sheet with no navigation intent', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(
      _harness(
        _notification(),
        home: const Scaffold(key: NotificationKey.screen),
      ),
    );
    Object? result = 'waiting';
    unawaited(
      showModalBottomSheet<Object?>(
        context: tester.element(find.byKey(NotificationKey.screen)),
        builder: (_) => NotificationDetailSheet(notification: _notification()),
      ).then((value) => result = value),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NotificationKey.detailCloseButton));
    await tester.pumpAndSettle();
    expect(find.byKey(NotificationKey.detailSheet), findsNothing);
    expect(find.byKey(NotificationKey.screen), findsOneWidget);
    expect(result, isNull);
  });
}

const _longBody =
    'Hôm nay, vũ trụ mở ra một cánh cổng năng lượng vô cùng dồi dào cho các Sư '
    'Tử. Mặt Trời, hành tinh chủ quản của bạn, đang tạo những góc chiếu hài '
    'hòa, thúc đẩy lòng kiêu hãnh và khao khát khẳng định bản thân. Bạn tràn '
    'đầy năng lượng sáng tạo và có sức hút tự nhiên mạnh mẽ trước đám đông. '
    'Hãy tận dụng thời gian này để tỏa sáng. Ý tưởng độc đáo nảy sinh từ đầu '
    'ngày giúp bạn giải quyết triệt để các khúc mắc cũ. Khả năng lãnh đạo bẩm '
    'sinh của bạn được ban lãnh đạo đánh giá cao. Về tài chính, đây là thời '
    'điểm vàng để ký kết các thỏa thuận mới hoặc thực hiện đầu tư dài hạn.';

NotificationEntity _notification({String? body}) => NotificationEntity(
  id: 'notification-1',
  type: NotificationType.inspirational,
  title: 'Tử vi hôm nay: Sư Tử',
  body:
      body ?? 'Hôm nay, vũ trụ mở ra một cánh cổng năng lượng vô cùng dồi dào.',
  createdAt: DateTime.utc(2026, 9, 19, 9, 41),
);

Widget _harness(
  NotificationEntity notification, {
  Widget? home,
  Locale locale = const Locale('en'),
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home:
        home ??
        Scaffold(body: NotificationDetailSheet(notification: notification)),
  ),
);

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
