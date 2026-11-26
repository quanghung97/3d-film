import 'dart:ui' show Tristate;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/transit_narrative_window.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/transit_orbit_detail_screen.dart';
import 'package:astara/presentation/nav_home/widgets/transit_detail/transit_detail_rahu_art.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:astara_markdown/astara_markdown.dart';

import '../../support/markdown_contrast.dart';
import '../../visual/ui_evidence_capture.dart';
import 'support/home_markdown_fixture.dart';

void main() {
  setUpAll(() async {
    await loadUiEvidenceFonts();
    if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
    for (final (family, asset) in const [
      (
        'packages/astara_markdown/JetBrainsMono',
        'packages/astara_markdown/lib/fonts/JetBrainsMono-Regular.ttf',
      ),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  final moon = TransitEvent(
    id: 'moon-1',
    planet: AstrologyPlanet.moon,
    type: TransitEventType.nakshatraChange,
    sign: ZodiacSign.libra,
    nakshatra: 'Swati',
    occursAt: DateTime(2026, 3, 12, 9, 41),
    title: 'A changing rhythm around marriage',
    description:
        'The Moon enters Swati, loosening old expectations around '
        'commitment and the promises you keep.',
  );
  final mars = TransitEvent(
    id: 'mars-1',
    planet: AstrologyPlanet.mars,
    type: TransitEventType.signChange,
    sign: ZodiacSign.leo,
    nakshatra: 'Magha',
    occursAt: DateTime(2026, 3, 20, 18),
    title: 'Courage to finish what you started',
    description: 'Mars enters Leo.',
  );

  group('detail screen', () {
    testWidgets('reading viewport clears Android navigation buttons', (
      tester,
    ) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7, 21));
      tester.view.padding = const FakeViewPadding(bottom: 144);
      tester.view.viewPadding = const FakeViewPadding(bottom: 144);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await tester.pump();
      final height =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        tester.getRect(find.byKey(HomeKey.transitOrbitDetailScrollable)).bottom,
        lessThanOrEqualTo(height - 144 / tester.view.devicePixelRatio),
      );
    });
    testWidgets('shows the date, countdown, headline and full reading', (
      tester,
    ) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7, 21));
      if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
        await tester.runAsync(() async {
          final context = tester.element(find.byKey(_homeMarkdownEvidence));
          await Future.wait([
            precacheImage(
              Assets.images.transitOrbit.backgroundMoon.provider(),
              context,
            ),
            precacheImage(
              Assets.images.transitOrbit.planetMoon.provider(),
              context,
            ),
          ]);
        });
        await tester.pumpAndSettle();
      }
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _homeMarkdownEvidence,
          screen: 'home-upcoming-transit-detail',
          state: const String.fromEnvironment(
            'UI_EVIDENCE_STATE',
            defaultValue: 'after-period-label-removal',
          ),
          locale: 'en',
          theme: 'vedic',
        ),
      );

      expect(find.byKey(HomeKey.transitOrbitDetail), findsOne);
      expect(find.byKey(HomeKey.transitOrbitDetailBack), findsOne);
      expect(find.byKey(HomeKey.transitOrbitDetailPeriod), findsNothing);
      expect(_text(tester, HomeKey.transitOrbitDetailMonth), 'Mar');
      expect(_text(tester, HomeKey.transitOrbitDetailDays), '12');
      expect(
        _text(tester, HomeKey.transitOrbitDetailCountdown),
        'Active next 5 days',
      );
      expect(_text(tester, HomeKey.transitOrbitDetailTitle), moon.title);
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailDescription),
            )
            .data,
        moon.description,
      );
      expect(
        _text(tester, HomeKey.transitOrbitDetailAskTitle),
        'Ask about this transit',
      );
      expect(
        _assetName(tester, HomeKey.transitOrbitDetailPlanet('moon')),
        Assets.images.transitOrbit.planetMoon.path,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('streams each Home story before dissolving to the next', (
      tester,
    ) async {
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(
        masterTitle: 'The Moon opens a new chapter',
        topics: const [first, second],
      );

      final semantics = tester.ensureSemantics();
      await _pumpOrbit(tester, [section], initialIndex: 0, settle: false);
      await tester.pump();

      expect(
        _text(tester, HomeKey.transitOrbitSectionTitle(section.id)),
        section.masterTitle,
      );
      expect(_topicStoryLabel(tester, section.id), first.title);

      await _pumpInFrames(tester, const Duration(milliseconds: 1300));
      final visibleStory = _topicStoryVisibleText(tester, section.id);
      final settledTitleLetterSpacing = tester
          .widget<Text>(
            find.byKey(HomeKey.transitOrbitSectionTitle(section.id)),
          )
          .style!
          .letterSpacing!;
      expect(visibleStory, startsWith('A softer way'));
      expect(visibleStory, isNot(contains('other')));
      final streamingOpacities = _topicStoryWordOpacities(tester, section.id);
      expect(streamingOpacities, isNotEmpty);
      expect(
        streamingOpacities.any(
          (opacity) =>
              opacity > 0 &&
              opacity < _topicStoryFullOpacity(tester, section.id),
        ),
        isTrue,
      );
      expect(
        streamingOpacities.last,
        lessThan(_topicStoryFullOpacity(tester, section.id)),
      );
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 900));
      expect(_topicStoryLabel(tester, section.id), first.title);
      expect(
        _topicStoryWordOpacities(tester, section.id),
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 3850));
      expect(
        _topicStoryWordOpacities(tester, section.id),
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );
      expect(_topicStoryLabel(tester, section.id), first.title);

      await tester.pump(const Duration(milliseconds: 225));
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );
      await tester.pump(const Duration(milliseconds: 225));
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );
      await _pumpInFrames(tester, const Duration(milliseconds: 225));

      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_topicStoryLabel(tester, section.id), second.title);
      expect(_topicStoryVisibleText(tester, section.id), isEmpty);
      expect(_topicStoryWordOpacities(tester, section.id), everyElement(0));
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );

      await tester.pump(const Duration(milliseconds: 2200));

      expect(
        _text(tester, HomeKey.transitOrbitSectionTitle(section.id)),
        section.masterTitle,
      );
      expect(_topicStoryVisibleText(tester, section.id), second.title);
      expect(
        _topicStoryWordOpacities(tester, section.id),
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );
      expect(_topicStoryLabel(tester, section.id), second.title);
      expect(tester.takeException(), isNull);

      await _pumpInFrames(tester, const Duration(milliseconds: 3850));
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );
      await tester.pump(const Duration(milliseconds: 225));
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );
      await tester.pump(const Duration(milliseconds: 225));
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );
      await _pumpInFrames(tester, const Duration(milliseconds: 225));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_topicStoryLabel(tester, section.id), first.title);
      expect(_topicStoryVisibleText(tester, section.id), isEmpty);
      _expectHomeTitleStable(
        tester,
        section,
        letterSpacing: settledTitleLetterSpacing,
      );

      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('keeps an overlong Home title anchored at its beginning', (
      tester,
    ) async {
      const longTitle =
          'OPENING SIGNAL invites a slower beginning as the Moon makes room '
          'for patient choices, honest conversations, thoughtful pauses, '
          'gentle repairs, and a clearer path toward CLOSING SIGNAL';
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(
        masterTitle: longTitle,
        topics: [first, second],
      );
      final semantics = tester.ensureSemantics();
      await _pumpOrbit(tester, [section], initialIndex: 0, settle: false);
      await tester.pump();

      final titleFinder = find.byKey(
        HomeKey.transitOrbitSectionTitle(section.id),
      );
      final initialTitle = tester.widget<Text>(titleFinder);
      expect(initialTitle.maxLines, 2);
      expect(initialTitle.overflow, TextOverflow.ellipsis);
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTitle(section.id),
          HomeKey.transitOrbitSectionTitleViewport(section.id),
          'OPENING SIGNAL',
        ),
        isTrue,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 1300));
      await tester.pump(const Duration(milliseconds: 150));
      final settledTitle = tester.widget<Text>(titleFinder);
      expect(settledTitle.maxLines, 2);
      expect(settledTitle.overflow, TextOverflow.ellipsis);
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTitle(section.id),
          HomeKey.transitOrbitSectionTitleViewport(section.id),
          'OPENING SIGNAL',
        ),
        isTrue,
      );
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTitle(section.id),
          HomeKey.transitOrbitSectionTitleViewport(section.id),
          'CLOSING SIGNAL',
        ),
        isFalse,
      );

      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('keeps a long Home story at its beginning on a 6.5s cycle', (
      tester,
    ) async {
      final longStory =
          'OPENING STORY begins with a steady breath. '
          '${List.filled(40, 'careful choices make room').join(' ')} '
          'CLOSING STORY';
      final first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: longStory,
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(topics: [first, second]);
      final semantics = tester.ensureSemantics();
      await _pumpOrbit(tester, [section], initialIndex: 0, settle: false);
      await tester.pump();

      await _pumpInFrames(tester, const Duration(milliseconds: 1300));
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'CLOSING STORY',
        ),
        isFalse,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 1800));
      expect(_topicStoryLabel(tester, section.id), first.title);
      final storyText = tester.widget<RichText>(
        find.byKey(HomeKey.transitOrbitSectionTopicStoryText(section.id)),
      );
      expect(storyText.maxLines, 3);
      expect(storyText.overflow, TextOverflow.ellipsis);
      expect(_topicStoryVisibleText(tester, section.id), startsWith('OPENING'));
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'CLOSING STORY',
        ),
        isFalse,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 3300));
      expect(_topicStoryLabel(tester, section.id), first.title);
      expect(_topicStoryVisibleText(tester, section.id), startsWith('OPENING'));
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'CLOSING STORY',
        ),
        isFalse,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 200));
      expect(_topicStoryLabel(tester, section.id), second.title);
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('keeps the story beginning and 6.5s cycle at narrow width', (
      tester,
    ) async {
      const story = 'OPENING SIGNAL extends gentle care CLOSING';
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: story,
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(topics: [first, second]);
      final semantics = tester.ensureSemantics();
      final bodyWidth = ValueNotifier<double>(390);
      addTearDown(bodyWidth.dispose);
      await _pumpOrbit(
        tester,
        [section],
        initialIndex: 0,
        bodyWidth: bodyWidth,
        settle: false,
      );
      await tester.pump();
      await _pumpInFrames(tester, const Duration(milliseconds: 3100));

      expect(_topicStoryVisibleText(tester, section.id), story);

      bodyWidth.value = 320;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final narrowViewport = tester.getSize(
        find.byKey(HomeKey.transitOrbitSectionTopicStoryViewport(section.id)),
      );
      expect(narrowViewport.width, inInclusiveRange(155, 160));
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'OPENING SIGNAL',
        ),
        isTrue,
      );
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'CLOSING',
        ),
        isFalse,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 3200));
      expect(_topicStoryLabel(tester, section.id), first.title);
      expect(_topicStoryVisibleText(tester, section.id), startsWith('OPENING'));
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'CLOSING',
        ),
        isFalse,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 300));
      expect(_topicStoryLabel(tester, section.id), second.title);
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('keeps the Home cycle when a mounted resize becomes wide', (
      tester,
    ) async {
      const story = 'OPENING SIGNAL extends gentle care CLOSING';
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: story,
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(topics: [first, second]);
      final semantics = tester.ensureSemantics();
      final bodyWidth = ValueNotifier<double>(390);
      addTearDown(bodyWidth.dispose);
      await _pumpOrbit(
        tester,
        [section],
        initialIndex: 0,
        bodyWidth: bodyWidth,
        settle: false,
      );
      await tester.pump();
      await _pumpInFrames(tester, const Duration(milliseconds: 3100));

      expect(_topicStoryVisibleText(tester, section.id), story);

      bodyWidth.value = 320;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final narrowViewport = tester.getSize(
        find.byKey(HomeKey.transitOrbitSectionTopicStoryViewport(section.id)),
      );
      expect(narrowViewport.width, inInclusiveRange(155, 160));
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'OPENING SIGNAL',
        ),
        isTrue,
      );
      expect(
        _phraseIntersectsViewport(
          tester,
          HomeKey.transitOrbitSectionTopicStoryText(section.id),
          HomeKey.transitOrbitSectionTopicStoryViewport(section.id),
          'CLOSING',
        ),
        isFalse,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 400));

      bodyWidth.value = 390;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(_topicStoryVisibleText(tester, section.id), story);

      await _pumpInFrames(tester, const Duration(milliseconds: 2968));
      await _pumpInFrames(tester, const Duration(milliseconds: 32));
      expect(_topicStoryLabel(tester, section.id), second.title);
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pauses Home preview rotation when its tab is not selected', (
      tester,
    ) async {
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(
        masterTitle: 'The Moon opens a new chapter',
        topics: const [first, second],
      );
      await _pumpOrbit(tester, [section], initialIndex: 0, isVisible: false);
      final storyWhileHidden = tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
          )
          .data;

      await tester.pump(const Duration(seconds: 5));
      expect(
        _text(tester, HomeKey.transitOrbitSectionTitle(section.id)),
        section.masterTitle,
      );
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
            )
            .data,
        storyWhileHidden,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pauses Home preview rotation while the app is backgrounded', (
      tester,
    ) async {
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(
        masterTitle: 'The Moon opens a new chapter',
        topics: const [first, second],
      );
      final semantics = tester.ensureSemantics();
      await _pumpOrbit(tester, [section], initialIndex: 0, settle: false);
      await tester.pump();
      await _pumpInFrames(
        tester,
        const Duration(seconds: 3),
        frame: const Duration(milliseconds: 50),
      );
      final pausedOpacities = _topicStoryWordOpacities(tester, section.id);
      expect(
        pausedOpacities,
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );
      expect(_topicStoryVisibleText(tester, section.id), first.title);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      await _pumpInFrames(
        tester,
        const Duration(seconds: 5),
        frame: const Duration(milliseconds: 50),
      );
      expect(
        _text(tester, HomeKey.transitOrbitSectionTitle(section.id)),
        section.masterTitle,
      );
      expect(_topicStoryWordOpacities(tester, section.id), pausedOpacities);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await _pumpInFrames(
        tester,
        const Duration(seconds: 3),
        frame: const Duration(milliseconds: 50),
      );
      expect(
        _text(tester, HomeKey.transitOrbitSectionTitle(section.id)),
        section.masterTitle,
      );
      expect(_topicStoryLabel(tester, section.id), first.title);
      expect(
        _topicStoryWordOpacities(tester, section.id),
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );
      await _pumpInFrames(
        tester,
        const Duration(milliseconds: 50),
        frame: const Duration(milliseconds: 50),
      );
      await _pumpInFrames(tester, const Duration(milliseconds: 466));
      await tester.pump(const Duration(milliseconds: 64));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_topicStoryLabel(tester, section.id), second.title);
      expect(_topicStoryVisibleText(tester, section.id), isEmpty);
      expect(_topicStoryWordOpacities(tester, section.id), everyElement(0));
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('keeps a single Home topic static after its introduction', (
      tester,
    ) async {
      const only = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      final section = moon.copyWith(
        masterTitle: 'The Moon opens a new chapter',
        topics: const [only],
      );
      final semantics = tester.ensureSemantics();

      await _pumpOrbit(tester, [section], initialIndex: 0, settle: false);
      await tester.pump(const Duration(seconds: 7));

      expect(_topicStoryLabel(tester, section.id), only.title);
      expect(_topicStoryVisibleText(tester, section.id), only.title);
      expect(
        _topicStoryWordOpacities(tester, section.id),
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('reduced motion keeps topic titles fully visible', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(
        masterTitle: 'The Moon opens a new chapter',
        topics: const [first, second],
      );
      final semantics = tester.ensureSemantics();

      await _pumpOrbit(tester, [section], initialIndex: 0, settle: false);
      expect(_topicStoryLabel(tester, section.id), first.title);
      expect(
        _topicStoryWordOpacities(tester, section.id),
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );

      await tester.pump(const Duration(milliseconds: 6600));

      expect(_topicStoryLabel(tester, section.id), second.title);
      expect(
        _topicStoryWordOpacities(tester, section.id),
        everyElement(_topicStoryFullOpacity(tester, section.id)),
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pauses Home preview rotation while detail is on top', (
      tester,
    ) async {
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final section = moon.copyWith(
        masterTitle: 'The Moon opens a new chapter',
        topics: const [first, second],
      );
      await _pumpOrbit(tester, [section], initialIndex: 0, settle: false);
      await tester.pump();
      await _pumpInFrames(tester, const Duration(milliseconds: 6600));
      expect(
        _text(tester, HomeKey.transitOrbitSectionTitle(section.id)),
        section.masterTitle,
      );
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
            )
            .data,
        second.title,
      );

      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(section.id)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), second.title);
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        _text(tester, HomeKey.transitOrbitSectionTitle(section.id)),
        section.masterTitle,
      );
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
            )
            .data,
        second.title,
      );

      await _pumpInFrames(tester, const Duration(milliseconds: 6600));
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
            )
            .data,
        first.title,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
      'centers one active topic between arrows with a stable full label',
      (tester) async {
        const previousTopic = TransitEventTopic(
          topicId: 'relationships',
          label: 'Tình cảm và các mối quan hệ',
          title: 'Một cuộc trò chuyện dịu dàng hơn',
          narrative: 'Hãy để cuộc trò chuyện có thêm không gian.',
          chatQuestion: 'Làm sao để trò chuyện nhẹ nhàng hơn?',
        );
        const activeTopic = TransitEventTopic(
          topicId: 'finance',
          label: 'Tài chính và nguồn lực chung',
          title: 'Cùng sắp xếp nguồn lực rõ ràng',
          narrative: 'Một bước nhỏ giúp hai người hiểu nhau hơn.',
          chatQuestion: 'Tôi nên bắt đầu từ đâu?',
        );
        const nextTopic = TransitEventTopic(
          topicId: 'wellbeing',
          label: 'Sức khỏe và nhịp sống',
          title: 'Tìm nhịp sống phù hợp hơn',
          narrative: 'Bạn có thể ưu tiên những điều nuôi dưỡng mình.',
          chatQuestion: 'Điều gì giúp tôi thấy cân bằng?',
        );
        final event = moon.copyWith(
          masterTitle: 'Một chương mới của Mặt Trăng',
          topics: const [previousTopic, activeTopic, nextTopic],
          chatQuestions: const ['Câu hỏi chung'],
        );

        final semantics = tester.ensureSemantics();
        await _pumpDetail(
          tester,
          event,
          initialTopicId: activeTopic.topicId,
          now: DateTime(2026, 3, 7),
          locale: const Locale('vi'),
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 500));

        const carouselKey = HomeKey.transitOrbitDetailTopicTabs;
        final activeTabKey = HomeKey.transitOrbitDetailTopicTab(
          activeTopic.topicId,
        );
        final activeLabelKey = HomeKey.transitOrbitDetailTopicTabLabel(
          activeTopic.topicId,
        );
        _expectTopicCarousel(
          tester,
          activeTopic: activeTopic,
          previousTopic: previousTopic,
          nextTopic: nextTopic,
        );
        expect(
          tester
                  .getSemantics(find.byKey(activeTabKey))
                  .getSemanticsData()
                  .flagsCollection
                  .isSelected ==
              Tristate.isTrue,
          isTrue,
        );
        expect(
          tester
              .getSemantics(find.byKey(activeTabKey))
              .getSemanticsData()
              .label,
          activeTopic.label,
        );

        final label = tester.widget<Text>(find.byKey(activeLabelKey));
        expect(label.data, activeTopic.label);
        expect(label.overflow, isNot(TextOverflow.ellipsis));
        expect(
          tester
              .renderObject<RenderParagraph>(find.byKey(activeLabelKey))
              .didExceedMaxLines,
          isFalse,
        );
        final labelRect = tester.getRect(find.byKey(activeLabelKey));
        final activeRect = tester.getRect(find.byKey(activeTabKey));
        expect(labelRect.left, greaterThanOrEqualTo(activeRect.left));
        expect(labelRect.right, lessThanOrEqualTo(activeRect.right));
        expect(labelRect.top, greaterThanOrEqualTo(activeRect.top));
        expect(labelRect.bottom, lessThanOrEqualTo(activeRect.bottom));
        expect(
          _text(tester, HomeKey.transitOrbitDetailTitle),
          event.masterTitle,
        );
        expect(
          tester
              .widget<AstaraMarkdown>(
                find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
              )
              .data,
          activeTopic.narrative,
        );
        expect(
          find.byKey(
            HomeKey.transitOrbitDetailSuggestion(activeTopic.chatQuestion),
          ),
          findsOneWidget,
        );

        final initialLabelRect = tester.getRect(find.byKey(activeLabelKey));
        await tester.pump(const Duration(seconds: 5));
        expect(tester.getRect(find.byKey(activeLabelKey)), initialLabelRect);

        for (final width in [320.0, 390.0]) {
          tester.view.physicalSize = Size(width * 3, 844 * 3);
          await tester.pump();
          _expectTopicCarousel(
            tester,
            activeTopic: activeTopic,
            previousTopic: previousTopic,
            nextTopic: nextTopic,
          );
          expect(
            tester
                .renderObject<RenderParagraph>(find.byKey(activeLabelKey))
                .didExceedMaxLines,
            isFalse,
          );
          expect(tester.takeException(), isNull);
        }

        expect(find.byKey(carouselKey), findsOneWidget);
        semantics.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('swiping the topic carousel updates the active reading', (
      tester,
    ) async {
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Tình cảm',
        title: 'Một cuộc trò chuyện dịu dàng hơn',
        narrative: 'Hãy để cuộc trò chuyện có thêm không gian.',
        chatQuestion: 'Làm sao để trò chuyện nhẹ nhàng hơn?',
      );
      const second = TransitEventTopic(
        topicId: 'finance',
        label: 'Tài chính và nguồn lực chung',
        title: 'Cùng sắp xếp nguồn lực rõ ràng',
        narrative: 'Một bước nhỏ giúp hai người hiểu nhau hơn.',
        chatQuestion: 'Tôi nên bắt đầu từ đâu?',
      );
      const third = TransitEventTopic(
        topicId: 'wellbeing',
        label: 'Sức khỏe',
        title: 'Tìm nhịp sống phù hợp hơn',
        narrative: 'Bạn có thể ưu tiên những điều nuôi dưỡng mình.',
        chatQuestion: 'Điều gì giúp tôi thấy cân bằng?',
      );
      final event = moon.copyWith(topics: const [first, second, third]);

      final semantics = tester.ensureSemantics();
      await _pumpDetail(
        tester,
        event,
        initialTopicId: first.topicId,
        now: DateTime(2026, 3, 7),
        locale: const Locale('vi'),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 500));

      final carousel = find.byKey(HomeKey.transitOrbitDetailTopicTabs);
      expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), first.title);
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
            )
            .data,
        first.narrative,
      );

      await tester.drag(carousel, const Offset(-240, 0));
      await _pumpInFrames(tester, const Duration(milliseconds: 500));
      expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), second.title);
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
            )
            .data,
        second.narrative,
      );

      expect(
        tester
                .getSemantics(
                  find.byKey(
                    HomeKey.transitOrbitDetailTopicTab(second.topicId),
                  ),
                )
                .getSemanticsData()
                .flagsCollection
                .isSelected ==
            Tristate.isTrue,
        isTrue,
      );

      await tester.drag(carousel, const Offset(-240, 0));
      await _pumpInFrames(tester, const Duration(milliseconds: 500));
      expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), third.title);
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
            )
            .data,
        third.narrative,
      );
      expect(
        find.byKey(HomeKey.transitOrbitDetailSuggestion(third.chatQuestion)),
        findsOneWidget,
      );
      expect(
        tester
                .getSemantics(
                  find.byKey(HomeKey.transitOrbitDetailTopicTab(third.topicId)),
                )
                .getSemanticsData()
                .flagsCollection
                .isSelected ==
            Tristate.isTrue,
        isTrue,
      );

      await tester.drag(carousel, const Offset(240, 0));
      await _pumpInFrames(tester, const Duration(milliseconds: 500));
      expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), second.title);
      await tester.drag(carousel, const Offset(240, 0));
      await _pumpInFrames(tester, const Duration(milliseconds: 500));
      expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), first.title);
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
            )
            .data,
        first.narrative,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('opens centered on the Home preview topic', (tester) async {
      const first = TransitEventTopic(
        topicId: 'relationships',
        label: 'Relationships',
        title: 'A softer way to meet each other',
        narrative: 'You can make room for a steadier conversation.',
        chatQuestion: 'How can I meet them with care?',
      );
      const second = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final event = moon.copyWith(
        masterTitle: 'The Moon opens a new chapter',
        topics: const [first, second],
      );

      final semantics = tester.ensureSemantics();
      await _pumpDetail(
        tester,
        event,
        initialTopicId: second.topicId,
        now: DateTime(2026, 3, 7),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 500));

      _expectTopicCarousel(
        tester,
        activeTopic: second,
        previousTopic: first,
        canGoNext: false,
      );
      expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), second.title);
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
            )
            .data,
        second.narrative,
      );
      expect(
        tester
                .getSemantics(
                  find.byKey(
                    HomeKey.transitOrbitDetailTopicTab(second.topicId),
                  ),
                )
                .getSemanticsData()
                .flagsCollection
                .isSelected ==
            Tristate.isTrue,
        isTrue,
      );
      expect(
        _topicArrowEnabled(
          tester,
          HomeKey.transitOrbitDetailTopicPreviousButton,
        ),
        isTrue,
      );
      expect(
        _topicArrowEnabled(tester, HomeKey.transitOrbitDetailTopicNextButton),
        isFalse,
      );
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('RTL previous and next arrows follow topic order', (
      tester,
    ) async {
      const previousTopic = TransitEventTopic(
        topicId: 'relationships',
        label: 'العلاقات',
        title: 'مساحة أهدأ للحوار',
        narrative: 'يمكن للحوار أن يترك مساحة أكبر لكل منكما.',
        chatQuestion: 'كيف أبدأ هذا الحوار؟',
      );
      const activeTopic = TransitEventTopic(
        topicId: 'finance',
        label: 'المال والموارد المشتركة',
        title: 'ترتيب الموارد معًا بوضوح',
        narrative: 'خطوة صغيرة تساعدكما على فهم احتياجاتكما.',
        chatQuestion: 'من أين أبدأ؟',
      );
      const nextTopic = TransitEventTopic(
        topicId: 'wellbeing',
        label: 'الصحة وإيقاع الحياة',
        title: 'العثور على إيقاع أكثر ملاءمة',
        narrative: 'يمكنك إعطاء الأولوية لما يغذيك.',
        chatQuestion: 'ما الذي يساعدني على التوازن؟',
      );
      final event = moon.copyWith(
        topics: const [previousTopic, activeTopic, nextTopic],
      );

      final semantics = tester.ensureSemantics();
      await _pumpDetail(
        tester,
        event,
        initialTopicId: activeTopic.topicId,
        now: DateTime(2026, 3, 7),
        locale: const Locale('ar'),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 500));

      _expectTopicCarousel(
        tester,
        activeTopic: activeTopic,
        previousTopic: previousTopic,
        nextTopic: nextTopic,
        direction: TextDirection.rtl,
      );
      final activeRect = tester.getRect(
        find.byKey(HomeKey.transitOrbitDetailTopicTab(activeTopic.topicId)),
      );
      const previousButton = HomeKey.transitOrbitDetailTopicPreviousButton;
      const nextButton = HomeKey.transitOrbitDetailTopicNextButton;
      final previousButtonRect = tester.getRect(find.byKey(previousButton));
      final nextButtonRect = tester.getRect(find.byKey(nextButton));
      expect(previousButtonRect.center.dx, greaterThan(activeRect.center.dx));
      expect(nextButtonRect.center.dx, lessThan(activeRect.center.dx));
      await tester.tap(find.byKey(previousButton));
      await _pumpInFrames(tester, const Duration(milliseconds: 500));
      expect(
        _text(tester, HomeKey.transitOrbitDetailTopicTitle),
        previousTopic.title,
      );
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
            )
            .data,
        previousTopic.narrative,
      );
      expect(
        tester
                .getSemantics(
                  find.byKey(
                    HomeKey.transitOrbitDetailTopicTab(previousTopic.topicId),
                  ),
                )
                .getSemanticsData()
                .flagsCollection
                .isSelected ==
            Tristate.isTrue,
        isTrue,
      );
      expect(find.byKey(previousButton), findsNothing);
      expect(_topicArrowEnabled(tester, nextButton), isTrue);

      await tester.tap(find.byKey(nextButton));
      await _pumpInFrames(tester, const Duration(milliseconds: 500));
      expect(
        _text(tester, HomeKey.transitOrbitDetailTopicTitle),
        activeTopic.title,
      );
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
            )
            .data,
        activeTopic.narrative,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
      'previous and next topic arrows disappear at the ends and update the reading',
      (tester) async {
        const first = TransitEventTopic(
          topicId: 'relationships',
          label: 'Tình cảm',
          title: 'Một cuộc trò chuyện dịu dàng hơn',
          narrative: 'Hãy để cuộc trò chuyện có thêm không gian.',
          chatQuestion: 'Làm sao để trò chuyện nhẹ nhàng hơn?',
        );
        const middle = TransitEventTopic(
          topicId: 'finance',
          label: 'Tài chính và nguồn lực chung',
          title: 'Cùng sắp xếp nguồn lực rõ ràng',
          narrative: 'Một bước nhỏ giúp hai người hiểu nhau hơn.',
          chatQuestion: 'Tôi nên bắt đầu từ đâu?',
        );
        const last = TransitEventTopic(
          topicId: 'wellbeing',
          label: 'Sức khỏe',
          title: 'Tìm nhịp sống phù hợp hơn',
          narrative: 'Bạn có thể ưu tiên những điều nuôi dưỡng mình.',
          chatQuestion: 'Điều gì giúp tôi thấy cân bằng?',
        );
        final event = moon.copyWith(topics: const [first, middle, last]);

        final semantics = tester.ensureSemantics();
        await _pumpDetail(
          tester,
          event,
          initialTopicId: middle.topicId,
          now: DateTime(2026, 3, 7),
          locale: const Locale('vi'),
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 500));

        const previousButton = HomeKey.transitOrbitDetailTopicPreviousButton;
        const nextButton = HomeKey.transitOrbitDetailTopicNextButton;
        const previousSlot = HomeKey.transitOrbitDetailTopicPreviousSlot;
        const nextSlot = HomeKey.transitOrbitDetailTopicNextSlot;
        expect(find.byKey(previousButton), findsOneWidget);
        expect(find.byKey(nextButton), findsOneWidget);
        expect(_topicArrowEnabled(tester, previousButton), isTrue);
        expect(_topicArrowEnabled(tester, nextButton), isTrue);
        expect(
          _text(tester, HomeKey.transitOrbitDetailTopicTitle),
          middle.title,
        );
        expect(
          tester
              .widget<AstaraMarkdown>(
                find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
              )
              .data,
          middle.narrative,
        );
        _expectTopicCarousel(
          tester,
          activeTopic: middle,
          previousTopic: first,
          nextTopic: last,
        );

        final activeRect = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailTopicTab(middle.topicId)),
        );
        final previousRect = tester.getRect(find.byKey(previousButton));
        final nextRect = tester.getRect(find.byKey(nextButton));
        final previousSlotRect = tester.getRect(find.byKey(previousSlot));
        final nextSlotRect = tester.getRect(find.byKey(nextSlot));
        expect(previousSlotRect.size, const Size(48, 48));
        expect(nextSlotRect.size, const Size(48, 48));
        expect(previousRect, previousSlotRect);
        expect(nextRect, nextSlotRect);
        expect(previousRect.center.dx, lessThan(activeRect.center.dx));
        expect(nextRect.center.dx, greaterThan(activeRect.center.dx));
        expect(
          tester.getSemantics(find.byKey(previousButton)).rect.height,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester.getSemantics(find.byKey(nextButton)).rect.height,
          greaterThanOrEqualTo(48),
        );

        await tester.tap(find.byKey(previousButton));
        await _pumpInFrames(tester, const Duration(milliseconds: 300));
        expect(
          _text(tester, HomeKey.transitOrbitDetailTopicTitle),
          first.title,
        );
        expect(
          tester
              .widget<AstaraMarkdown>(
                find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
              )
              .data,
          first.narrative,
        );
        expect(find.byKey(previousButton), findsNothing);
        expect(_topicArrowEnabled(tester, nextButton), isTrue);
        expect(tester.getRect(find.byKey(previousSlot)), previousSlotRect);
        expect(tester.getRect(find.byKey(nextSlot)), nextSlotRect);
        _expectTopicCarousel(
          tester,
          activeTopic: first,
          nextTopic: middle,
          canGoPrevious: false,
        );

        await tester.tap(find.byKey(nextButton));
        await _pumpInFrames(tester, const Duration(milliseconds: 300));
        await tester.tap(find.byKey(nextButton));
        await _pumpInFrames(tester, const Duration(milliseconds: 300));
        expect(_text(tester, HomeKey.transitOrbitDetailTopicTitle), last.title);
        expect(
          tester
              .widget<AstaraMarkdown>(
                find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
              )
              .data,
          last.narrative,
        );
        expect(_topicArrowEnabled(tester, previousButton), isTrue);
        expect(find.byKey(nextButton), findsNothing);
        expect(tester.getRect(find.byKey(previousSlot)), previousSlotRect);
        expect(tester.getRect(find.byKey(nextSlot)), nextSlotRect);
        _expectTopicCarousel(
          tester,
          activeTopic: last,
          previousTopic: middle,
          canGoNext: false,
        );

        await tester.drag(
          find.byKey(HomeKey.transitOrbitDetailTopicTabs),
          const Offset(240, 0),
        );
        await _pumpInFrames(tester, const Duration(milliseconds: 1200));
        expect(
          _text(tester, HomeKey.transitOrbitDetailTopicTitle),
          middle.title,
        );
        expect(_topicArrowEnabled(tester, previousButton), isTrue);
        expect(_topicArrowEnabled(tester, nextButton), isTrue);
        expect(tester.getRect(find.byKey(previousSlot)), previousSlotRect);
        expect(tester.getRect(find.byKey(nextSlot)), nextSlotRect);
        _expectTopicCarousel(
          tester,
          activeTopic: middle,
          previousTopic: first,
          nextTopic: last,
        );

        expect(tester.takeException(), isNull);
        semantics.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('reading Markdown uses the Life Map palette and hierarchy', (
      tester,
    ) async {
      const content =
          '## A clearer rhythm\n\n'
          '**Focus** on _one thing_.\n\n'
          '- Take a pause\n\n'
          '> Keep your own pace.\n\n'
          '| Focus | Practice |\n| --- | --- |\n| Work | Rest |';
      await _pumpDetail(
        tester,
        moon.copyWith(description: content, astroNote: content),
        now: DateTime(2026, 3, 7),
      );

      for (final key in [
        HomeKey.transitOrbitDetailDescription,
        HomeKey.transitOrbitDetailAstroNote,
      ]) {
        final finder = find.byKey(key);
        final markdown = tester.widget<AstaraMarkdown>(finder);
        final context = tester.element(finder);
        final colors = context.appColors;
        final style = markdown.styleSheet;
        expect(markdown.data, content);
        expect(markdown.style!.color, colors.text.base.whiteSecondary);
        expect(markdown.style!.fontStyle, isNot(FontStyle.italic));
        expect(style, isNotNull);
        expect(style!.heading!.showDivider, isFalse);
        expect(style.heading!.levelTextStyles![2]!.fontWeight, FontWeight.w600);
        expect(style.strongStyle!.fontWeight, FontWeight.bold);
        expect(style.list!.bulletColor, colors.text.base.whiteSecondary);
        expect(style.table!.headerBackground, colors.surface.assistantBubble);
        expect(style.table!.borderColor, colors.border.secondary);
        final foreground = style.table!.headerTextStyle!.color!;
        final background = style.table!.headerBackground!;
        final contrast =
            (foreground.computeLuminance() + 0.05) /
            (background.computeLuminance() + 0.05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    for (final (name, size, scale, locale, western) in [
      ('narrow', const Size(320, 700), 1.0, const Locale('vi'), false),
      ('large text', const Size(390, 844), 1.8, const Locale('en'), true),
      ('wide', const Size(768, 1024), 1.0, const Locale('en'), true),
    ]) {
      testWidgets('reading Markdown fits $name constraints', (tester) async {
        tester.view
          ..physicalSize = size * 2
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        const content =
            '## A steadier rhythm\n\n'
            '**One small step** with time for _rest_.\n\n'
            '- Keep your own pace\n\n'
            '| House | Theme |\n| --- | --- |\n| Sixth | Daily effort |';
        await tester.pumpWidget(
          ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (context, _) => MaterialApp(
              theme: western ? AppTheme.western : AppTheme.vedic,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: TransitOrbitDetailScreen(
                event: moon.copyWith(description: content, astroNote: content),
                clock: () => DateTime(2026, 3, 7),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final reading = find.byKey(HomeKey.transitOrbitDetailDescription);
        expect(tester.widget<AstaraMarkdown>(reading).data, content);
        expect(tester.getRect(reading).left, greaterThanOrEqualTo(0));
        expect(tester.getRect(reading).right, lessThanOrEqualTo(size.width));
        final note = find.byKey(HomeKey.transitOrbitDetailAstroNote);
        await tester.ensureVisible(note);
        await tester.pumpAndSettle();
        expect(tester.widget<AstaraMarkdown>(note).data, content);
        final markdown = tester.widget<AstaraMarkdown>(note);
        final header = markdown.styleSheet!.table!;
        final background = header.headerBackground!;
        final foreground = Color.alphaBlend(
          header.headerTextStyle!.color!,
          background,
        );
        expect(
          (foreground.computeLuminance() + 0.05) /
              (background.computeLuminance() + 0.05),
          greaterThanOrEqualTo(4.5),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets('shows a downward chevron on the dismiss control', (
      tester,
    ) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7));
      expect(
        tester
            .widget<RotatedBox>(find.byKey(HomeKey.transitOrbitDetailChevron))
            .quarterTurns,
        3,
      );
      final semantics = tester.ensureSemantics();
      final dismiss = tester.getSemantics(
        find.byKey(HomeKey.transitOrbitDetailBack),
      );
      expect(dismiss.label, 'Close transit detail');
      expect(dismiss.flagsCollection.isButton, isTrue);
      expect(dismiss.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      semantics.dispose();
    });

    testWidgets('puts the countdown below the date and before the reading', (
      tester,
    ) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7));

      final chip = tester.getRect(find.byKey(HomeKey.transitOrbitDetailDate));
      final countdown = tester.getRect(
        find.byKey(HomeKey.transitOrbitDetailCountdown),
      );
      final title = tester.getRect(find.byKey(HomeKey.transitOrbitDetailTitle));

      expect(countdown.top, greaterThan(chip.bottom));
      expect(countdown.bottom, lessThan(title.top));
      expect(countdown.left, closeTo(title.left, 1));
    });

    testWidgets('the date chip frame shares its hero with the orbit date', (
      tester,
    ) async {
      final section = moon.copyWith(timing: UpcomingTransitTiming.ongoing);
      await _pumpOrbit(tester, [section], initialIndex: 0);

      final sourceFinder = find.byKey(
        HomeKey.transitOrbitSectionDateHero(section.id),
      );
      expect(sourceFinder, findsOneWidget);
      final source = tester.widget<Hero>(sourceFinder);
      expect(source.tag, TransitOrbitHero.date(section.id));

      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpDetail(tester, section, now: DateTime(2026, 3, 7));

      final detailFinder = find.byKey(HomeKey.transitOrbitDetailDateHero);
      expect(detailFinder, findsOneWidget);
      final destination = tester.widget<Hero>(detailFinder);
      expect(destination.tag, source.tag);
      final frame = destination.child as Container;
      expect(frame.key, HomeKey.transitOrbitDetailDate);
      expect(frame.decoration, isA<BoxDecoration>());
      expect((frame.decoration! as BoxDecoration).border, isNotNull);
    });

    testWidgets('shares the orbit timing badge with the detail countdown', (
      tester,
    ) async {
      final section = moon.copyWith(timing: UpcomingTransitTiming.ongoing);
      await _pumpOrbit(tester, [section], initialIndex: 0);

      final sourceFinder = find.byKey(
        HomeKey.transitOrbitSectionCountdownHero(section.id),
      );
      expect(sourceFinder, findsOneWidget);
      final source = tester.widget<Hero>(sourceFinder);
      expect(source.tag, TransitOrbitHero.countdown(section.id));

      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpDetail(tester, section, now: DateTime(2026, 3, 7));

      final detailFinder = find.byKey(HomeKey.transitOrbitDetailCountdownHero);
      expect(detailFinder, findsOneWidget);
      final destination = tester.widget<Hero>(detailFinder);
      expect(destination.tag, source.tag);
    });

    for (final end in <DateTime?>[DateTime.utc(2026, 3, 17), null]) {
      testWidgets(
        'narrative window ${end == null ? 'point' : 'range'} drives date and countdown',
        (tester) async {
          await _pumpDetail(
            tester,
            moon.copyWith(
              occursAt: DateTime(2026, 3, 15),
              entryAt: DateTime(2026, 3),
              exitAt: DateTime(2026, 3, 30),
              narrativeWindow: TransitNarrativeWindow(
                startAtUtc: DateTime.utc(2026, 3, 15),
                endAtUtc: end,
                precision: 'projected-snapshot',
                role: 'background',
              ),
            ),
            now: DateTime(2026, 3, 7),
          );
          expect(
            _text(tester, HomeKey.transitOrbitDetailDays),
            end == null ? '15' : '15–17',
          );
          expect(
            _text(tester, HomeKey.transitOrbitDetailCountdown),
            'Active next 8 days',
          );
        },
      );
    }

    for (final (name, entryAt, exactAt, exitAt, expected) in [
      (
        'entry before exact and exit',
        DateTime(2026, 3, 12, 8, 15),
        DateTime(2026, 3, 12, 10, 30),
        DateTime(2026, 3, 12, 18, 45),
        r'^Hiệu lực lúc 08:15 AM$',
      ),
      (
        'exact when entry is missing',
        null,
        DateTime(2026, 3, 12, 10, 30),
        DateTime(2026, 3, 12, 18, 45),
        r'^Hiệu lực lúc 10:30 AM$',
      ),
      (
        'exit when entry and exact are missing',
        null,
        null,
        DateTime(2026, 3, 12, 18, 45),
        r'^Hiệu lực lúc 06:45 PM$',
      ),
      (
        'occurrence when every milestone is missing',
        null,
        null,
        null,
        r'^Hiệu lực lúc 09:41 AM$',
      ),
    ]) {
      testWidgets('effective time uses $name', (tester) async {
        await _pumpDetail(
          tester,
          moon.copyWith(entryAt: entryAt, exactAt: exactAt, exitAt: exitAt),
          now: DateTime(2026, 3, 12, 6),
          locale: const Locale('vi'),
        );
        expect(
          _text(tester, HomeKey.transitOrbitDetailCountdown),
          matches(RegExp(expected)),
        );
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets(
      'effective countdown counts days to entry rather than the sort date',
      (tester) async {
        await _pumpDetail(
          tester,
          moon.copyWith(entryAt: DateTime(2026, 3, 10, 8)),
          now: DateTime(2026, 3, 7),
          locale: const Locale('vi'),
        );
        expect(
          _text(tester, HomeKey.transitOrbitDetailCountdown),
          'Hiệu lực sau 3 ngày',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('gives the time once the day has come, and the date after', (
      tester,
    ) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 12, 6));
      expect(
        _text(tester, HomeKey.transitOrbitDetailCountdown),
        matches(RegExp(r'^Active at 0?9:41\sAM$')),
      );

      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 14));
      expect(
        _text(tester, HomeKey.transitOrbitDetailCountdown),
        matches(RegExp(r'^Active at Mar 12,? 0?9:41\sAM$')),
      );
    });

    testWidgets('counts down live, turning to the time at midnight', (
      tester,
    ) async {
      var now = DateTime(2026, 3, 11, 23, 59, 30);
      await _pumpDetail(tester, moon, clock: () => now);
      expect(
        _text(tester, HomeKey.transitOrbitDetailCountdown),
        'Active next 1 day',
      );

      now = DateTime(2026, 3, 12, 0, 0, 30);
      await tester.pump(const Duration(minutes: 1));

      expect(
        _text(tester, HomeKey.transitOrbitDetailCountdown),
        matches(RegExp(r'^Active at 0?9:41\sAM$')),
      );
    });

    testWidgets('names the planet and its position without a feed headline', (
      tester,
    ) async {
      final untitled = TransitEvent(
        id: moon.id,
        planet: moon.planet,
        type: moon.type,
        sign: moon.sign,
        nakshatra: moon.nakshatra,
        occursAt: moon.occursAt,
      );
      await _pumpDetail(tester, untitled, now: DateTime(2026, 3, 7));

      expect(_text(tester, HomeKey.transitOrbitDetailTitle), 'Moon in Swati');
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrolls a long reading to its suggested Ask question', (
      tester,
    ) async {
      final long = TransitEvent(
        id: moon.id,
        planet: moon.planet,
        type: moon.type,
        sign: moon.sign,
        nakshatra: moon.nakshatra,
        occursAt: moon.occursAt,
        title: moon.title,
        description: List.filled(80, 'Khi Sao Hỏa tiến vào Sư Tử.').join(' '),
        chatQuestions: const ['How can I prepare?'],
      );
      await _pumpDetail(tester, long, now: DateTime(2026, 3, 7));

      final suggestion = find.byKey(
        HomeKey.transitOrbitDetailSuggestion('How can I prepare?'),
      );
      await tester.ensureVisible(suggestion);
      await tester.pumpAndSettle();
      expect(suggestion.hitTestable(), findsOne);
      expect(
        tester
            .getBottomLeft(find.byKey(HomeKey.transitOrbitDetailDescription))
            .dy,
        lessThanOrEqualTo(tester.getTopLeft(suggestion).dy),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('reports the selected suggested Ask question', (tester) async {
      final asked = <String>[];
      await _pumpDetail(
        tester,
        moon.copyWith(chatQuestions: ['How can I prepare?']),
        now: DateTime(2026, 3, 7),
        onAsk: asked.add,
      );

      final suggestion = find.byKey(
        HomeKey.transitOrbitDetailSuggestion('How can I prepare?'),
      );
      await tester.ensureVisible(suggestion);
      await tester.tap(suggestion);
      await tester.pump();

      expect(asked, ['How can I prepare?']);
    });

    testWidgets('localizes its labels', (tester) async {
      await _pumpDetail(
        tester,
        moon,
        now: DateTime(2026, 3, 7),
        locale: const Locale('vi'),
      );

      expect(find.byKey(HomeKey.transitOrbitDetailPeriod), findsNothing);
      expect(_text(tester, HomeKey.transitOrbitDetailMonth), 'Tháng 3');
      expect(
        _text(tester, HomeKey.transitOrbitDetailCountdown),
        'Hiệu lực sau 5 ngày',
      );
      expect(
        _text(tester, HomeKey.transitOrbitDetailAskTitle),
        'Hỏi về vận trình này',
      );
    });

    testWidgets('draws the transit planet in the corner', (tester) async {
      await _pumpDetail(tester, mars, now: DateTime(2026, 3, 13));

      expect(
        _assetName(tester, HomeKey.transitOrbitDetailPlanet('mars')),
        Assets.images.transitOrbit.planetMars.path,
      );
      expect(
        find.byKey(HomeKey.transitOrbitDetailPlanet('moon')),
        findsNothing,
      );
    });
  });

  group('selecting the reading', () {
    testWidgets('offers Ask the Priest and Copy over the selection', (
      tester,
    ) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7));
      expect(
        find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
        findsNothing,
      );

      await _selectFirstWord(tester);

      expect(find.byKey(HomeKey.transitOrbitDetailSelectionToolbar), findsOne);
      expect(
        tester.getSemantics(find.byKey(HomeKey.transitOrbitDetailSelectionAsk)),
        matchesSemantics(
          label: 'Ask the Priest',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(
          find.byKey(HomeKey.transitOrbitDetailSelectionCopy),
        ),
        matchesSemantics(label: 'Copy', isButton: true, hasTapAction: true),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('highlights the selection in bg-input-disable', (tester) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7));

      final reading = tester.element(
        find.byKey(HomeKey.transitOrbitDetailDescription),
      );
      expect(
        DefaultSelectionStyle.of(reading).selectionColor,
        reading.appColors.input.disabledBackground,
      );
    });

    testWidgets('puts the toolbar under the selection, centred on it', (
      tester,
    ) async {
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7));

      await _selectFirstWord(tester);

      final toolbar = tester.getRect(
        find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
      );
      final reading = tester.getRect(
        find.byKey(HomeKey.transitOrbitDetailDescription),
      );
      // The first word sits on the reading's first line, so the toolbar
      // hangs below that line rather than over the headline above it.
      expect(toolbar.top, greaterThan(reading.top + 8));
      expect(toolbar.left, greaterThanOrEqualTo(16));
      expect(toolbar.right, lessThanOrEqualTo(390 - 16));
    });

    testWidgets('keeps the toolbar on the selection as the reading scrolls', (
      tester,
    ) async {
      final long = TransitEvent(
        id: moon.id,
        planet: moon.planet,
        type: moon.type,
        sign: moon.sign,
        nakshatra: moon.nakshatra,
        occursAt: moon.occursAt,
        title: moon.title,
        description: List.filled(80, 'Khi Sao Hỏa tiến vào Sư Tử.').join(' '),
      );
      await _pumpDetail(tester, long, now: DateTime(2026, 3, 7));
      await _selectFirstWord(tester);
      final before = tester.getTopLeft(
        find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
      );
      final readingBefore = tester.getTopLeft(
        find.byKey(HomeKey.transitOrbitDetailDescription),
      );

      Scrollable.of(
        tester.element(find.byKey(HomeKey.transitOrbitDetailDescription)),
      ).position.jumpTo(40);
      await tester.pump();

      final moved =
          tester.getTopLeft(find.byKey(HomeKey.transitOrbitDetailDescription)) -
          readingBefore;
      expect(moved.dy, closeTo(-40, 0.5));
      expect(
        tester.getTopLeft(
          find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
        ),
        before + moved,
      );
    });

    testWidgets('copies the selected words and closes the toolbar', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7));

      await _selectFirstWord(tester);
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionCopy));
      await tester.pumpAndSettle();

      expect(copied, 'The');
      expect(
        find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
        findsNothing,
      );
    });

    testWidgets('asks the Priest about the selected words', (tester) async {
      final asked = <String>[];
      await _pumpDetail(
        tester,
        moon,
        now: DateTime(2026, 3, 7),
        onAskAboutSelection: asked.add,
      );

      await _selectFirstWord(tester);
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionAsk));
      await tester.pumpAndSettle();

      expect(asked, ['The']);
      expect(
        find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
        findsNothing,
      );
    });

    testWidgets('selects a word on a double tap, like a double click', (
      tester,
    ) async {
      final asked = <String>[];
      await _pumpDetail(
        tester,
        moon,
        now: DateTime(2026, 3, 7),
        onAskAboutSelection: asked.add,
      );

      final word = _firstWordAt(tester);
      await tester.tapAt(word);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(word);
      await tester.pumpAndSettle();

      expect(find.byKey(HomeKey.transitOrbitDetailSelectionToolbar), findsOne);
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionAsk));
      await tester.pumpAndSettle();
      expect(asked, ['The']);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('extends the selection by dragging after a long press', (
      tester,
    ) async {
      final asked = <String>[];
      await _pumpDetail(
        tester,
        moon,
        now: DateTime(2026, 3, 7),
        onAskAboutSelection: asked.add,
      );

      final start = _firstWordAt(tester);
      final gesture = await tester.startGesture(start);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveTo(start + const Offset(140, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byKey(HomeKey.transitOrbitDetailSelectionToolbar), findsOne);
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionAsk));
      await tester.pumpAndSettle();

      expect(asked, hasLength(1));
      expect(asked.single.split(' ').length, greaterThan(1));
      expect(moon.description, startsWith(asked.single));
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('selects by dragging a mouse and copies from its menu', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pumpDetail(tester, moon, now: DateTime(2026, 3, 7));

      final start = _firstWordAt(tester) - const Offset(8, 0);
      final mouse = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await mouse.moveTo(start + const Offset(140, 0));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();

      // A right click on the selection opens the same toolbar.
      final menu = await tester.startGesture(
        start + const Offset(20, 0),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await menu.up();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionCopy));
      await tester.pumpAndSettle();

      expect(copied, isNotNull);
      expect(copied!.split(' ').length, greaterThan(1));
      expect(moon.description, startsWith(copied!));
    });

    testWidgets('localizes the selection actions', (tester) async {
      await _pumpDetail(
        tester,
        moon,
        now: DateTime(2026, 3, 7),
        locale: const Locale('vi'),
      );

      await _selectFirstWord(tester);

      expect(
        tester.getSemantics(find.byKey(HomeKey.transitOrbitDetailSelectionAsk)),
        matchesSemantics(
          label: 'Hỏi The Priest',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(
          find.byKey(HomeKey.transitOrbitDetailSelectionCopy),
        ),
        matchesSemantics(label: 'Sao chép', isButton: true, hasTapAction: true),
      );
    });
  });

  testWidgets("selects the reading with the app's yellow handles", (
    tester,
  ) async {
    await _pumpDetail(tester, moon, now: DateTime(2026, 10));

    final reading = tester.element(
      find.byKey(HomeKey.transitOrbitDetailDescription),
    );
    final yellow = reading.appColors.action.primary;

    expect(Theme.of(reading).textSelectionTheme.selectionHandleColor, yellow);
    expect(Theme.of(reading).textSelectionTheme.cursorColor, yellow);
    expect(CupertinoTheme.of(reading).selectionHandleColor, yellow);
  });

  homeMarkdownContrastTests();
  nodeDetailMotionTests();

  group('opening from the orbit', () {
    for (final section in [mars, moon]) {
      testWidgets('opens ${section.id} by tapping the item and dismisses it', (
        tester,
      ) async {
        await _pumpOrbit(tester, [mars, moon], initialIndex: 1);
        await tester.tap(find.byKey(HomeKey.transitOrbitSection(section.id)));
        await tester.pumpAndSettle();
        expect(find.byKey(HomeKey.transitOrbitDetail), findsOne);
        expect(_text(tester, HomeKey.transitOrbitDetailTitle), section.title);
        await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
        await tester.pumpAndSettle();
        expect(find.byKey(HomeKey.transitOrbitDetail), findsNothing);
        expect(find.byKey(HomeKey.transitOrbitViewDetail(moon.id)), findsOne);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('flies the planet and headline from the orbit to the detail', (
      tester,
    ) async {
      await _pumpOrbit(tester, [mars, moon], initialIndex: 1);

      final planetFrom = tester.getCenter(
        find.byKey(HomeKey.transitOrbitPlanet('moon')),
      );
      final titleFrom = tester.getCenter(
        find.byKey(HomeKey.transitOrbitSectionTitle('moon-1')),
      );

      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Mid-flight the shared elements travel in the overlay, between the
      // orbit and their places on the detail.
      final planetMid = tester.getCenter(
        find.byKey(HomeKey.transitOrbitDetailPlanet('moon')),
      );
      final titleMid = tester.getCenter(
        find.byKey(HomeKey.transitOrbitDetailTitle),
      );

      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.transitOrbitDetail), findsOne);
      final planetTo = tester.getCenter(
        find.byKey(HomeKey.transitOrbitDetailPlanet('moon')),
      );
      final titleTo = tester.getCenter(
        find.byKey(HomeKey.transitOrbitDetailTitle),
      );

      _expectBetween(planetMid, planetFrom, planetTo);
      _expectBetween(titleMid, titleFrom, titleTo);
      expect(tester.takeException(), isNull);
    });

    for (final direction in [-1.0, 1.0]) {
      testWidgets('horizontal swipe $direction dismisses back to the orbit', (
        tester,
      ) async {
        await _pumpOrbit(tester, [mars, moon], initialIndex: 1);
        await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
        await tester.pumpAndSettle();
        await tester.timedDrag(
          find.byKey(HomeKey.transitOrbitDetailDate),
          Offset(240 * direction, 0),
          const Duration(milliseconds: 600),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(HomeKey.transitOrbitDetail), findsNothing);
        expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsOne);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('shared elements follow a horizontal drag over the orbit', (
      tester,
    ) async {
      await _pumpOrbit(tester, [mars, moon], initialIndex: 1);
      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(HomeKey.transitOrbitDetailDate)),
      );
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(25, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 50));

      // The Hero is in flight: the detail's planet has left its place for the
      // overlay, and the orbit behind is mounted instead of a black backdrop.
      expect(
        find.byKey(HomeKey.transitOrbitDetailPlanet('moon')),
        findsNothing,
      );
      expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsOne);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('short horizontal drag cancels without closing detail', (
      tester,
    ) async {
      await _pumpOrbit(tester, [mars, moon], initialIndex: 1);
      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
      await tester.pumpAndSettle();
      await tester.timedDrag(
        find.byKey(HomeKey.transitOrbitDetailDate),
        const Offset(65, 0),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.transitOrbitDetail), findsOne);
      expect(tester.takeException(), isNull);
    });

    testWidgets('back returns to the same focused section', (tester) async {
      await _pumpOrbit(tester, [mars, moon], initialIndex: 1);

      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
      await tester.pumpAndSettle();

      expect(find.byKey(HomeKey.transitOrbitDetail), findsNothing);
      expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsOne);
      expect(find.byKey(HomeKey.transitOrbitPlanet('moon')), findsOne);
      expect(tester.takeException(), isNull);
    });
  });
}

