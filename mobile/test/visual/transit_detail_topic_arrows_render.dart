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

  testWidgets('captures first, middle and last arrow states', (tester) async {
    const boundaryKey = ValueKey<String>('transit-detail-arrows.capture');
    final view = tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 700);
    addTearDown(view.reset);

    await _mountDetail(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      selectedTopicId: 'relationships',
    );
    await _pumpRenderedFrame(tester);
    await _precacheVisibleImages(tester, boundaryKey);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      state: 'first-topic-arrows',
    );

    await _tapArrow(tester, HomeKey.transitOrbitDetailTopicNextButton);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      state: 'middle-topic-arrows',
    );
    await _tapArrow(tester, HomeKey.transitOrbitDetailTopicNextButton);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      state: 'last-topic-arrows',
    );

    view.physicalSize = const Size(390, 844);
    await _pumpRenderedFrame(tester);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      state: 'last-topic-arrows',
    );
    await _tapArrow(tester, HomeKey.transitOrbitDetailTopicPreviousButton);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      state: 'middle-topic-arrows',
    );
    await _tapArrow(tester, HomeKey.transitOrbitDetailTopicPreviousButton);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      state: 'first-topic-arrows',
    );

    await _mountDetail(
      tester,
      boundaryKey: boundaryKey,
      locale: 'ar',
      selectedTopicId: 'relationships',
    );
    await _pumpRenderedFrame(tester);
    await _precacheVisibleImages(tester, boundaryKey);
    await _tapArrow(tester, HomeKey.transitOrbitDetailTopicNextButton);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      locale: 'ar',
      state: 'middle-topic-arrows',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('captures arrow press and settled states at phone widths', (
    tester,
  ) async {
    const boundaryKey = ValueKey<String>('transit-detail-arrows.capture');
    final view = tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 700);
    addTearDown(view.reset);

    await _mountDetail(
      tester,
      boundaryKey: boundaryKey,
      locale: 'vi',
      selectedTopicId: 'finance',
    );
    await _pumpRenderedFrame(tester);
    await _precacheVisibleImages(tester, boundaryKey);
    await _capturePressAndIdle(tester, boundaryKey: boundaryKey, locale: 'vi');

    view.physicalSize = const Size(390, 844);
    await _pumpRenderedFrame(tester);
    await _capturePressAndIdle(tester, boundaryKey: boundaryKey, locale: 'vi');

    await _mountDetail(
      tester,
      boundaryKey: boundaryKey,
      locale: 'ar',
      selectedTopicId: 'finance',
    );
    await _pumpRenderedFrame(tester);
    await _precacheVisibleImages(tester, boundaryKey);
    await _capturePressAndIdle(tester, boundaryKey: boundaryKey, locale: 'ar');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<void> _mountDetail(
  WidgetTester tester, {
  required Key boundaryKey,
  required String locale,
  required String selectedTopicId,
}) async {
  final theme = locale == 'ar'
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
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TransitOrbitDetailScreen(
            event: _carouselEvent(locale),
            initialTopicId: selectedTopicId,
            clock: () => DateTime(2026, 11, 25),
          ),
        ),
      ),
    ),
  );
}

Future<void> _pumpRenderedFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  expect(tester.takeException(), isNull);
}

Future<void> _precacheVisibleImages(
  WidgetTester tester,
  Key boundaryKey,
) async {
  for (var frame = 0; frame < 4; frame++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
  await tester.runAsync(() async {
    final root = tester.element(find.byKey(boundaryKey));
    final providers = <ImageProvider>{};
    void visit(Element element) {
      if (element.widget case final Image image) providers.add(image.image);
      element.visitChildren(visit);
    }

    visit(root);
    for (final provider in providers) {
      await precacheImage(provider, root).timeout(const Duration(seconds: 5));
    }
  });
  for (var frame = 0; frame < 4; frame++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
}

Future<void> _tapArrow(WidgetTester tester, Key arrowKey) async {
  expect(find.byKey(arrowKey), findsOneWidget);
  await tester.tap(find.byKey(arrowKey));
  await _pumpRenderedFrame(tester);
}

Future<void> _captureState(
  WidgetTester tester, {
  required Key boundaryKey,
  required String locale,
  required String state,
}) async {
  expect(find.byKey(HomeKey.transitOrbitDetailTopicTabs), findsOneWidget);
  expect(
    find.byKey(HomeKey.transitOrbitDetailTopicPreviousSlot),
    findsOneWidget,
  );
  expect(find.byKey(HomeKey.transitOrbitDetailTopicNextSlot), findsOneWidget);
  expect(
    find.byKey(HomeKey.transitOrbitDetailTopicPreviousButton),
    state == 'first-topic-arrows' ? findsNothing : findsOneWidget,
  );
  expect(
    find.byKey(HomeKey.transitOrbitDetailTopicNextButton),
    state == 'last-topic-arrows' ? findsNothing : findsOneWidget,
  );
  expect(tester.takeException(), isNull);

  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      boundaryKey,
      screen: 'transit-detail-topic-arrows',
      state: state,
      locale: locale,
      theme: 'vedic',
    ),
  );
}

Future<void> _capturePressAndIdle(
  WidgetTester tester, {
  required Key boundaryKey,
  required String locale,
}) async {
  final nextArrow = find.byKey(HomeKey.transitOrbitDetailTopicNextButton);
  expect(nextArrow, findsOneWidget);
  await _captureState(
    tester,
    boundaryKey: boundaryKey,
    locale: locale,
    state: 'middle-topic-arrow-idle',
  );
  final gesture = await tester.startGesture(tester.getCenter(nextArrow));
  await tester.pump(const Duration(milliseconds: 120));
  await _captureState(
    tester,
    boundaryKey: boundaryKey,
    locale: locale,
    state: 'middle-topic-arrow-pressed',
  );

  await gesture.cancel();
  await tester.pump(const Duration(milliseconds: 700));
  await _captureState(
    tester,
    boundaryKey: boundaryKey,
    locale: locale,
    state: 'middle-topic-arrow-idle',
  );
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
