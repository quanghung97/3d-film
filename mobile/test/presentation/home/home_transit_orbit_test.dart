import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/transit_detail/transit_detail_rahu_art.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_backdrop.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';
import 'package:astara_markdown/astara_markdown.dart';
import '../../visual/ui_evidence_capture.dart';
import '../../support/markdown_contrast.dart';

const _captureBoundary = ValueKey<String>('homeTransitOrbit.evidence');

void main() {
  final sun = _section('sun-1', AstrologyPlanet.sun, DateTime(2026, 9, 20));
  final moon = _section('moon-1', AstrologyPlanet.moon, DateTime(2026, 10));
  final mars = _section('mars-1', AstrologyPlanet.mars, DateTime(2026, 10, 12));
  final venus = _section(
    'venus-1',
    AstrologyPlanet.venus,
    DateTime(2026, 11, 27),
  );
  final sections = [sun, moon, mars, venus];

  setUpAll(loadUiEvidenceFonts);

  testWidgets('rahu cold detail waits once while the source remains static', (
    tester,
  ) async {
    final ready = Completer<RahuSphereResources>();
    var loads = 0;
    final opened = <TransitEvent>[];
    final rahu = _section(
      'rahu-ready',
      AstrologyPlanet.rahu,
      DateTime(2026, 10),
    );
    await _pump(
      tester,
      sections: [rahu],
      onViewDetail: opened.add,
      loadRahuResources: (_) {
        loads++;
        return ready.future;
      },
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(rahu.id)));
    await tester.tap(find.byKey(HomeKey.transitOrbitSection(rahu.id)));
    await tester.pump();
    expect(opened, isEmpty);
    expect(find.byKey(HomeKey.transitOrbitPlanet('rahu')), findsOneWidget);
    expect(loads, 1);
    final resources = await tester.runAsync(
      () => RahuSphereResources.load(const ImageConfiguration()),
    );
    ready.complete(resources!);
    await tester.pumpAndSettle();
    expect(opened, [rahu]);
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(rahu.id)));
    await tester.pump();
    expect(opened, [rahu, rahu]);
    expect(loads, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('rahu pending detail does not navigate after scope disposal', (
    tester,
  ) async {
    final ready = Completer<RahuSphereResources>();
    final opened = <TransitEvent>[];
    final rahu = _section(
      'rahu-disposed',
      AstrologyPlanet.rahu,
      DateTime(2026, 10),
    );
    await _pump(
      tester,
      sections: [rahu],
      onViewDetail: opened.add,
      loadRahuResources: (_) => ready.future,
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(rahu.id)));
    await tester.pumpWidget(const SizedBox.shrink());
    final resources = await tester.runAsync(
      () => RahuSphereResources.load(const ImageConfiguration()),
    );
    ready.complete(resources!);
    await tester.pump();
    expect(opened, isEmpty);
    expect(resources.image.debugDisposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rahu pending detail does not open over a newer route', (
    tester,
  ) async {
    final ready = Completer<RahuSphereResources>();
    final opened = <TransitEvent>[];
    final rahu = _section(
      'rahu-stale-route',
      AstrologyPlanet.rahu,
      DateTime(2026, 10),
    );
    await _pump(
      tester,
      sections: [rahu],
      onViewDetail: opened.add,
      loadRahuResources: (_) => ready.future,
    );
    final orbit = find.byKey(HomeKey.transitOrbit);
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(rahu.id)));
    unawaited(
      Navigator.of(
        tester.element(orbit),
      ).push<void>(MaterialPageRoute(builder: (_) => const SizedBox.shrink())),
    );
    await tester.pumpAndSettle();
    final resources = await tester.runAsync(
      () => RahuSphereResources.load(const ImageConfiguration()),
    );
    ready.complete(resources!);
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('rahu preparation error reports feedback and permits retry', (
    tester,
  ) async {
    final opened = <TransitEvent>[];
    final rahu = _section(
      'rahu-load-error',
      AstrologyPlanet.rahu,
      DateTime(2026, 10),
    );
    final resources = await tester.runAsync(
      () => RahuSphereResources.load(const ImageConfiguration()),
    );
    var loads = 0;
    await _pump(
      tester,
      sections: [rahu],
      onViewDetail: opened.add,
      loadRahuResources: (_) async {
        loads++;
        if (loads < 3) {
          throw StateError('controlled shader preparation failure');
        }
        return resources!;
      },
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(rahu.id)));
    await tester.pump();
    expect(tester.takeException(), isStateError);
    expect(opened, isEmpty);
    expect(find.byKey(HomeKey.transitRahuPreparationError), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitRahuPreparationError)).data,
      AppLocalizations.of(
        tester.element(find.byKey(HomeKey.transitOrbit)),
      )!.somethingWentWrong,
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(rahu.id)));
    await tester.pump();
    expect(opened, [rahu]);
    expect(loads, 3);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('applies preferred focus when an empty scope receives sections', (
    tester,
  ) async {
    await _pump(tester, sections: const []);
    await _pump(tester, sections: sections, initialIndex: 2);
    expect(find.byKey(HomeKey.transitOrbitViewDetail(mars.id)), findsOneWidget);
  });

  testWidgets('accessibility selection survives a new preferred index', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, sections: sections);
    final node = tester.getSemantics(find.byKey(HomeKey.transitOrbitSemantics));
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        viewId: tester.view.viewId,
        nodeId: node.id,
        type: SemanticsAction.increase,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitOrbitViewDetail(moon.id)), findsOneWidget);
    await _pump(tester, sections: sections, initialIndex: 3);
    expect(find.byKey(HomeKey.transitOrbitViewDetail(moon.id)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('focuses the initial section between its neighbours', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    expect(_text(tester, HomeKey.transitOrbitSectionTitle('moon-1')), 'moon-1');
    expect(
      tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitSectionDescription('moon-1')),
          )
          .data,
      'moon-1 reading',
    );
    expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitAsk('moon-1')), findsOne);

    // The neighbours sit on the orbit, without the focused section's links.
    expect(_text(tester, HomeKey.transitOrbitSectionTitle('sun-1')), 'sun-1');
    expect(_text(tester, HomeKey.transitOrbitSectionTitle('mars-1')), 'mars-1');
    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitViewDetail('mars-1')), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitSectionDescription('sun-1')),
      findsNothing,
      reason: 'the previous slot is a compact date-and-title row',
    );

    // Two steps away is off the visible arc.
    expect(find.byKey(HomeKey.transitOrbitSection('venus-1')), findsNothing);

    expect(find.byKey(HomeKey.transitOrbitPlanet('moon')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitPlanet('sun')), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitPlanet('mars')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps Home title blur and letter spacing during its intro', (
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
      topics: const [first, second],
    );

    await _pump(tester, sections: [section], settle: false);
    final titleFinder = find.byKey(
      HomeKey.transitOrbitSectionTitle(section.id),
    );
    final blurFinder = find.byKey(
      HomeKey.transitOrbitSectionTitleBlur(section.id),
    );
    final fadeFinder = find.byKey(
      HomeKey.transitOrbitSectionTitleFade(section.id),
    );
    await tester.pump();

    final openingTitle = tester.widget<Text>(titleFinder);
    expect(openingTitle.data, startsWith('OPENING SIGNAL'));
    expect(openingTitle.maxLines, 2);
    expect(openingTitle.overflow, TextOverflow.ellipsis);
    final openingLetterSpacing = openingTitle.style!.letterSpacing!;
    expect(openingLetterSpacing, closeTo(0.8.sp, 0.001));
    expect(
      tester.widget<ImageFiltered>(blurFinder).imageFilter.toString(),
      startsWith('ImageFilter.blur('),
    );
    expect(tester.widget<Opacity>(fadeFinder).opacity, closeTo(0, 0.001));

    await tester.pump(const Duration(milliseconds: 300));
    final fadingTitle = tester.widget<Text>(titleFinder);
    expect(fadingTitle.style!.letterSpacing, lessThan(openingLetterSpacing));
    expect(tester.widget<Opacity>(fadeFinder).opacity, inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 1200));
    final anchoredTitle = tester.widget<Text>(titleFinder);
    expect(anchoredTitle.data, startsWith('OPENING SIGNAL'));
    expect(anchoredTitle.maxLines, 2);
    expect(anchoredTitle.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('replays the title intro when its transit returns to focus', (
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
      masterTitle: 'Shared master title',
      topics: const [first, second],
    );
    final focusedSections = [sun, section, mars];
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      sections: focusedSections,
      initialIndex: 1,
      settle: false,
    );

    final titleKey = HomeKey.transitOrbitSectionTitle(section.id);
    final fadeKey = HomeKey.transitOrbitSectionTitleFade(section.id);
    final blurKey = HomeKey.transitOrbitSectionTitleBlur(section.id);
    await tester.pump();
    expect(
      tester.widget<Opacity>(find.byKey(fadeKey)).opacity,
      closeTo(0, 0.001),
    );
    await tester.pump(const Duration(milliseconds: 600));
    final originalFocusValue = tester
        .getSemantics(find.byKey(HomeKey.transitOrbitSemantics))
        .getSemanticsData()
        .value;
    final settledLetterSpacing = tester
        .widget<Text>(find.byKey(titleKey))
        .style!
        .letterSpacing!;
    expect(
      tester.widget<Opacity>(find.byKey(fadeKey)).opacity,
      closeTo(1, 0.001),
    );
    expect(
      tester.widget<ImageFiltered>(find.byKey(blurKey)).imageFilter.toString(),
      startsWith('ImageFilter.blur(0.0, 0.0'),
    );

    final focusedNode = tester.getSemantics(
      find.byKey(HomeKey.transitOrbitSemantics),
    );
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        viewId: tester.view.viewId,
        nodeId: focusedNode.id,
        type: SemanticsAction.increase,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .getSemantics(find.byKey(HomeKey.transitOrbitSemantics))
          .getSemanticsData()
          .value,
      isNot(originalFocusValue),
    );

    final nextFocusedNode = tester.getSemantics(
      find.byKey(HomeKey.transitOrbitSemantics),
    );
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        viewId: tester.view.viewId,
        nodeId: nextFocusedNode.id,
        type: SemanticsAction.decrease,
      ),
    );
    var returnedFocusValue = tester
        .getSemantics(find.byKey(HomeKey.transitOrbitSemantics))
        .getSemanticsData()
        .value;
    var returnedTitleOpacity = tester
        .widget<Opacity>(find.byKey(fadeKey))
        .opacity;
    for (
      var frame = 0;
      frame < 120 &&
          (returnedFocusValue != originalFocusValue ||
              returnedTitleOpacity >= 1);
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 16));
      returnedFocusValue = tester
          .getSemantics(find.byKey(HomeKey.transitOrbitSemantics))
          .getSemanticsData()
          .value;
      returnedTitleOpacity = tester
          .widget<Opacity>(find.byKey(fadeKey))
          .opacity;
    }

    expect(returnedFocusValue, originalFocusValue);
    expect(returnedTitleOpacity, lessThan(1));
    expect(
      tester.widget<Text>(find.byKey(titleKey)).style!.letterSpacing,
      greaterThan(settledLetterSpacing),
    );
    expect(
      tester.widget<ImageFiltered>(find.byKey(blurKey)).imageFilter.toString(),
      isNot(startsWith('ImageFilter.blur(0.0, 0.0')),
    );

    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('keeps the master title and streams story words accessibly', (
    tester,
  ) async {
    const first = TransitEventTopic(
      topicId: 'first',
      label: 'First',
      title: 'a\u0302\u0301 topic title',
      narrative: 'First topic narrative',
      chatQuestion: 'Ask about the first topic',
    );
    const second = TransitEventTopic(
      topicId: 'second',
      label: 'Second',
      title: 'Second topic title',
      narrative: 'Second topic narrative',
      chatQuestion: 'Ask about the second topic',
    );
    final section = moon.copyWith(
      masterTitle: 'Shared master title',
      topics: const [first, second],
    );

    final semantics = tester.ensureSemantics();
    await _pump(tester, sections: [section], settle: false);

    final title = find.byKey(HomeKey.transitOrbitSectionTitle(section.id));
    final story = find.byKey(
      HomeKey.transitOrbitSectionTopicStoryText(section.id),
    );
    expect(tester.widget<Text>(title).data, 'Shared master title');
    final initialStory = tester.widget<RichText>(story);
    expect(initialStory.text.toPlainText(), isEmpty);
    expect(
      tester
          .getSemantics(
            find.byKey(HomeKey.transitOrbitSectionTopicStory(section.id)),
          )
          .label,
      first.title,
    );

    await tester.pump(const Duration(milliseconds: 1300));
    final streamingStory = tester.widget<RichText>(story);
    final wordSpans = (streamingStory.text as TextSpan).children!
        .cast<TextSpan>()
        .where((span) => span.toPlainText().trim().isNotEmpty)
        .toList();
    final fullStoryOpacity = tester
        .widget<AstaraMarkdown>(
          find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
        )
        .style!
        .color!
        .a;
    expect(
      streamingStory.text.toPlainText(),
      startsWith('a\u0302\u0301 topic'),
    );
    expect(streamingStory.text.toPlainText(), isNot(first.title));
    expect(wordSpans.length, greaterThan(1));
    expect(wordSpans[0].style!.color!.a, closeTo(fullStoryOpacity, 0.001));
    expect(
      wordSpans
          .skip(1)
          .every(
            (span) =>
                span.style!.color!.a > 0 &&
                span.style!.color!.a < fullStoryOpacity,
          ),
      isTrue,
    );

    expect(
      tester
          .getSemantics(
            find.byKey(HomeKey.transitOrbitSectionTopicStory(section.id)),
          )
          .label,
      first.title,
    );
    await tester.pump(const Duration(milliseconds: 1200));
    final completeStory = tester.widget<RichText>(
      find.byKey(HomeKey.transitOrbitSectionTopicStoryText(section.id)),
    );
    expect(completeStory.text.toPlainText(), first.title);
    expect(
      (completeStory.text as TextSpan).children!
          .cast<TextSpan>()
          .where((span) => span.toPlainText().trim().isNotEmpty)
          .every((span) => span.style!.color!.a == fullStoryOpacity),
      isTrue,
    );
    await tester.pump(const Duration(seconds: 5));
    expect(
      tester
          .widget<RichText>(
            find.byKey(HomeKey.transitOrbitSectionTopicStoryText(section.id)),
          )
          .text
          .toPlainText(),
      first.title,
      reason: 'a single topic settles after its intro without dissolving',
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('reduced motion shows full topic titles and keeps rotation', (
    tester,
  ) async {
    const first = TransitEventTopic(
      topicId: 'first',
      label: 'First',
      title: 'A steady first direction',
      narrative: 'First topic narrative',
      chatQuestion: 'Ask about the first topic',
    );
    const second = TransitEventTopic(
      topicId: 'second',
      label: 'Second',
      title: 'A thoughtful second choice',
      narrative: 'Second topic narrative',
      chatQuestion: 'Ask about the second topic',
    );
    final section = moon.copyWith(
      masterTitle: 'Shared master title',
      topics: const [first, second],
    );

    await _pump(
      tester,
      sections: [section],
      settle: false,
      disableAnimations: true,
    );
    final storyKey = HomeKey.transitOrbitSectionTopicStoryText(section.id);
    final titleKey = HomeKey.transitOrbitSectionTitle(section.id);
    expect(
      tester
          .widget<Opacity>(
            find.byKey(HomeKey.transitOrbitSectionTitleFade(section.id)),
          )
          .opacity,
      closeTo(1, 0.001),
    );
    expect(
      tester
          .widget<ImageFiltered>(
            find.byKey(HomeKey.transitOrbitSectionTitleBlur(section.id)),
          )
          .imageFilter
          .toString(),
      startsWith('ImageFilter.blur(0.0, 0.0'),
    );
    expect(tester.widget<Text>(find.byKey(titleKey)).data, section.masterTitle);
    expect(
      tester.widget<RichText>(find.byKey(storyKey)).text.toPlainText(),
      first.title,
    );
    await tester.pump(const Duration(milliseconds: 6499));
    expect(
      tester.widget<RichText>(find.byKey(storyKey)).text.toPlainText(),
      first.title,
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(
      tester.widget<RichText>(find.byKey(storyKey)).text.toPlainText(),
      second.title,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(HomeKey.transitOrbitSectionTopicStory(section.id)),
          )
          .label,
      second.title,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('pauses the focused title intro in the background', (
    tester,
  ) async {
    const topic = TransitEventTopic(
      topicId: 'relationships',
      label: 'Relationships',
      title: 'A softer way to meet each other',
      narrative: 'You can make room for a steadier conversation.',
      chatQuestion: 'How can I meet them with care?',
    );
    final section = moon.copyWith(
      masterTitle: 'Shared master title',
      topics: const [topic],
    );
    await _pump(tester, sections: [section], settle: false);

    final fadeKey = HomeKey.transitOrbitSectionTitleFade(section.id);
    final titleKey = HomeKey.transitOrbitSectionTitle(section.id);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final openingOpacity = tester.widget<Opacity>(find.byKey(fadeKey)).opacity;
    expect(openingOpacity, inExclusiveRange(0, 1));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    final pausedOpacity = tester.widget<Opacity>(find.byKey(fadeKey)).opacity;
    final pausedLetterSpacing = tester
        .widget<Text>(find.byKey(titleKey))
        .style!
        .letterSpacing!;
    await tester.pump(const Duration(seconds: 3));
    expect(tester.widget<Opacity>(find.byKey(fadeKey)).opacity, pausedOpacity);
    expect(
      tester.widget<Text>(find.byKey(titleKey)).style!.letterSpacing,
      pausedLetterSpacing,
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final resumedLetterSpacing = tester
        .widget<Text>(find.byKey(titleKey))
        .style!
        .letterSpacing!;
    expect(
      tester.widget<Opacity>(find.byKey(fadeKey)).opacity,
      greaterThan(pausedOpacity),
    );
    expect(resumedLetterSpacing, lessThan(pausedLetterSpacing));
    for (var frame = 0; frame < 7; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      tester.widget<Opacity>(find.byKey(fadeKey)).opacity,
      closeTo(1, 0.001),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('scales topic preview geometry after a mounted resize', (
    tester,
  ) async {
    final section = moon.copyWith(masterTitle: 'Shared master title');
    await _pump(tester, sections: [section], settle: false);

    final gapKey = HomeKey.transitOrbitSectionTitleStoryGap(section.id);
    final before = tester.getSize(find.byKey(gapKey)).height;
    tester.view.physicalSize = const Size(960, 2100);
    await tester.pump();
    final after = tester.getSize(find.byKey(gapKey)).height;

    expect(after, isNot(before));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('streams unspaced CJK titles in short grapheme groups', (
    tester,
  ) async {
    const first = TransitEventTopic(
      topicId: 'first',
      label: 'First',
      title: '関係の変化と新たな選択',
      narrative: 'First topic narrative',
      chatQuestion: 'Ask about the first topic',
    );
    final section = moon.copyWith(
      masterTitle: 'Shared master title',
      topics: const [first],
    );
    final semantics = tester.ensureSemantics();
    await _pump(tester, sections: [section], settle: false);
    await tester.pump(const Duration(milliseconds: 1000));

    final story = tester.widget<RichText>(
      find.byKey(HomeKey.transitOrbitSectionTopicStoryText(section.id)),
    );
    final chunks = (story.text as TextSpan).children!
        .cast<TextSpan>()
        .where((span) => span.toPlainText().isNotEmpty)
        .toList();
    final fullStoryOpacity = tester
        .widget<AstaraMarkdown>(
          find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
        )
        .style!
        .color!
        .a;
    expect(story.text.toPlainText(), startsWith('関係の変化と'));
    expect(story.text.toPlainText(), isNot(first.title));
    expect(chunks, hasLength(6));
    expect(chunks.map((span) => span.toPlainText()).join(), '関係の変化と');
    expect(
      chunks.take(3).every((span) => span.style!.color!.a == fullStoryOpacity),
      isTrue,
    );
    expect(
      chunks
          .skip(3)
          .every(
            (span) =>
                span.style!.color!.a > 0 &&
                span.style!.color!.a < fullStoryOpacity,
          ),
      isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(HomeKey.transitOrbitSectionTopicStory(section.id)),
          )
          .label,
      first.title,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('lower preview fades every Markdown run and restores focus', (
    tester,
  ) async {
    final fadedMars = mars.copyWith(
      description:
          'From **6 to 8 October**, you might have seen *more clearly* '
          'how to agree on what each person needs and contributes.',
    );
    await _pump(
      tester,
      sections: [sun, moon, fadedMars, venus],
      initialIndex: 1,
    );
    final key = HomeKey.transitOrbitSectionDescription(fadedMars.id);
    final background = tester.element(find.byKey(key)).appColors.bg.scaffold;
    final renderer = tester.widget<AstaraMarkdown>(find.byKey(key));
    final preview = markdownTextSamples(tester, key, background: background);
    expect(
      preview.map((sample) => sample.text).join(),
      contains('6 to 8 October'),
    );
    expect(
      preview.map((sample) => sample.text).join(),
      contains('more clearly'),
    );
    await _captureTimingTags(tester, 'lower-preview-markdown-opacity');
    for (final sample in preview) {
      final expected = Color.alphaBlend(
        (sample.style.color ?? renderer.style!.color!).withValues(
          alpha: (sample.style.color ?? renderer.style!.color!).a * 0.3,
        ),
        background,
      );
      expect(
        sample.foreground.toARGB32(),
        expected.toARGB32(),
        reason: 'Fade Markdown run ${sample.text}',
      );
    }
    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();
    final focused = markdownTextSamples(tester, key, background: background);
    final focusedRenderer = tester.widget<AstaraMarkdown>(find.byKey(key));
    for (final sample in focused) {
      expect(
        sample.foreground,
        Color.alphaBlend(
          sample.style.color ?? focusedRenderer.style!.color!,
          background,
        ),
        reason: 'Restore full Markdown opacity when focused',
      );
    }
    await _captureTimingTags(tester, 'focused-markdown-restored-opacity');
    expect(tester.takeException(), isNull);
  });

  testWidgets('focused Markdown previews remain readable', (tester) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    for (final section in [moon]) {
      final root = tester.element(
        find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
      );
      var opacity = 1.0;
      root.visitAncestorElements((element) {
        final widget = element.widget;
        if (widget is Opacity) opacity *= widget.opacity;
        return true;
      });
      final foregrounds = <Color>[];
      void inspect(Element element) {
        if (element.widget case RichText(:final text)) {
          void collect(InlineSpan span, TextStyle inherited) {
            final style = inherited.merge(span.style);
            if (span is TextSpan) {
              if (span.text?.contains('${section.id} reading') ?? false) {
                foregrounds.add(style.color!);
              }
              for (final child in span.children ?? const <InlineSpan>[]) {
                collect(child, style);
              }
            }
          }

          collect(text, DefaultTextStyle.of(element).style);
        }
        element.visitChildren(inspect);
      }

      inspect(root);
      expect(foregrounds, isNotEmpty, reason: 'the reading must be rendered');
      final background = root.appColors.bg.scaffold;
      for (final color in foregrounds) {
        final foreground = Color.alphaBlend(
          color.withValues(alpha: color.a * opacity),
          background,
        );
        final contrast =
            (foreground.computeLuminance() + 0.05) /
            (background.computeLuminance() + 0.05);
        expect(
          contrast,
          greaterThanOrEqualTo(4.5),
          reason: '${section.id} includes ancestor opacity $opacity',
        );
      }
    }
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _captureBoundary,
        screen: 'home-transit-orbit',
        state: 'readable-focused-markdown',
        locale: 'en',
        theme: 'western',
      ),
    );
  });

  testWidgets('orbit Markdown headings retain the compact preview metrics', (
    tester,
  ) async {
    final headedMoon = moon.copyWith(description: '## Focusedheading');
    final headedMars = mars.copyWith(description: '## Neighbourheading');
    await _pump(
      tester,
      sections: [sun, headedMoon, headedMars, venus],
      initialIndex: 1,
    );
    for (final section in [headedMoon, headedMars]) {
      final root = tester.element(
        find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
      );
      final markdown = root.widget as AstaraMarkdown;
      final headings = markdownTextSamples(
        tester,
        HomeKey.transitOrbitSectionDescription(section.id),
        background: root.appColors.bg.scaffold,
      ).where((sample) => sample.text.contains('heading'));
      expect(headings, isNotEmpty);
      for (final sample in headings) {
        expect(sample.style.fontSize, markdown.style!.fontSize);
      }
      final heading = markdown.styleSheet!.heading!;
      expect(
        heading.levelPaddings?[2] ?? heading.padding ?? EdgeInsets.zero,
        EdgeInsets.zero,
      );
    }
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _captureBoundary,
        screen: 'home-transit-orbit',
        state: 'preserved-heading-metrics',
        locale: 'en',
        theme: 'western',
      ),
    );
  });

  testWidgets('renders orbit blockquotes without quote styling', (
    tester,
  ) async {
    final quotedMoon = moon.copyWith(
      description: '> **Giữ** đủ ánh sáng cho mục đích của bạn.',
    );
    await _pump(
      tester,
      sections: [sun, quotedMoon, mars, venus],
      initialIndex: 1,
      inScrollingPage: false,
    );

    final description = tester.widget<AstaraMarkdown>(
      find.byKey(HomeKey.transitOrbitSectionDescription(quotedMoon.id)),
    );
    expect(description.data, quotedMoon.description);
    expect(description.styleSheet!.blockQuote!.barWidth, 0);
    expect(description.styleSheet!.blockQuote!.padding, EdgeInsets.zero);
    expect(description.styleSheet!.blockQuote!.margin, EdgeInsets.zero);
    expect(
      description.styleSheet!.blockQuote!.textStyle!.fontStyle,
      isNot(FontStyle.italic),
    );
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _captureBoundary,
        screen: 'home-transit-orbit',
        state: 'plain-blockquote-preview',
        locale: 'vi',
        theme: 'vedic',
      ),
    );
  });

  testWidgets('labels each section with the month and day it happens', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 3);

    expect(_text(tester, HomeKey.transitOrbitSectionMonth('venus-1')), 'Nov');
    expect(_text(tester, HomeKey.transitOrbitSectionDays('venus-1')), '27');
    expect(_text(tester, HomeKey.transitOrbitSectionMonth('mars-1')), 'Oct');
    expect(_text(tester, HomeKey.transitOrbitSectionDays('mars-1')), '12');
  });

  testWidgets('swiping up focuses the next section and brings in its planet', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('mars-1')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitPlanet('mars')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitPlanet('moon')), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitSection('venus-1')),
      findsOne,
      reason: 'the section after Mars rotates into the next slot',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a quick flick moves exactly one section', (tester) async {
    await _pump(tester, sections: sections);

    await tester.fling(
      find.byKey(HomeKey.transitOrbit),
      const Offset(0, -120),
      2000,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')), findsOne);
  });

  testWidgets('swiping down returns to the previous section', (tester) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsOne);
    expect(find.byKey(HomeKey.transitOrbitPlanet('sun')), findsOne);
  });

  for (final section in [sun, moon, mars]) {
    testWidgets('tapping ${section.id} opens its detail directly', (
      tester,
    ) async {
      final viewed = <TransitEvent>[];
      await _pump(
        tester,
        sections: sections,
        initialIndex: 1,
        onViewDetail: viewed.add,
      );

      await tester.tap(find.byKey(HomeKey.transitOrbitSection(section.id)));
      await tester.pumpAndSettle();

      expect(viewed, [section]);
      expect(find.byKey(HomeKey.transitOrbitViewDetail(moon.id)), findsOne);
    });
  }

  testWidgets('still focuses a neighbour when no detail callback is supplied', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 1);
    await tester.tap(find.byKey(HomeKey.transitOrbitSection(mars.id)));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitOrbitViewDetail(mars.id)), findsOne);
  });

  for (final (locale, labels) in [
    (const Locale('vi'), ['Đã xảy ra', 'Đang xảy ra', 'Tương lai']),
    (const Locale('en'), ['Past', 'Ongoing', 'Future']),
  ]) {
    testWidgets(
      'places $locale timing badges beside the date except above focus',
      (tester) async {
        final timed = [
          sun.copyWith(timing: UpcomingTransitTiming.justHappened),
          moon.copyWith(timing: UpcomingTransitTiming.ongoing),
          mars.copyWith(timing: UpcomingTransitTiming.future),
        ];
        await _pump(tester, sections: timed, initialIndex: 1, locale: locale);

        for (final (index, section) in timed.indexed) {
          final badgeKey = HomeKey.transitOrbitSectionTiming(section.id);
          expect(find.byKey(badgeKey), findsOneWidget);
          expect(_text(tester, badgeKey), labels[index]);
          final anchor = tester.getRect(
            find.byKey(
              index == 0
                  ? HomeKey.transitOrbitSectionTitle(section.id)
                  : HomeKey.transitOrbitSectionMonth(section.id),
            ),
          );
          final badge = tester.getRect(find.byKey(badgeKey));
          expect(badge.left, greaterThan(anchor.right));
          expect(badge.top, lessThan(anchor.bottom));
          expect(badge.bottom, greaterThan(anchor.top));
          if (section.timing == UpcomingTransitTiming.ongoing) {
            expect(badge.center.dy, closeTo(anchor.center.dy, 0.5));
          }
          if (index != 0) {
            final title = tester.getRect(
              find.byKey(HomeKey.transitOrbitSectionTitle(section.id)),
            );
            expect(badge.bottom, lessThan(title.top));
          }
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (size, locale, textScale) in [
    (const Size(390, 844), const Locale('en'), 1.0),
    (const Size(390, 844), const Locale('vi'), 1.0),
    (const Size(320, 568), const Locale('vi'), 1.5),
    (const Size(844, 390), const Locale('en'), 1.0),
    (const Size(768, 1024), const Locale('vi'), 1.5),
  ]) {
    testWidgets(
      'right-aligns all timing tags at $size $locale text $textScale',
      (tester) async {
        final timed = [
          sun.copyWith(timing: UpcomingTransitTiming.justHappened),
          moon.copyWith(timing: UpcomingTransitTiming.ongoing),
          mars.copyWith(timing: UpcomingTransitTiming.future),
        ];
        await _pump(
          tester,
          sections: timed,
          initialIndex: 1,
          locale: locale,
          size: size,
          textScaler: TextScaler.linear(textScale),
        );
        if ((locale.languageCode == 'en' && size == const Size(390, 844)) ||
            size == const Size(320, 568)) {
          await _captureTimingTags(
            tester,
            'right-aligned-statuses-text${textScale}x',
            locale: locale.languageCode,
          );
        }
        final right =
            tester.getRect(find.byKey(HomeKey.transitOrbit)).right - 11.r;
        for (final section in timed) {
          final badge = tester.getRect(
            find.byKey(HomeKey.transitOrbitSectionTimingBackground(section.id)),
          );
          expect(badge.right, closeTo(right, 0.5));
          final anchor = tester.getRect(
            find.byKey(
              section == timed.first
                  ? HomeKey.transitOrbitSectionTitle(section.id)
                  : HomeKey.transitOrbitSectionMonth(section.id),
            ),
          );
          expect(badge.left, greaterThanOrEqualTo(anchor.right));
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('keeps the upper ongoing badge on one line with a long title', (
    tester,
  ) async {
    await _pump(
      tester,
      sections: [
        sun.copyWith(
          timing: UpcomingTransitTiming.ongoing,
          title: 'Một tiêu đề rất dài để kiểm tra phần chữ phía trên quỹ đạo',
        ),
        moon,
      ],
      initialIndex: 1,
      locale: const Locale('vi'),
      size: const Size(320, 568),
      textScaler: const TextScaler.linear(1.5),
    );
    final badge = find.byKey(HomeKey.transitOrbitSectionTiming(sun.id));
    expect(tester.widget<Text>(badge).maxLines, 1);
    expect(tester.widget<Text>(badge).softWrap, isFalse);
    final title = tester.widget<Text>(
      find.byKey(HomeKey.transitOrbitSectionTitle(sun.id)),
    );
    expect(title.maxLines, 2);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses one neutral timing tag style across planet skies', (
    tester,
  ) async {
    final timed = [
      sun.copyWith(timing: UpcomingTransitTiming.ongoing),
      moon.copyWith(timing: UpcomingTransitTiming.ongoing),
      mars.copyWith(timing: UpcomingTransitTiming.ongoing),
    ];
    await _pump(tester, sections: timed, initialIndex: 1);
    final colors = tester.element(find.byKey(HomeKey.transitOrbit)).appColors;
    await _captureTimingTags(tester, 'neutral-across-planet-skies');
    for (final section in timed) {
      final container = tester.widget<Container>(
        find.byKey(HomeKey.transitOrbitSectionTimingBackground(section.id)),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, Colors.white.withValues(alpha: 0.1));
      expect(decoration.borderRadius, BorderRadius.circular(4));
      expect(container.constraints, const BoxConstraints.tightFor(height: 28));
      expect(container.padding, const EdgeInsets.symmetric(horizontal: 10));
      final text = tester.widget<Text>(
        find.byKey(HomeKey.transitOrbitSectionTiming(section.id)),
      );
      expect(text.style!.color, colors.text.base.whiteSecondary);
      expect(text.style!.fontFamily, 'Lora');
      expect(text.style!.fontWeight, FontWeight.w400);
      expect(text.style!.fontSize, 12);
      expect(text.style!.height, closeTo(1.28, 0.001));
      expect(text.style!.letterSpacing, 0);
    }
  });

  testWidgets(
    'distinguishes timing statuses only through neutral fill opacity',
    (tester) async {
      final timed = [
        sun.copyWith(
          id: 'sun-past',
          timing: UpcomingTransitTiming.justHappened,
        ),
        sun.copyWith(id: 'sun-ongoing', timing: UpcomingTransitTiming.ongoing),
        sun.copyWith(id: 'sun-future', timing: UpcomingTransitTiming.future),
      ];
      await _pump(tester, sections: timed, initialIndex: 1);
      final backgrounds = [
        for (final section in timed)
          (tester
                      .widget<Container>(
                        find.byKey(
                          HomeKey.transitOrbitSectionTimingBackground(
                            section.id,
                          ),
                        ),
                      )
                      .decoration!
                  as BoxDecoration)
              .color!,
      ];
      for (final (index, background) in backgrounds.indexed) {
        expect(background.r, 1);
        expect(background.g, 1);
        expect(background.b, 1);
        expect(background.a, closeTo([0.05, 0.1, 0.075][index], 0.000001));
      }
      await _captureTimingTags(tester, 'past-ongoing-future-opacity');
    },
  );

  testWidgets('does not invent a timing badge for an unknown entity status', (
    tester,
  ) async {
    await _pump(
      tester,
      sections: [moon.copyWith(timing: UpcomingTransitTiming.unknown)],
    );
    expect(
      find.byKey(HomeKey.transitOrbitSectionTiming(moon.id)),
      findsNothing,
    );
  });

  testWidgets('keeps badge keys unique while the orbit is turning', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 1);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(HomeKey.transitOrbit)),
    );
    await gesture.moveBy(const Offset(0, -30));
    await gesture.moveBy(const Offset(0, -100));
    await tester.pump();
    for (final section in [moon, mars]) {
      final badge = find.byKey(HomeKey.transitOrbitSectionTiming(section.id));
      expect(badge, findsOne);
      expect(tester.widget<Text>(badge).maxLines, 1);
      expect(tester.widget<Text>(badge).softWrap, isFalse);
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'large Vietnamese normal links do not overlap next timing badge',
    (tester) async {
      await _pump(
        tester,
        sections: [
          sun.copyWith(timing: UpcomingTransitTiming.justHappened),
          moon.copyWith(timing: UpcomingTransitTiming.ongoing),
          mars.copyWith(timing: UpcomingTransitTiming.future),
        ],
        initialIndex: 1,
        locale: const Locale('vi'),
        size: const Size(320, 568),
        textScaler: const TextScaler.linear(1.5),
      );
      final ask = tester.getRect(find.byKey(HomeKey.transitOrbitAsk(moon.id)));
      final timing = tester.getRect(
        find.byKey(HomeKey.transitOrbitSectionTiming(mars.id)),
      );
      expect(ask.bottom, lessThan(timing.top));
      final detail = tester.getRect(
        find.byKey(HomeKey.transitOrbitViewDetail(moon.id)),
      );
      expect(detail.bottom, lessThan(ask.top));
      // Keep the orbit mounted while its available viewport changes.
      tester.view.physicalSize =
          const Size(390, 844) * tester.view.devicePixelRatio;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(HomeKey.transitOrbitAsk(moon.id))).bottom,
        lessThan(
          tester
              .getRect(find.byKey(HomeKey.transitOrbitSectionTiming(mars.id)))
              .top,
        ),
      );
    },
  );

  for (final size in [
    const Size(320, 568),
    const Size(844, 390),
    const Size(768, 1024),
  ]) {
    testWidgets('timing badges fit $size with large Vietnamese text', (
      tester,
    ) async {
      await _pump(
        tester,
        sections: [moon.copyWith(timing: UpcomingTransitTiming.ongoing)],
        locale: const Locale('vi'),
        size: size,
        textScaler: const TextScaler.linear(1.5),
      );
      expect(
        _text(tester, HomeKey.transitOrbitSectionTiming(moon.id)),
        'Đang xảy ra',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('leaves a swipe past the last section to the page scroll', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 3);
    final before = tester.getTopLeft(find.byKey(_belowOrbitKey)).dy;

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('venus-1')), findsOne);
    expect(
      tester.getTopLeft(find.byKey(_belowOrbitKey)).dy,
      lessThan(before),
      reason: 'the page scrolls toward the content under the orbit',
    );
  });

  testWidgets('lets the page scroll back before the orbit turns again', (
    tester,
  ) async {
    await _pump(tester, sections: sections, initialIndex: 3);
    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(
      find.byKey(HomeKey.transitOrbitViewDetail('venus-1')),
      findsOne,
      reason: 'the drag returned the page to the top instead of the orbit',
    );
  });

  testWidgets('stretches past an end and springs back when no page scrolls', (
    tester,
  ) async {
    await _pump(tester, sections: sections, inScrollingPage: false);
    final month = find.byKey(HomeKey.transitOrbitSectionMonth('sun-1'));
    final rest = tester.getTopLeft(month);

    final pull = await tester.startGesture(
      tester.getCenter(find.byKey(HomeKey.transitOrbit)),
    );
    await pull.moveBy(const Offset(0, 40));
    await pull.moveBy(const Offset(0, 160));
    await tester.pump();
    expect(
      tester.getTopLeft(month),
      isNot(rest),
      reason: 'the orbit gives a little under the pull',
    );

    await pull.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(month), rest);
    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsOne);
  });

  testWidgets('keeps the focus when swiping down from the first section', (
    tester,
  ) async {
    await _pump(tester, sections: sections);

    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitViewDetail('sun-1')), findsOne);
  });

  testWidgets('reports the focused section from its links', (tester) async {
    final viewed = <String>[];
    final asked = <String>[];
    await _pump(
      tester,
      sections: sections,
      initialIndex: 1,
      onViewDetail: (section) => viewed.add(section.id),
      onAsk: (section) => asked.add(section.id),
    );

    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
    await tester.tap(find.byKey(HomeKey.transitOrbitAsk('moon-1')));
    await tester.pump();

    expect(viewed, ['moon-1']);
    expect(asked, ['moon-1']);
  });

  testWidgets('localizes the links and current date label', (tester) async {
    await _pump(
      tester,
      sections: [
        sun,
        moon.copyWith(timing: UpcomingTransitTiming.ongoing),
        mars,
        venus,
      ],
      initialIndex: 1,
      locale: const Locale('vi'),
    );

    expect(
      _text(tester, HomeKey.transitOrbitViewDetail('moon-1')),
      'Xem chi tiết',
    );
    expect(
      _text(tester, HomeKey.transitOrbitAsk('moon-1')),
      'Hỏi về vận trình này',
    );
    expect(
      _text(tester, HomeKey.transitOrbitSectionMonth('moon-1')),
      'Hiện tại',
    );
  });

  testWidgets('keeps the Moon on the untinted night sky', (tester) async {
    await _pump(tester, sections: sections, initialIndex: 1);

    expect(find.byKey(HomeKey.transitOrbitBackdrop), findsOne);
    expect(find.byKey(HomeKey.transitOrbitBackdropTint), findsNothing);
    expect(
      _assetName(tester, HomeKey.transitOrbitPlanet('moon')),
      'assets/images/transit_orbit/planet_moon.webp',
    );
  });

  // Figma frames 2139:15959 (Sun) … 2153:19690 (Ketu): each planet's art
  // and the overlay tint its frame lays over the shared planet sky.
  const navagraha = [
    (AstrologyPlanet.sun, Color(0xFFFFCF67), 0.4),
    (AstrologyPlanet.mars, Color(0xFFE64C02), 0.4),
    (AstrologyPlanet.mercury, Color(0xFF6070B0), 0.5),
    (AstrologyPlanet.jupiter, Color(0xFF6B3715), 0.5),
    (AstrologyPlanet.venus, Color(0xFFB67222), 0.5),
    (AstrologyPlanet.saturn, Color(0xFFDDC5AD), 0.5),
    (AstrologyPlanet.rahu, Color(0xFF2C435B), 0.5),
    (AstrologyPlanet.ketu, Color(0xFF4D1A04), 0.5),
  ];
  for (final (planet, tint, opacity) in navagraha) {
    testWidgets('draws ${planet.name} with its art and backdrop tint', (
      tester,
    ) async {
      await _pump(
        tester,
        sections: [_section('only', planet, DateTime(2026, 10))],
      );

      expect(
        _assetName(tester, HomeKey.transitOrbitPlanet(planet.name)),
        'assets/images/transit_orbit/planet_${planet.name}.webp',
      );
      expect(
        tester
            .widget<ColorFiltered>(find.byKey(HomeKey.transitOrbitBackdropTint))
            .colorFilter,
        ColorFilter.mode(tint.withValues(alpha: opacity), BlendMode.overlay),
      );
    });
  }
}