void homeMarkdownContrastTests() {
  for (final (mode, western) in [('western', true), ('vedic', false)]) {
    testWidgets('Home detail rendered Markdown contrast on $mode dark sky', (
      tester,
    ) async {
      _phone(tester);
      final event = TransitEvent(
        id: 'markdown-contrast',
        planet: AstrologyPlanet.moon,
        type: TransitEventType.signChange,
        sign: ZodiacSign.libra,
        nakshatra: 'Swati',
        occursAt: DateTime(2026, 10, 17),
        title: 'A steadier rhythm',
        description: homeContrastMarkdown,
        astroNote: homeContrastMarkdown,
      );
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            theme: western ? AppTheme.western : AppTheme.vedic,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepaintBoundary(
              key: _homeMarkdownEvidence,
              child: TransitOrbitDetailScreen(
                event: event,
                clock: () => DateTime(2026, 10, 17),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
        await tester.runAsync(() async {
          final pending = <Future<void>>[];
          void precache(Element element) {
            final widget = element.widget;
            if (widget is Image) {
              pending.add(precacheImage(widget.image, element));
            }
            element.visitChildren(precache);
          }

          precache(tester.element(find.byKey(_homeMarkdownEvidence)));
          await Future.wait(pending);
        });
        await tester.pumpAndSettle();
      }
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _homeMarkdownEvidence,
          screen: 'home-transit-detail',
          state: 'nested-markdown-reading',
          locale: 'en',
          theme: mode,
        ),
      );
      for (final key in [
        HomeKey.transitOrbitDetailDescription,
        HomeKey.transitOrbitDetailAstroNote,
      ]) {
        final root = find.byKey(key);
        expect(root, findsOneWidget);
        final colors = tester.element(root).appColors;
        expectMarkdownContrast(
          tester,
          key,
          // The sky is a bitmap: this checks the semantic dark midground,
          // not a claim about every decorative star behind arbitrary text.
          background: colors.bg.scaffold,
          expectedTokens: homeContrastVisibleText,
        );
      }
      await tester.ensureVisible(
        find.byKey(HomeKey.transitOrbitDetailAstroNote),
      );
      await tester.pumpAndSettle();
      if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
        await tester.runAsync(() async {
          final pending = <Future<void>>[];
          void precache(Element element) {
            final widget = element.widget;
            if (widget is Image) {
              pending.add(precacheImage(widget.image, element));
            }
            element.visitChildren(precache);
          }

          precache(tester.element(find.byKey(_homeMarkdownEvidence)));
          await Future.wait(pending);
        });
        await tester.pumpAndSettle();
      }
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _homeMarkdownEvidence,
          screen: 'home-transit-detail',
          state: 'nested-markdown-astro-note',
          locale: 'en',
          theme: mode,
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

const _homeMarkdownEvidence = ValueKey<String>('test.homeMarkdownEvidence');

void nodeDetailMotionTests() {
  for (final planet in [AstrologyPlanet.rahu, AstrologyPlanet.ketu]) {
    testWidgets(
      '${planet.name} preserves its own artwork when opening detail',
      (tester) async {
        final event = TransitEvent(
          id: '${planet.name}-motion',
          planet: planet,
          type: TransitEventType.signChange,
          sign: ZodiacSign.leo,
          nakshatra: 'Magha',
          occursAt: DateTime(2026, 10, 17),
          title: 'A controlled node transit',
        );
        await _pumpOrbit(tester, [event], initialIndex: 0);
        final sourceAsset = _assetName(
          tester,
          HomeKey.transitOrbitPlanet(planet.name),
        );
        expect(
          sourceAsset,
          'assets/images/transit_orbit/planet_${planet.name}.webp',
        );
        if (planet == AstrologyPlanet.rahu) {
          await _captureRahuMotion(tester, 'orbit-source');
        }
        await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final transformKey = HomeKey.transitOrbitDetailPlanetTransform(
          planet.name,
        );
        if (planet == AstrologyPlanet.rahu) {
          expect(find.byKey(HomeKey.transitRahuSphere), findsOneWidget);
          await _captureRahuMotion(tester, 'push-200ms');
        } else {
          expect(find.byKey(transformKey), findsNothing);
          expect(
            _assetName(tester, HomeKey.transitOrbitDetailPlanet(planet.name)),
            sourceAsset,
          );
        }
        await tester.pumpAndSettle();
        if (planet == AstrologyPlanet.rahu) {
          final settled = tester.widget<Transform>(find.byKey(transformKey));
          expect(settled.transform.entry(0, 0), closeTo(-1, 0.001));
          expect(settled.transform.entry(1, 1), closeTo(1, 0.001));
          await _captureRahuMotion(tester, 'detail-settled');
        }
        expect(
          _assetName(tester, HomeKey.transitOrbitDetailPlanet(planet.name)),
          sourceAsset,
        );
        final rect = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailPlanet(planet.name)),
        );
        final scale = 1.r;
        final topInset = MediaQuery.paddingOf(
          tester.element(find.byKey(HomeKey.transitOrbitDetail)),
        ).top;
        if (planet == AstrologyPlanet.rahu) {
          expect(rect.left, closeTo(134 * scale, 0.1));
          expect(rect.top, closeTo(topInset - 168 * scale, 0.1));
          expect(rect.size.width, closeTo(330 * scale, 0.1));
          expect(rect.size.height, closeTo(330 * scale, 0.1));
        } else {
          expect(rect.left, closeTo(136.74 * scale, 0.1));
          expect(rect.top, closeTo(topInset - 161.44 * scale, 0.1));
          expect(rect.size.width, closeTo(320.97 * scale, 0.1));
          expect(rect.size.height, closeTo(326.44 * scale, 0.1));
        }
        await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
        if (planet == AstrologyPlanet.rahu) {
          expect(find.byKey(HomeKey.transitRahuSphere), findsOneWidget);
          await _captureRahuMotion(tester, 'pop-160ms');
        }
        await tester.pumpAndSettle();
        expect(
          _assetName(tester, HomeKey.transitOrbitPlanet(planet.name)),
          sourceAsset,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'rahu curved flight follows and cancels a short reverse gesture',
    (tester) async {
      final event = TransitEvent(
        id: 'rahu-gesture',
        planet: AstrologyPlanet.rahu,
        type: TransitEventType.signChange,
        sign: ZodiacSign.leo,
        nakshatra: 'Magha',
        occursAt: DateTime(2026, 10, 17),
        title: 'A controlled node transit',
      );
      await _pumpOrbit(tester, [event], initialIndex: 0);
      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(HomeKey.transitOrbitDetailDate)),
      );
      for (var i = 0; i < 4; i++) {
        await gesture.moveBy(const Offset(16, 0));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(HomeKey.transitRahuSphere), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.transitOrbitDetail), findsOneWidget);
      expect(find.byKey(HomeKey.transitRahuSphere), findsNothing);
      final mirror = tester.widget<Transform>(
        find.byKey(HomeKey.transitOrbitDetailPlanetTransform('rahu')),
      );
      expect(mirror.transform.entry(0, 0), -1);
      await tester.timedDrag(
        find.byKey(HomeKey.transitOrbitDetailDate),
        const Offset(240, 0),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.transitOrbitDetail), findsNothing);
      expect(find.byKey(HomeKey.transitOrbitPlanet('rahu')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reduced motion keeps the mirrored dragon stable in flight', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final event = TransitEvent(
      id: 'rahu-reduced-motion',
      planet: AstrologyPlanet.rahu,
      type: TransitEventType.signChange,
      sign: ZodiacSign.leo,
      nakshatra: 'Magha',
      occursAt: DateTime(2026, 10, 17),
      title: 'A controlled node transit',
    );
    await _pumpOrbit(tester, [event], initialIndex: 0);
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final transform = tester.widget<Transform>(
      find.byKey(HomeKey.transitOrbitDetailPlanetTransform('rahu')),
    );
    expect(transform.transform.entry(0, 0), closeTo(-1, 0.001));
    expect(transform.transform.entry(1, 1), closeTo(1, 0.001));
    expect(transform.transform.entry(3, 0), closeTo(0, 0.000001));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

const _rahuMotionEvidence = ValueKey<String>('test.rahuMotionEvidence');

Future<void> _captureRahuMotion(WidgetTester tester, String state) async {
  if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
  await tester.runAsync(
    () => precacheImage(
      Assets.images.transitOrbit.planetRahu.provider(),
      tester.element(find.byKey(_rahuMotionEvidence)),
    ),
  );
  await tester.pump();
  const revision = String.fromEnvironment(
    'UI_EVIDENCE_REVISION',
    defaultValue: 'after',
  );
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      _rahuMotionEvidence,
      screen: 'rahu-transit-detail',
      state: '$revision-$state',
      locale: 'en',
      theme: 'vedic',
    ),
  );
}

void _expectBetween(Offset mid, Offset from, Offset to) {
  bool strictlyBetween(double v, double a, double b) =>
      a == b ? v == a : v > (a < b ? a : b) && v < (a < b ? b : a);
  expect(
    strictlyBetween(mid.dx, from.dx, to.dx) ||
        strictlyBetween(mid.dy, from.dy, to.dy),
    isTrue,
    reason: '$mid should lie between $from and $to',
  );
}

/// Where the reading's first word sits on screen.
Offset _firstWordAt(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(HomeKey.transitOrbitDetailDescription)) +
    const Offset(12, 8);

/// Long-presses the reading's first word, which selects it and brings up
/// the selection toolbar.
Future<void> _selectFirstWord(WidgetTester tester) async {
  await tester.longPressAt(_firstWordAt(tester));
  await tester.pumpAndSettle();
}

String? _text(WidgetTester tester, Key key) {
  final text = tester.widget<Text>(find.byKey(key));
  return text.data ?? text.textSpan?.toPlainText();
}

void _expectHomeTitleStable(
  WidgetTester tester,
  TransitEvent section, {
  required double letterSpacing,
}) {
  final titleKey = HomeKey.transitOrbitSectionTitle(section.id);
  final title = tester.widget<Text>(find.byKey(titleKey));
  expect(title.data, section.masterTitle);
  expect(title.style!.letterSpacing, closeTo(letterSpacing, 0.001));
  expect(_combinedAncestorOpacity(tester, titleKey), closeTo(1, 0.001));

  final imageFilters = <ImageFiltered>[];
  tester.element(find.byKey(titleKey)).visitAncestorElements((ancestor) {
    if (ancestor.widget case final ImageFiltered imageFiltered) {
      imageFilters.add(imageFiltered);
    }
    return true;
  });
  expect(imageFilters, isNotEmpty);
  for (final imageFiltered in imageFilters) {
    final filter = imageFiltered.imageFilter.toString();
    expect(filter, startsWith('ImageFilter.blur(0.0, 0.0'));
  }
}

double _combinedAncestorOpacity(WidgetTester tester, Key key) {
  var opacity = 1.0;
  tester.element(find.byKey(key)).visitAncestorElements((ancestor) {
    if (ancestor.widget case final Opacity layer) opacity *= layer.opacity;
    return true;
  });
  return opacity;
}

String _topicStoryLabel(WidgetTester tester, String sectionId) => tester
    .getSemantics(find.byKey(HomeKey.transitOrbitSectionTopicStory(sectionId)))
    .getSemanticsData()
    .label;

String _topicStoryVisibleText(WidgetTester tester, String sectionId) => tester
    .widget<RichText>(
      find.byKey(HomeKey.transitOrbitSectionTopicStoryText(sectionId)),
    )
    .text
    .toPlainText();

bool _phraseIntersectsViewport(
  WidgetTester tester,
  Key textKey,
  Key viewportKey,
  String phrase,
) => _phraseMatchesViewport(
  tester,
  textKey,
  viewportKey,
  phrase,
  fullyContained: false,
);

bool _phraseMatchesViewport(
  WidgetTester tester,
  Key textKey,
  Key viewportKey,
  String phrase, {
  required bool fullyContained,
}) {
  final finder = find.byKey(textKey);
  final currentText = switch (tester.widget(finder)) {
    final Text text => text.data ?? text.textSpan?.toPlainText() ?? '',
    final RichText text => text.text.toPlainText(),
    _ => throw StateError('Expected a Text or RichText widget for $textKey'),
  };
  final start = currentText.indexOf(phrase);
  if (start < 0) return false;

  final paragraphFinder = tester.widget(finder) is RichText
      ? finder
      : find.descendant(of: finder, matching: find.byType(RichText));
  final paragraph = tester.renderObject(paragraphFinder) as RenderParagraph;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + phrase.length),
  );
  final viewport = tester.getRect(find.byKey(viewportKey));
  final rects = boxes.map((box) {
    final local = box.toRect();
    return Rect.fromPoints(
      paragraph.localToGlobal(local.topLeft),
      paragraph.localToGlobal(local.bottomRight),
    );
  });
  if (fullyContained) {
    return rects.isNotEmpty &&
        rects.every((rect) {
          final visible = rect.intersect(viewport);
          return rect.width - visible.width <= 0.5 &&
              rect.height - visible.height <= 0.5;
        });
  }
  return rects.any((rect) {
    final visible = rect.intersect(viewport);
    return visible.width > 1 && visible.height > 1;
  });
}

