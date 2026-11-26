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

  for (final capture in const <_TopicCapture>[
    (width: 320, height: 700, locale: 'vi'),
    (width: 390, height: 844, locale: 'vi'),
    (width: 390, height: 844, locale: 'ar'),
  ]) {
    testWidgets(
      'captures first, scrolled and selected tabs at ${capture.width}px ${capture.locale}',
      (tester) async {
        await _captureScrollableTopics(tester, capture: capture);
      },
    );
  }
}

typedef _TopicCapture = ({double width, double height, String locale});

Future<void> _captureScrollableTopics(
  WidgetTester tester, {
  required _TopicCapture capture,
}) async {
  tester.view
    ..physicalSize = Size(capture.width, capture.height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  const boundaryKey = ValueKey<String>(
    'transit-detail-scrollable-tabs.capture',
  );
  await _mountDetail(
    tester,
    boundaryKey: boundaryKey,
    locale: capture.locale,
    initialTopicId: 'relationships',
  );
  await _pumpRenderedFrame(tester);
  await _precacheVisibleImages(tester, boundaryKey);

  const tabsKey = HomeKey.transitOrbitDetailTopicTabs;
  final financeTabKey = HomeKey.transitOrbitDetailTopicTab('finance');
  final financeLabelKey = HomeKey.transitOrbitDetailTopicTabLabel('finance');
  expect(find.byKey(tabsKey), findsOneWidget);
  expect(find.byKey(financeTabKey), findsOneWidget);
  expect(find.byKey(financeLabelKey), findsOneWidget);
  final financeLabel = tester.widget<Text>(find.byKey(financeLabelKey));
  expect(financeLabel.maxLines, 2);
  expect(financeLabel.overflow, TextOverflow.ellipsis);
  expect(
    find.byKey(HomeKey.transitOrbitDetailTopicPreviousButton),
    findsNothing,
  );
  expect(find.byKey(HomeKey.transitOrbitDetailTopicNextButton), findsNothing);
  if (capture.locale == 'vi') {
    _expectTwoTabsAndPartialThird(tester);
  }
  await _captureState(
    tester,
    boundaryKey: boundaryKey,
    capture: capture,
    state: 'initial-row-two-tabs-and-peek',
  );

  if (capture.locale == 'ar') {
    await _mountDetail(
      tester,
      boundaryKey: boundaryKey,
      locale: capture.locale,
      initialTopicId: 'health',
    );
    await _pumpRenderedFrame(tester);
    await _precacheVisibleImages(tester, boundaryKey);
    await _captureState(
      tester,
      boundaryKey: boundaryKey,
      capture: capture,
      state: 'rtl-topic-opened-from-home',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    return;
  }

  await tester.drag(find.byKey(tabsKey), const Offset(-150, 0));
  await tester.pump(const Duration(milliseconds: 300));
  await _pumpRenderedFrame(tester);
  expect(tester.takeException(), isNull);
  await _captureState(
    tester,
    boundaryKey: boundaryKey,
    capture: capture,
    state: 'row-scrolled-to-later-topics',
  );

  final financeRect = tester.getRect(find.byKey(financeTabKey));
  final viewportRect = tester.getRect(find.byKey(tabsKey));
  expect(financeRect.left, greaterThanOrEqualTo(viewportRect.left));
  expect(financeRect.right, lessThanOrEqualTo(viewportRect.right));
  await tester.tap(find.byKey(financeTabKey));
  await tester.pump(const Duration(milliseconds: 300));
  await _pumpRenderedFrame(tester);
  expect(
    tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailTopicTitle)).data,
    _topicTitle(capture.locale, 'finance'),
  );
  expect(tester.takeException(), isNull);
  await _captureState(
    tester,
    boundaryKey: boundaryKey,
    capture: capture,
    state: 'later-topic-selected',
  );

  await _mountDetail(
    tester,
    boundaryKey: boundaryKey,
    locale: capture.locale,
    initialTopicId: 'health',
  );
  await _pumpRenderedFrame(tester);
  await _precacheVisibleImages(tester, boundaryKey);
  await _captureState(
    tester,
    boundaryKey: boundaryKey,
    capture: capture,
    state: 'topic-opened-from-home-preview',
  );

  await tester.pumpWidget(const SizedBox.shrink());
}

void _expectTwoTabsAndPartialThird(WidgetTester tester) {
  final viewport = tester.getRect(
    find.byKey(HomeKey.transitOrbitDetailTopicTabs),
  );
  final visibleFractions = <double>[];
  for (final topicId in const ['relationships', 'finance', 'weddings']) {
    final tab = tester.getRect(
      find.byKey(HomeKey.transitOrbitDetailTopicTab(topicId)),
    );
    final visibleWidth =
        (tab.right < viewport.right ? tab.right : viewport.right) -
        (tab.left > viewport.left ? tab.left : viewport.left);
    visibleFractions.add((visibleWidth / tab.width).clamp(0, 1));
  }

  expect(visibleFractions[0], closeTo(1, 0.01));
  expect(visibleFractions[1], closeTo(1, 0.01));
  expect(visibleFractions[2], inInclusiveRange(0.2, 0.5));
}

