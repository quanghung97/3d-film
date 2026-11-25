import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/app_segmented_tabs.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/transit_orbit_detail_screen.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';

const _captureBoundaryKey = ValueKey<String>('upcomingTopics.captureBoundary');
const _viewports = <_CaptureViewport>[
  _CaptureViewport(width: 390, height: 844, name: '390x844'),
  _CaptureViewport(width: 320, height: 700, name: '320x700'),
];

void main() {
  setUpAll(_loadEvidenceFonts);

  for (final locale in ['en', 'vi']) {
    for (final viewport in _viewports) {
      testWidgets(
        'captures upcoming topic rotation and tab selection '
        '${viewport.name} $locale',
        (tester) =>
            _captureUpcomingTopics(tester, locale: locale, viewport: viewport),
      );
    }
  }
}

Future<void> _loadEvidenceFonts() async {
  for (final font in {
    'Lora': 'Lora-Variable.ttf',
    'Manjari': 'Manjari-Regular.ttf',
  }.entries) {
    final loader = FontLoader(font.key)
      ..addFont(
        File(
          'assets/fonts/${font.value}',
        ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
      );
    await loader.load();
  }
}

Future<void> _captureUpcomingTopics(
  WidgetTester tester, {
  required String locale,
  required _CaptureViewport viewport,
}) async {
  tester.view
    ..physicalSize = Size(viewport.width.toDouble(), viewport.height.toDouble())
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final event = _eventFor(locale);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _captureBoundaryKey,
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.vedic,
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: HomeTransitOrbitScope(
              sections: [event],
              child: Builder(
                builder: (context) => HomeTransitOrbit(
                  onViewDetailTopic: (selected, topicId) =>
                      Navigator.of(context).push(
                        TransitOrbitDetailScreen.route(
                          selected,
                          initialTopicId: topicId,
                        ),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _waitForImages(tester);

  final previewTitle = find.byKey(HomeKey.transitOrbitSectionTitle(event.id));
  final previewNarrative = find.byKey(
    HomeKey.transitOrbitSectionDescription(event.id),
  );
  expect(previewTitle, findsOneWidget);
  expect(previewNarrative, findsOneWidget);
  expect(tester.widget<Text>(previewTitle).data, event.topics.first.title);
  await _capture(tester, viewport, locale, 'home-preview-topic-career');

  await tester.pump(const Duration(seconds: 5));
  await tester.pump();
  expect(tester.widget<Text>(previewTitle).data, event.topics[1].title);
  await _capture(
    tester,
    viewport,
    locale,
    'home-preview-topic-relationships-5s',
  );

  await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pumpAndSettle();

  final tabs = find.byKey(HomeKey.transitOrbitDetailTopicTabs);
  final firstTab = find.byKey(
    HomeKey.transitOrbitDetailTopicTab(event.topics.first.topicId),
  );
  final secondTab = find.byKey(
    HomeKey.transitOrbitDetailTopicTab(event.topics[1].topicId),
  );
  final topicTitle = find.byKey(HomeKey.transitOrbitDetailTopicTitle);
  final topicNarrative = find.byKey(HomeKey.transitOrbitDetailTopicNarrative);
  expect(tabs, findsOneWidget);
  expect(firstTab, findsOneWidget);
  expect(secondTab, findsOneWidget);

  await tester.ensureVisible(secondTab);
  await tester.pumpAndSettle();
  expect(tester.widget<AppSegmentedTabs>(tabs).selectedIndex, 1);
  final relationshipTabArt = find.descendant(
    of: secondTab,
    matching: find.byType(Image),
  );
  expect(relationshipTabArt, findsOneWidget);
  expect(
    find.descendant(of: firstTab, matching: find.byType(Image)),
    findsNothing,
  );
  await _waitForImages(tester);
  expect(tester.widget<Text>(topicTitle).data, event.topics[1].title);
  expect(topicNarrative, findsOneWidget);
  await _capture(tester, viewport, locale, 'detail-relationships-selected');

  await tester.tap(firstTab);
  await tester.pumpAndSettle();
  expect(tester.widget<AppSegmentedTabs>(tabs).selectedIndex, 0);
  final careerTabArt = find.descendant(
    of: firstTab,
    matching: find.byType(Image),
  );
  expect(careerTabArt, findsOneWidget);
  expect(
    find.descendant(of: secondTab, matching: find.byType(Image)),
    findsNothing,
  );
  await _waitForImages(tester);
  expect(tester.widget<Text>(topicTitle).data, event.topics.first.title);
  await _capture(tester, viewport, locale, 'detail-career-selected');
  expect(tester.takeException(), isNull);
}

Future<void> _waitForImage(WidgetTester tester, Finder finder) async {
  final image = tester.widget<Image>(finder);
  final context = tester.element(finder);
  await tester.runAsync(() => precacheImage(image.image, context));
  await tester.pump();
}

Future<void> _waitForImages(WidgetTester tester) async {
  final images = find.byType(Image);
  final count = images.evaluate().length;
  for (var index = 0; index < count; index++) {
    await _waitForImage(tester, images.at(index));
  }
  await tester.pumpAndSettle();
}

TransitEvent _eventFor(String locale) {
  final isVietnamese = locale == 'vi';
  return TransitEvent(
    id: 'moon-topics',
    planet: AstrologyPlanet.moon,
    type: TransitEventType.nakshatraChange,
    sign: ZodiacSign.libra,
    nakshatra: 'Swati',
    occursAt: DateTime(2026, 12, 12, 9, 41),
    title: isVietnamese
        ? 'Một nhịp điệu mới trong các mối quan hệ'
        : 'A changing rhythm around relationships',
    description: isVietnamese
        ? 'Mặt Trăng đi qua Swati, giúp bạn buông những kỳ vọng cũ.'
        : 'The Moon enters Swati, loosening old expectations.',
    masterTitle: isVietnamese
        ? 'Chọn điều xứng đáng với sự chú tâm của bạn'
        : 'Choose what deserves your attention',
    house: 10,
    topics: [
      TransitEventTopic(
        topicId: 'career',
        label: isVietnamese ? 'Công việc' : 'Career',
        title: isVietnamese ? 'Hướng đi vững vàng hơn' : 'A steadier direction',
        narrative: isVietnamese
            ? 'Hãy chọn công việc tạo nên giá trị lâu dài. Những bước nhỏ và rõ ràng sẽ giúp nỗ lực của bạn được tin cậy.'
            : 'Choose work that compounds over time. Small, deliberate steps turn effort into trust.',
        chatQuestion: isVietnamese
            ? 'Tôi nên ưu tiên điều gì trong công việc?'
            : 'What should I prioritize at work?',
      ),
      TransitEventTopic(
        topicId: 'relationships',
        label: isVietnamese ? 'Tình cảm' : 'Relationships',
        title: isVietnamese ? 'Một kết nối chân thành' : 'An honest connection',
        narrative: isVietnamese
            ? 'Một cuộc trò chuyện thẳng thắn có thể làm dịu những giả định và tạo không gian cho sự cân bằng.'
            : 'A direct conversation can soften assumptions and make room for a more balanced partnership.',
        chatQuestion: isVietnamese
            ? 'Tôi nên mở lời thế nào với người ấy?'
            : 'How can I open up to my partner?',
      ),
    ],
    chatQuestions: [
      isVietnamese ? 'Tôi nên ưu tiên điều gì?' : 'What should I focus on?',
    ],
  );
}

Future<void> _capture(
  WidgetTester tester,
  _CaptureViewport viewport,
  String locale,
  String state,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_captureBoundaryKey),
  );
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();
    return bytes;
  });
  final now = DateTime.now();
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  final stamp =
      '${now.year}${twoDigits(now.month)}${twoDigits(now.day)}-'
      '${twoDigits(now.hour)}${twoDigits(now.minute)}${twoDigits(now.second)}-'
      '${now.millisecond.toString().padLeft(3, '0')}';
  final path =
      '../.ui-workspace/upcoming-topics/app_screenshots/'
      'upcoming-topics--$state--${viewport.name}--$locale--vedic--$stamp.png';
  final file = File(path);
  file.parent.createSync(recursive: true);
  if (file.existsSync()) {
    throw StateError('Refusing to overwrite existing screenshot: $path');
  }
  file.writeAsBytesSync(data!.buffer.asUint8List());
}

class _CaptureViewport {
  const _CaptureViewport({
    required this.width,
    required this.height,
    required this.name,
  });

  final int width;
  final int height;
  final String name;
}