double _topicStoryFullOpacity(WidgetTester tester, String sectionId) =>
    (tester
                .widget<RichText>(
                  find.byKey(
                    HomeKey.transitOrbitSectionTopicStoryText(sectionId),
                  ),
                )
                .text
            as TextSpan)
        .style!
        .color!
        .a;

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

List<double> _topicStoryWordOpacities(WidgetTester tester, String sectionId) {
  final richText = tester.widget<RichText>(
    find.byKey(HomeKey.transitOrbitSectionTopicStoryText(sectionId)),
  );
  final spans = (richText.text as TextSpan).children!.whereType<TextSpan>();
  return [
    for (final span in spans)
      if (span.text?.trim().isNotEmpty ?? false) span.style!.color!.a,
  ];
}

void _expectTopicCarousel(
  WidgetTester tester, {
  required TransitEventTopic activeTopic,
  TransitEventTopic? previousTopic,
  TransitEventTopic? nextTopic,
  TextDirection direction = TextDirection.ltr,
  bool canGoPrevious = true,
  bool canGoNext = true,
}) {
  const viewportKey = HomeKey.transitOrbitDetailTopicTabs;
  final viewportRect = tester.getRect(find.byKey(viewportKey));
  final screenWidth =
      tester.view.physicalSize.width / tester.view.devicePixelRatio;
  final activeKey = HomeKey.transitOrbitDetailTopicTab(activeTopic.topicId);
  final activeRect = tester.getRect(find.byKey(activeKey));
  final activeSemantics = tester.getSemantics(find.byKey(activeKey));
  expect(activeRect.width / screenWidth, inInclusiveRange(0.6, 0.7));
  expect(activeRect.center.dx, closeTo(viewportRect.center.dx, 1));
  expect(activeSemantics.getSemanticsData().flagsCollection.isButton, isFalse);
  expect(
    activeSemantics.getSemanticsData().flagsCollection.isSelected ==
        Tristate.isTrue,
    isTrue,
  );
  expect(
    _topicLabelOpacity(
      tester,
      HomeKey.transitOrbitDetailTopicTabLabel(activeTopic.topicId),
    ),
    closeTo(1, 0.001),
  );
  const previousButtonKey = HomeKey.transitOrbitDetailTopicPreviousButton;
  const nextButtonKey = HomeKey.transitOrbitDetailTopicNextButton;
  const previousSlotKey = HomeKey.transitOrbitDetailTopicPreviousSlot;
  const nextSlotKey = HomeKey.transitOrbitDetailTopicNextSlot;
  final previousSlotRect = tester.getRect(find.byKey(previousSlotKey));
  final nextSlotRect = tester.getRect(find.byKey(nextSlotKey));
  expect(previousSlotRect.size, const Size(48, 48));
  expect(nextSlotRect.size, const Size(48, 48));
  expect(previousSlotRect.overlaps(activeRect), isFalse);
  expect(nextSlotRect.overlaps(activeRect), isFalse);

  void expectButton(Key buttonKey, bool isAvailable, Rect slotRect) {
    final buttonFinder = find.byKey(buttonKey);
    if (!isAvailable) {
      expect(buttonFinder, findsNothing);
      return;
    }
    expect(buttonFinder, findsOneWidget);
    expect(tester.getRect(buttonFinder), slotRect);
    expect(tester.widget<IconButton>(buttonFinder).tooltip, isNotEmpty);
    final semantics = tester.getSemantics(buttonFinder).getSemanticsData();
    expect(semantics.flagsCollection.isButton, isTrue);
    expect(semantics.flagsCollection.isEnabled, Tristate.isTrue);
    expect(semantics.rect.width, greaterThanOrEqualTo(48));
    expect(semantics.rect.height, greaterThanOrEqualTo(48));
  }

  expectButton(previousButtonKey, canGoPrevious, previousSlotRect);
  expectButton(nextButtonKey, canGoNext, nextSlotRect);
  void expectFadedNeighbor(TransitEventTopic topic) {
    final tabKey = HomeKey.transitOrbitDetailTopicTab(topic.topicId);
    final labelKey = HomeKey.transitOrbitDetailTopicTabLabel(topic.topicId);
    final tabRect = tester.getRect(find.byKey(tabKey));
    final visibleRect = tabRect.intersect(viewportRect);
    final semantics = tester.getSemantics(find.byKey(tabKey));
    expect(visibleRect.width, greaterThan(0));
    expect(visibleRect.width / tabRect.width, lessThanOrEqualTo(0.15));
    expect(
      semantics.getSemanticsData().flagsCollection.isSelected ==
          Tristate.isTrue,
      isFalse,
    );
    expect(_topicLabelOpacity(tester, labelKey), inInclusiveRange(0.2, 0.5));
  }

  if (previousTopic != null) expectFadedNeighbor(previousTopic);
  if (nextTopic != null) expectFadedNeighbor(nextTopic);
  if (direction == TextDirection.ltr) {
    expect(previousSlotRect.center.dx, lessThan(activeRect.center.dx));
    expect(nextSlotRect.center.dx, greaterThan(activeRect.center.dx));
  } else {
    expect(previousSlotRect.center.dx, greaterThan(activeRect.center.dx));
    expect(nextSlotRect.center.dx, lessThan(activeRect.center.dx));
  }
}

