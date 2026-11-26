import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/transit_orbit_detail_screen.dart';

import 'ui_evidence_capture.dart';

void main() {
  setUpAll(() async {
    await loadUiEvidenceFonts();
    if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;

    final arabicEvidenceFont = File('/System/Library/Fonts/SFArabic.ttf');
    if (arabicEvidenceFont.existsSync()) {
      await (FontLoader('UiArabicFallback')..addFont(
            arabicEvidenceFont.readAsBytes().then(
              (bytes) => bytes.buffer.asByteData(),
            ),
          ))
          .load();
    }
  });

  for (final capture in const <_CarouselCapture>[
    (width: 320.0, height: 700.0, locale: 'vi'),
    (width: 390.0, height: 844.0, locale: 'vi'),
    (width: 390.0, height: 844.0, locale: 'ar'),
  ]) {
    testWidgets(
      'captures the active carousel at ${capture.width.toInt()}px in ${capture.locale}',
      (tester) async {
        await _captureCarousel(
          tester,
          capture: capture,
          state: 'active-centered-with-neighbor-peeks',
        );
      },
    );
  }

  testWidgets('captures the next centered topic after a swipe', (tester) async {
    await _captureCarousel(
      tester,
      capture: (width: 390, height: 844, locale: 'vi'),
      state: 'next-topic-centered-after-swipe',
      swipeToNext: true,
    );
  });
}

typedef _CarouselCapture = ({double width, double height, String locale});

Future<void> _captureCarousel(
  WidgetTester tester, {
  required _CarouselCapture capture,
  required String state,
  bool swipeToNext = false,
}) async {
  tester.view
    ..physicalSize = Size(capture.width, capture.height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  const boundaryKey = ValueKey<String>('transit-detail-carousel.capture');
  final locale = Locale(capture.locale);
  final theme = capture.locale == 'ar'
      ? AppTheme.vedic.copyWith(
          textTheme: AppTheme.vedic.textTheme.apply(
            fontFamilyFallback: const ['UiArabicFallback'],
          ),
        )
      : AppTheme.vedic;

  await tester.pumpWidget(
    RepaintBoundary(
      key: boundaryKey,
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TransitOrbitDetailScreen(
            event: _carouselEvent(capture.locale),
            initialTopicId: 'finance',
            clock: () => DateTime(2026, 11, 25),
          ),
        ),
      ),
    ),
  );

  await tester.runAsync(() async {
    final context = tester.element(
      find.byKey(HomeKey.transitOrbitDetailTopicTabs),
    );
    await Future.wait([
      precacheImage(
        Assets.images.transitOrbit.backgroundMoon.provider(),
        context,
      ),
      precacheImage(Assets.images.transitOrbit.planetMoon.provider(), context),
      precacheImage(
        Assets.images.imageJournalButtonOrnateBg.provider(),
        context,
      ),
    ]);
  });
  await tester.pump();
  expect(find.byKey(HomeKey.transitOrbitDetailTopicTabs), findsOneWidget);
  expect(tester.takeException(), isNull);

  if (swipeToNext) {
    await tester.drag(
      find.byKey(HomeKey.transitOrbitDetailTopicTabs),
      const Offset(-260, 0),
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  await captureUiEvidence(
    tester,
    boundaryKey,
    screen: 'transit-detail-topic-carousel',
    state: state,
    locale: capture.locale,
    theme: 'vedic',
  );
  await tester.pumpWidget(const SizedBox.shrink());
}

TransitEvent _carouselEvent(String locale) {
  final topics = locale == 'ar'
      ? const [
          TransitEventTopic(
            topicId: 'relationships',
            label: 'العلاقات والتواصل',
            title: 'تواصل هادئ وواضح',
            narrative: 'تساعدك الخطوات الصغيرة على بناء الثقة والانسجام.',
            chatQuestion: 'كيف أحسّن تواصلي؟',
          ),
          TransitEventTopic(
            topicId: 'finance',
            label: 'المال والموارد المشتركة',
            title: 'توازن أفضل للموارد المشتركة',
            narrative: 'ابدأ بمحادثة صريحة حول الأولويات والقرارات المقبلة.',
            chatQuestion: 'ما الذي ينبغي أن أراجعه الآن؟',
          ),
          TransitEventTopic(
            topicId: 'health',
            label: 'الصحة والعادات اليومية',
            title: 'عادات يومية تدعم صحتك',
            narrative: 'تمنحك العناية المنتظمة مساحة أكبر للراحة والتجدد.',
            chatQuestion: 'ما العادة التي أبدأ بها؟',
          ),
        ]
      : const [
          TransitEventTopic(
            topicId: 'relationships',
            label: 'Mối quan hệ và kết nối',
            title: 'Kết nối bình tĩnh và chân thành hơn',
            narrative:
                'Những bước nhỏ giúp bạn xây dựng niềm tin và sự đồng điệu.',
            chatQuestion: 'Tôi nên bắt đầu cuộc trò chuyện này thế nào?',
          ),
          TransitEventTopic(
            topicId: 'finance',
            label: 'Tài chính và nguồn lực chung',
            title: 'Cân bằng tốt hơn các nguồn lực chung',
            narrative:
                'Một cuộc trao đổi rõ ràng về ưu tiên giúp bạn cùng hướng tới quyết định phù hợp.',
            chatQuestion: 'Tôi nên xem xét điều gì trước tiên?',
          ),
          TransitEventTopic(
            topicId: 'health',
            label: 'Sức khỏe và thói quen hàng ngày',
            title: 'Thói quen nhỏ giúp bạn chăm sóc sức khỏe',
            narrative:
                'Sự đều đặn tạo thêm khoảng trống để nghỉ ngơi và hồi phục.',
            chatQuestion: 'Tôi nên bắt đầu từ thói quen nào?',
          ),
        ];

  return TransitEvent(
    id: 'topic-carousel-evidence',
    planet: AstrologyPlanet.moon,
    type: TransitEventType.nakshatraChange,
    sign: ZodiacSign.libra,
    nakshatra: 'Swati',
    occursAt: DateTime(2026, 12, 12, 9, 41),
    title: 'A changing rhythm around shared priorities',
    description: 'The Moon enters Swati.',
    masterTitle: 'A clearer rhythm for shared priorities',
    topics: topics,
  );
}
