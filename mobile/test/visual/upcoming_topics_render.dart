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
const _titleThreeLinesEvidenceDirectory =
    '../.ui-workspace/home-transit-title-three-lines/app_screenshots';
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
      testWidgets(
        'captures ellipsis for long Home title and story ${viewport.name} $locale',
        (tester) => _captureLongPreviewTruncation(
          tester,
          locale: locale,
          viewport: viewport,
        ),
      );
    }
  }
}

Future<void> _captureLongPreviewTruncation(
  WidgetTester tester, {
  required String locale,
  required _CaptureViewport viewport,
}) async {
  tester.view
    ..physicalSize = Size(viewport.width.toDouble(), viewport.height.toDouble())
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final event = _eventFor(locale, longPreview: true);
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
              child: const HomeTransitOrbit(),
            ),
          ),
        ),
      ),
    ),
  );
  await _waitForImages(tester, settle: false);
  await tester.pump();

  await _pumpInFrames(tester, const Duration(milliseconds: 300));
  final previewTitle = find.byKey(HomeKey.transitOrbitSectionTitle(event.id));
  final previewStory = find.byKey(
    HomeKey.transitOrbitSectionTopicStoryText(event.id),
  );
  expect(previewTitle, findsOneWidget);
  expect(previewStory, findsOneWidget);
  expect(tester.widget<Text>(previewTitle).data, event.masterTitle);
  expect(tester.widget<Text>(previewTitle).maxLines, 3);
  expect(tester.widget<Text>(previewTitle).overflow, TextOverflow.ellipsis);
  await _capture(
    tester,
    viewport,
    locale,
    'after-long-title-focused-blur-fade-0.3s',
  );

  await _pumpInFrames(tester, const Duration(milliseconds: 300));
  expect(tester.widget<Text>(previewTitle).data, event.masterTitle);
  expect(tester.widget<Text>(previewTitle).maxLines, 3);
  expect(tester.widget<Text>(previewTitle).overflow, TextOverflow.ellipsis);
  await _capture(tester, viewport, locale, 'long-title-ellipsis-settled-0.6s');

  await _pumpInFrames(tester, const Duration(milliseconds: 1600));
  final completeStory = tester
      .widget<RichText>(previewStory)
      .text
      .toPlainText();
  expect(completeStory, event.topics.first.title);
  expect(tester.widget<RichText>(previewStory).maxLines, 3);
  expect(tester.widget<RichText>(previewStory).overflow, TextOverflow.ellipsis);
  _expectTitleAndStoryDoNotOverlap(tester, previewTitle, previewStory);
  await _capture(
    tester,
    viewport,
    locale,
    'long-title-three-lines-story-visible',
    outputDirectory: locale == 'vi' ? _titleThreeLinesEvidenceDirectory : null,
  );

  await _pumpInFrames(tester, const Duration(milliseconds: 3849));
  expect(
    tester.widget<RichText>(previewStory).text.toPlainText(),
    event.topics.first.title,
  );
  await _capture(tester, viewport, locale, 'long-story-ellipsis-hold-6.049s');

  await tester.pump(const Duration(milliseconds: 1));
  await _pumpInFrames(tester, const Duration(milliseconds: 225));
  await _capture(
    tester,
    viewport,
    locale,
    'after-long-story-dissolve-midpoint',
  );
  await _pumpInFrames(tester, const Duration(milliseconds: 225));
  await tester.pump(const Duration(milliseconds: 16));
  await tester.pump(const Duration(milliseconds: 50));
  expect(
    tester.widget<RichText>(previewStory).text.toPlainText(),
    isEmpty,
    reason: 'the next topic begins at the fixed 6.5-second cycle',
  );
  expect(tester.widget<Text>(previewTitle).data, event.masterTitle);
  expect(tester.widget<Text>(previewTitle).maxLines, 3);
  await _capture(
    tester,
    viewport,
    locale,
    'after-long-next-topic-title-retained-6.566s',
  );
  expect(tester.takeException(), isNull);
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
  final firstTopicPrefix = locale == 'vi' ? 'Hướng đi' : 'A steadier';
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
  await _waitForImages(tester, settle: false);
  await tester.pump();

  final previewTitle = find.byKey(HomeKey.transitOrbitSectionTitle(event.id));
  final previewNarrative = find.byKey(
    HomeKey.transitOrbitSectionTopicStoryText(event.id),
  );
  expect(previewTitle, findsOneWidget);
  expect(previewNarrative, findsOneWidget);
  expect(tester.widget<Text>(previewTitle).data, event.masterTitle);
  expect(
    tester.widget<RichText>(previewNarrative).text.toPlainText(),
    isEmpty,
    reason: 'the story waits through its intro delay',
  );
  await tester.pump(const Duration(milliseconds: 300));
  await _capture(
    tester,
    viewport,
    locale,
    'after-short-title-focused-blur-fade-0.3s',
  );

  await tester.pump(const Duration(milliseconds: 1000));
  expect(tester.widget<Text>(previewTitle).data, event.masterTitle);
  final streamingStory = tester
      .widget<RichText>(previewNarrative)
      .text
      .toPlainText();
  expect(streamingStory, isNotEmpty);
  expect(streamingStory, startsWith(firstTopicPrefix));
  expect(streamingStory, isNot(event.topics.first.title));
  await _capture(tester, viewport, locale, 'home-preview-career-stream-1.3s');

  await tester.pump(const Duration(milliseconds: 900));
  expect(
    tester.widget<RichText>(previewNarrative).text.toPlainText(),
    event.topics.first.title,
  );
  _expectTitleAndStoryDoNotOverlap(tester, previewTitle, previewNarrative);
  await _capture(
    tester,
    viewport,
    locale,
    'short-title-three-line-limit-story-visible',
    outputDirectory: locale == 'vi' ? _titleThreeLinesEvidenceDirectory : null,
  );

  await _pumpInFrames(
    tester,
    const Duration(milliseconds: 3849),
    frame: const Duration(milliseconds: 50),
  );
  await _capture(tester, viewport, locale, 'home-preview-career-hold-6.049s');
  await tester.pump(const Duration(milliseconds: 1));
  await _pumpInFrames(tester, const Duration(milliseconds: 225));
  await _capture(
    tester,
    viewport,
    locale,
    'after-short-story-dissolve-midpoint',
  );
  await _pumpInFrames(tester, const Duration(milliseconds: 225));
  await tester.pump(const Duration(milliseconds: 16));
  await tester.pump(const Duration(milliseconds: 50));
  expect(
    tester.widget<RichText>(previewNarrative).text.toPlainText(),
    isEmpty,
    reason: 'the next topic starts its own story intro',
  );
  final titleFade = find.byKey(HomeKey.transitOrbitSectionTitleFade(event.id));
  expect(tester.widget<Opacity>(titleFade).opacity, 1);
  await _capture(
    tester,
    viewport,
    locale,
    'after-short-next-topic-title-retained-6.566s',
  );
  await tester.pump(const Duration(milliseconds: 1300));
  final nextStreamingStory = tester
      .widget<RichText>(previewNarrative)
      .text
      .toPlainText();
  expect(nextStreamingStory, isNotEmpty);
  expect(nextStreamingStory, isNot(event.topics[1].title));
  await _capture(
    tester,
    viewport,
    locale,
    'home-preview-relationships-stream-1.3s',
  );
  await _pumpInFrames(
    tester,
    const Duration(milliseconds: 4909),
    frame: const Duration(milliseconds: 50),
  );
  expect(
    tester.widget<RichText>(previewNarrative).text.toPlainText(),
    event.topics[1].title,
  );
  expect(tester.widget<Opacity>(titleFade).opacity, 1);
  await _capture(
    tester,
    viewport,
    locale,
    'after-later-topic-story-dissolve-title-clear-12.775s',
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

Future<void> _pumpInFrames(
  WidgetTester tester,
  Duration duration, {
  Duration frame = const Duration(milliseconds: 16),
}) async {
  var elapsed = Duration.zero;
  while (elapsed < duration) {
    final remaining = duration - elapsed;
    final step = remaining < frame ? remaining : frame;
    await tester.pump(step);
    elapsed += step;
  }
}

Future<void> _waitForImages(WidgetTester tester, {bool settle = true}) async {
  final images = find.byType(Image);
  final count = images.evaluate().length;
  for (var index = 0; index < count; index++) {
    await _waitForImage(tester, images.at(index));
  }
  if (settle) await tester.pumpAndSettle();
}

TransitEvent _eventFor(String locale, {bool longPreview = false}) {
  final isVietnamese = locale == 'vi';
  final masterTitle = longPreview
      ? isVietnamese
            ? 'Mặt Trăng mở ra một hướng đi vững vàng khi bạn dành sự chú tâm cho những lựa chọn chân thành, những cuộc trò chuyện sâu sắc, và cuối cùng tìm thấy TÍN HIỆU CUỐI'
            : 'The Moon opens a steadier path as you give your attention to honest choices, thoughtful conversations, gentle repairs, and finally discover the CLOSING SIGNAL'
      : isVietnamese
      ? 'Chọn điều xứng đáng với sự chú tâm của bạn'
      : 'Choose what deserves your attention';
  final firstTopicTitle = longPreview
      ? isVietnamese
            ? 'MỞ ĐẦU là một nhịp chậm để lắng nghe những điều quan trọng. ${List.filled(24, 'Bước nhỏ và rõ ràng tạo nên sự tin cậy lâu dài.').join(' ')} CÂU CHUYỆN CUỐI'
            : 'OPENING STORY starts with a steady breath. ${List.filled(24, 'Small deliberate choices create trust over time.').join(' ')} CLOSING STORY'
      : isVietnamese
      ? 'Hướng đi vững vàng hơn'
      : 'A steadier direction';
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
    masterTitle: masterTitle,
    house: 10,
    topics: [
      TransitEventTopic(
        topicId: 'career',
        label: isVietnamese ? 'Công việc' : 'Career',
        title: firstTopicTitle,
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
  String state, {
  String? outputDirectory,
}) async {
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
      '${outputDirectory ?? '../.ui-workspace/home-title-once/app_screenshots'}/'
      'home-transit-preview--$state--${viewport.name}--$locale--vedic--$stamp.png';
  final file = File(path);
  file.parent.createSync(recursive: true);
  if (file.existsSync()) {
    throw StateError('Refusing to overwrite existing screenshot: $path');
  }
  file.writeAsBytesSync(data!.buffer.asUint8List());
}

void _expectTitleAndStoryDoNotOverlap(
  WidgetTester tester,
  Finder title,
  Finder story,
) {
  final titleRect = tester.getRect(title);
  final storyRect = tester.getRect(story);
  expect(titleRect.bottom, lessThanOrEqualTo(storyRect.top));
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