Future<void> _mountDetail(
  WidgetTester tester, {
  required Key boundaryKey,
  required String locale,
  required String initialTopicId,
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
            event: _topicEvent(locale),
            initialTopicId: initialTopicId,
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
    for (final provider in providers.take(4)) {
      await precacheImage(provider, root).timeout(const Duration(seconds: 5));
    }
  });
  for (var frame = 0; frame < 4; frame++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
}

Future<void> _captureState(
  WidgetTester tester, {
  required Key boundaryKey,
  required _TopicCapture capture,
  required String state,
}) async {
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      boundaryKey,
      screen: 'transit-detail-scrollable-tabs',
      state: state,
      locale: capture.locale,
      theme: 'vedic',
    ),
  );
}

TransitEventTopic _topic(String locale, String topicId) {
  final labels = locale == 'ar'
      ? const {
          'relationships': 'العلاقات والتواصل',
          'finance': 'المال والموارد المشتركة',
          'weddings': 'الزواج والارتباط',
          'health': 'الصحة والعادات اليومية',
          'work': 'العمل والاتجاه المهني',
        }
      : const {
          'relationships': 'Mối quan hệ và kết nối',
          'finance': 'Tài chính và nguồn lực chung',
          'weddings': 'Cưới hỏi và cam kết lâu dài',
          'health': 'Sức khỏe và thói quen hàng ngày',
          'work': 'Công việc và định hướng nghề nghiệp',
        };
  final titles = locale == 'ar'
      ? const {
          'relationships': 'تواصل هادئ وواضح',
          'finance': 'توازن أفضل للموارد المشتركة',
          'weddings': 'خطوات متأنية نحو الالتزام',
          'health': 'عادات يومية تدعم صحتك',
          'work': 'اتجاه أكثر وضوحًا في عملك',
        }
      : const {
          'relationships': 'Kết nối bình tĩnh và chân thành hơn',
          'finance': 'Cân bằng tốt hơn các nguồn lực chung',
          'weddings': 'Những bước vững vàng trong cam kết dài lâu',
          'health': 'Thói quen nhỏ giúp bạn chăm sóc sức khỏe',
          'work': 'Tìm hướng đi rõ ràng hơn trong công việc',
        };
  final narratives = locale == 'ar'
      ? const {
          'relationships': 'تساعدك الخطوات الصغيرة على بناء الثقة والانسجام.',
          'finance': 'ابدأ بمحادثة صريحة حول الأولويات والقرارات المقبلة.',
          'weddings': 'الحديث الهادئ يساعدكما على اتخاذ قرارات مشتركة.',
          'health': 'تمنحك العناية المنتظمة مساحة أكبر للراحة والتجدد.',
          'work': 'اختياراتك الصغيرة تفتح طريقًا أكثر وضوحًا إلى الأمام.',
        }
      : const {
          'relationships':
              'Những bước nhỏ giúp bạn xây dựng niềm tin và sự đồng điệu.',
          'finance':
              'Một cuộc trao đổi rõ ràng về ưu tiên giúp hai bạn cùng hướng tới quyết định phù hợp.',
          'weddings':
              'Cuộc trò chuyện chân thành giúp hai bạn vững vàng hơn trong cam kết dài lâu.',
          'health':
              'Sự đều đặn tạo thêm khoảng trống để nghỉ ngơi và hồi phục.',
          'work':
              'Những lựa chọn nhỏ giúp mở ra hướng đi rõ ràng hơn về phía trước.',
        };
  final questions = locale == 'ar'
      ? const {
          'relationships': 'كيف أحسّن تواصلي؟',
          'finance': 'ما الذي ينبغي أن أراجعه الآن؟',
          'weddings': 'ما الذي يساعدنا على الالتزام؟',
          'health': 'ما العادة التي أبدأ بها؟',
          'work': 'ما الخطوة التالية في عملي؟',
        }
      : const {
          'relationships': 'Tôi nên bắt đầu cuộc trò chuyện này thế nào?',
          'finance': 'Tôi nên xem xét điều gì trước tiên?',
          'weddings': 'Hai bạn nên trao đổi điều gì tiếp theo?',
          'health': 'Tôi nên bắt đầu từ thói quen nào?',
          'work': 'Bước tiếp theo tôi nên làm là gì?',
        };

  return TransitEventTopic(
    topicId: topicId,
    label: labels[topicId]!,
    title: titles[topicId]!,
    narrative: narratives[topicId]!,
    chatQuestion: questions[topicId]!,
  );
}

String _topicTitle(String locale, String topicId) =>
    _topic(locale, topicId).title;

TransitEvent _topicEvent(String locale) => TransitEvent(
  id: 'detail-scrollable-topic-tabs-evidence',
  planet: AstrologyPlanet.moon,
  type: TransitEventType.nakshatraChange,
  sign: ZodiacSign.libra,
  nakshatra: 'Swati',
  occursAt: DateTime(2026, 12, 12, 9, 41),
  title: 'A changing rhythm around shared priorities',
  description: 'The Moon enters Swati.',
  masterTitle: 'A clearer rhythm for shared priorities',
  topics: [
    for (final topicId in const [
      'relationships',
      'finance',
      'weddings',
      'health',
      'work',
    ])
      _topic(locale, topicId),
  ],
);