/// Content below the orbit, standing in for Home's rectification and Life
/// Map sections so the page has somewhere to scroll.
const _belowOrbitKey = ValueKey<String>('test.belowOrbit');

TransitEvent _section(String id, AstrologyPlanet planet, DateTime occursAt) =>
    TransitEvent(
      id: id,
      planet: planet,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.aries,
      nakshatra: 'Ashwini',
      occursAt: occursAt,
      title: id,
      description: '$id reading',
    );

String? _text(WidgetTester tester, Key key) {
  final text = tester.widget<Text>(find.byKey(key));
  return text.data ?? text.textSpan?.toPlainText();
}

String _assetName(WidgetTester tester, Key key) =>
    (tester.widget<Image>(find.byKey(key)).image as AssetImage).assetName;

Future<void> _captureTimingTags(
  WidgetTester tester,
  String state, {
  String locale = 'en',
}) async {
  if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
  await tester.runAsync(() async {
    final context = tester.element(find.byKey(HomeKey.transitOrbit));
    await Future.wait([
      for (final asset in [
        Assets.images.transitOrbit.backgroundMoon,
        Assets.images.transitOrbit.planetSun,
        Assets.images.transitOrbit.planetMoon,
        Assets.images.transitOrbit.planetMars,
      ])
        precacheImage(asset.provider(), context),
    ]);
  });
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      _captureBoundary,
      screen: 'home-transit-orbit-tags',
      state:
          '${const String.fromEnvironment('UI_EVIDENCE_STATE', defaultValue: 'after')}-$state',
      locale: locale,
      theme: 'vedic',
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required List<TransitEvent> sections,
  int initialIndex = 0,
  Locale locale = const Locale('en'),
  ValueChanged<TransitEvent>? onViewDetail,
  ValueChanged<TransitEvent>? onAsk,
  bool inScrollingPage = true,
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
  bool settle = true,
  bool disableAnimations = false,
  Future<RahuSphereResources> Function(ImageConfiguration)? loadRahuResources,
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final orbit = HomeTransitOrbit(onViewDetail: onViewDetail, onAsk: onAsk);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.vedic,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: textScaler,
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: RepaintBoundary(
            key: _captureBoundary,
            child: HomeTransitOrbitScope(
              sections: sections,
              initialIndex: initialIndex,
              loadRahuResources: loadRahuResources ?? RahuSphereResources.load,
              child: Stack(
                children: [
                  const Positioned.fill(child: HomeTransitOrbitBackdrop()),
                  if (inScrollingPage)
                    LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(
                              height: constraints.maxHeight,
                              child: orbit,
                            ),
                            const SizedBox(key: _belowOrbitKey, height: 600),
                          ],
                        ),
                      ),
                    )
                  else
                    Positioned.fill(child: orbit),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}