bool _topicArrowEnabled(WidgetTester tester, Key key) =>
    tester
        .getSemantics(find.byKey(key))
        .getSemanticsData()
        .flagsCollection
        .isEnabled ==
    Tristate.isTrue;

double _topicLabelOpacity(WidgetTester tester, Key key) {
  var opacity = 1.0;
  tester.element(find.byKey(key)).visitAncestorElements((ancestor) {
    if (ancestor.widget case final Opacity layer) opacity *= layer.opacity;
    return true;
  });
  return opacity;
}

String _assetName(WidgetTester tester, Key key) =>
    (tester.widget<Image>(find.byKey(key)).image as AssetImage).assetName;

Widget _app({
  required Widget home,
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: theme ?? AppTheme.vedic,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void _phone(WidgetTester tester) {
  if (tester.binding is LiveTestWidgetsFlutterBinding) return;
  tester.view
    ..physicalSize = const Size(390 * 3, 844 * 3)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _pumpDetail(
  WidgetTester tester,
  TransitEvent event, {
  String? initialTopicId,
  DateTime? now,
  DateTime Function()? clock,
  Locale locale = const Locale('en'),
  ThemeData? theme,
  ValueChanged<String>? onAsk,
  ValueChanged<String>? onAskAboutSelection,
  bool settle = true,
}) async {
  _phone(tester);
  await tester.pumpWidget(
    _app(
      locale: locale,
      theme: theme,
      home: RepaintBoundary(
        key: _homeMarkdownEvidence,
        child: TransitOrbitDetailScreen(
          event: event,
          initialTopicId: initialTopicId,
          onAsk: onAsk,
          onAskAboutSelection: onAskAboutSelection,
          clock: clock ?? () => now!,
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> _pumpOrbit(
  WidgetTester tester,
  List<TransitEvent> sections, {
  required int initialIndex,
  bool isVisible = true,
  bool settle = true,
  ValueListenable<double>? bodyWidth,
}) async {
  _phone(tester);
  final resources =
      sections.any((event) => event.planet == AstrologyPlanet.rahu)
      ? await tester.runAsync(
          () => RahuSphereResources.load(const ImageConfiguration()),
        )
      : null;
  final orbit = HomeTransitOrbitScope(
    sections: sections,
    initialIndex: initialIndex,
    loadRahuResources: (_) async => resources!,
    child: Builder(
      builder: (context) => HomeTransitOrbit(
        isVisible: isVisible,
        onViewDetailTopic: (event, topicId) => Navigator.of(
          context,
        ).push(TransitOrbitDetailScreen.route(event, initialTopicId: topicId)),
      ),
    ),
  );
  final body = bodyWidth == null
      ? orbit
      : ValueListenableBuilder<double>(
          valueListenable: bodyWidth,
          child: orbit,
          builder: (context, width, child) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: child),
          ),
        );
  await tester.pumpWidget(
    RepaintBoundary(
      key: _rahuMotionEvidence,
      child: _app(home: Scaffold(body: body)),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}
