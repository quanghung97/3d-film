import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import 'package:astara/common/widgets/keys/refresh_wrapper_key.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/data/calendar/models/responses/muhurta_response.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/calendar/entities/muhurta_purpose.dart';
import 'package:astara/domain/calendar/entities/calendar_time_window.dart';
import 'package:astara/shared/enums/astrology_tag.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:astara/domain/journal/entities/journal_calendar_day.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/journal/entities/journal_entry_page.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_calendar/calendar_screen.dart';
import 'package:astara/presentation/nav_calendar/widgets/calendar_background.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:astara/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_journal/cubit/journal_tab_cubit.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';

import '../../support/conversation_location_test_doubles.dart';
import '../../support/test_auth_bloc.dart';
import '../../support/fake_calendar_repository.dart';
import '../../support/calendar_phase_fixtures.dart';
import '../../visual/ui_evidence_capture.dart';

/// October 2026, with the 24th as today — the month Figma draws.
final _now = DateTime(2026, 10, 24, 9, 41);

void main() {
  late AppLocalizations en;

  setUpAll(() async {
    await loadUiEvidenceFonts();
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('Calendar header keeps its title without the counsel subtitle', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_Harness());
    await tester.pump();
    await tester.pump();
    await _precacheCalendarImages(tester);

    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
      en.calendarTitle,
    );
    expect(find.byKey(AppBarWrapperKey.description), findsNothing);
    expect(find.byKey(CalendarKey.personalizedTab), findsOneWidget);
    expect(find.byKey(CalendarKey.journalTab), findsOneWidget);
    expect(find.byKey(CalendarKey.month), findsOneWidget);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        CalendarKey.captureBoundary,
        screen: 'calendar-personalized',
        state: 'after-counsel-subtitle-removal',
        locale: 'en',
        theme: 'western',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'selector precedes month and legend always shows all three statuses',
    (tester) async {
      _setViewport(tester);
      final harness = _Harness();
      harness.calendarRepository.monthDays = [
        calendarDayFixture(
          date: DateTime(2026, 10),
          tag: AstrologyTag.supportive,
        ),
        calendarDayFixture(date: DateTime(2026, 10, 3)),
      ];
      await tester.pumpWidget(harness);
      await tester.pump();
      await tester.pump();

      expect(
        tester.getTopLeft(find.byKey(CalendarKey.personalizedTab)).dy,
        lessThan(tester.getTopLeft(find.byKey(CalendarKey.month)).dy),
      );
      expect(
        find.byKey(CalendarKey.statusLegendItem('supportive')),
        findsOneWidget,
      );
      expect(
        find.byKey(CalendarKey.statusLegendItem('caution')),
        findsOneWidget,
      );
      expect(
        find.byKey(CalendarKey.statusLegendItem('neutral')),
        findsOneWidget,
      );
      expect(
        tester
            .getTopLeft(find.byKey(CalendarKey.statusLegendItem('supportive')))
            .dx,
        closeTo(
          tester.getTopLeft(find.byKey(CalendarKey.month)).dx + 6.r + 4.w,
          0.01,
        ),
      );
      expect(find.byKey(CalendarKey.phaseOrderExplanation), findsNothing);
      expect(
        find.byKey(CalendarKey.statusMarker(DateTime(2026, 10))),
        findsOneWidget,
      );
      expect(
        find.byKey(CalendarKey.statusMarker(DateTime(2026, 10, 3))),
        findsNothing,
      );
      expect(
        harness.calendarRepository.monthCalls.single.month,
        DateTime(2026, 10),
      );
      expect(harness.calendarRepository.monthCalls.single.languageCode, 'en');
      expect(tester.takeException(), isNull);
    },
  );

  for (final (locale, width, scale, direction) in [
    ('en', 390.0, 1.0, TextDirection.ltr),
    ('vi', 320.0, 1.5, TextDirection.rtl),
  ]) {
    testWidgets(
      'selected day shows simple canonical phase notes without factor cards in $locale at $width',
      (tester) async {
        tester.view
          ..physicalSize = Size(width, 844)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final harness = _Harness(
          locale: Locale(locale),
          textScale: scale,
          direction: direction,
        );
        final summary = calendarMultiPhaseFixture(DateTime(2026, 10, 24));
        harness.calendarRepository.monthDays = [summary];
        await tester.pumpWidget(harness);
        await tester.pump();
        await tester.pump();
        await _precacheCalendarImages(tester);
        for (final phase in summary.dayTags) {
          expect(
            find.byKey(CalendarKey.phaseMarker(summary.date, phase.startAt)),
            findsOneWidget,
          );
        }
        await tester.tap(find.byKey(CalendarKey.day(summary.date)));
        await tester.pump();
        await tester.pump();
        final expected = locale == 'en'
            ? [
                'Supportive: 00:00 – 08:00',
                'Caution: 08:00 – 16:00',
                'Supportive: 16:00 – 24:00',
              ]
            : [
                'Thuận lợi: 00:00 – 08:00',
                'Thận trọng: 08:00 – 16:00',
                'Thuận lợi: 16:00 – 24:00',
              ];
        double? previousY;
        for (final (index, phase) in summary.dayTags.indexed) {
          final note = find.byKey(CalendarKey.phaseLabel(phase.startAt));
          expect(tester.widget<Text>(note).data, expected[index]);
          final noteStyle = tester.widget<Text>(note).style!;
          final legendStyle = tester
              .widget<Text>(
                find.byKey(CalendarKey.statusLegendItem(phase.tag.name)),
              )
              .style!;
          expect(noteStyle.fontSize, lessThan(legendStyle.fontSize!));
          expect(
            noteStyle,
            tester
                .element(note)
                .textTheme
                .body
                .text6
                .copyWith(color: AppColors.colorC4C4C4),
          );
          expect(
            Color.alphaBlend(noteStyle.color!, Colors.black).computeLuminance(),
            lessThan(
              Color.alphaBlend(
                legendStyle.color!,
                Colors.black,
              ).computeLuminance(),
            ),
          );
          final top = tester.getTopLeft(note).dy;
          if (previousY != null) expect(top, greaterThan(previousY));
          previousY = top;
        }
        expect(find.byKey(CalendarKey.personalReading), findsNothing);
        expect(find.byKey(CalendarKey.phaseOrderExplanation), findsNothing);
        expect(find.byKey(CalendarKey.phaseNotes), findsOneWidget);
        final contentBounds = tester.getRect(find.byKey(CalendarKey.month));
        final notesBounds = tester.getRect(find.byKey(CalendarKey.phaseNotes));
        expect(notesBounds.left, closeTo(contentBounds.left, 0.01));
        expect(notesBounds.width, closeTo(contentBounds.width, 0.01));
        expect(
          tester
              .getTopLeft(
                find.byKey(CalendarKey.statusLegendItem('supportive')),
              )
              .dx,
          closeTo(contentBounds.left + 6.r + 4.w, 0.01),
        );
        for (final phase in summary.dayTags) {
          final note = find.byKey(CalendarKey.phaseLabel(phase.startAt));
          final paragraph = tester.renderObject<RenderParagraph>(note);
          expect(tester.getTopLeft(note).dx, closeTo(contentBounds.left, 0.01));
          expect(paragraph.textAlign, TextAlign.left);
          expect(paragraph.textDirection, TextDirection.ltr);
          expect(
            paragraph.textScaler.scale(
              tester.widget<Text>(note).style!.fontSize!,
            ),
            closeTo(tester.widget<Text>(note).style!.fontSize! * scale, 0.01),
          );
        }
        expect(
          Directionality.of(tester.element(find.byKey(CalendarKey.phaseNotes))),
          direction,
        );
        for (final status in AstrologyTag.values) {
          expect(
            find.byKey(CalendarKey.statusLegendItem(status.name)),
            findsOneWidget,
          );
        }
        final window = harness.muhurta.state.selectedWindows!.single;
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.byKey(CalendarKey.timeWindowRange(window.id)),
              )
              .textDirection,
          TextDirection.ltr,
        );
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            CalendarKey.captureBoundary,
            screen: 'calendar-personalized',
            state: 'simple-phase-notes-text${scale}x-${direction.name}',
            locale: locale,
            theme: 'western',
          ),
        );
        await tester.ensureVisible(find.byKey(CalendarKey.askPriest));
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            CalendarKey.captureBoundary,
            screen: 'calendar-personalized',
            state: 'simple-notes-and-muhurta-text${scale}x-${direction.name}',
            locale: locale,
            theme: 'western',
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'same-mode account changes clear both old calendars before late completion',
    (tester) async {
      _setViewport(tester);
      final harness = _Harness();
      CalendarTimeWindow hours(String id) => CalendarTimeWindow(
        id: id,
        start: _today().add(const Duration(hours: 10)),
        end: _today().add(const Duration(hours: 11)),
        polarity: CalendarWindowPolarity.lucky,
        description: id,
      );
      harness.calendarRepository
        ..hold = true
        ..holdMonth = true
        ..windows = [hours('old-account')]
        ..monthDays = [
          calendarDayFixture(
            date: DateTime(2026, 10, 24),
            tag: AstrologyTag.caution,
          ),
        ];
      await tester.pumpWidget(harness);
      await tester.pump();
      harness.calendarRepository
        ..hold = false
        ..holdMonth = false
        ..windows = [hours('new-account')]
        ..monthDays = [];
      final previousUser = harness.auth.state.user!;
      // An account switch replaces the session; a profile refresh cannot change owners.
      // ignore: invalid_use_of_protected_member
      harness.auth.emit(
        AuthState.authenticated(previousUser.copyWith(id: 'other-account')),
      );
      await tester.pump();
      await tester.pump();
      expect(harness.calendarRepository.calls, hasLength(2));
      expect(harness.calendarRepository.monthCalls, hasLength(2));
      harness.calendarRepository
        ..release()
        ..releaseMonths();
      await tester.pump();
      await tester.pump();
      expect(harness.month.state.days, isEmpty);
      expect(harness.muhurta.state.selectedWindows?.single.id, 'new-account');
      expect(find.byKey(CalendarKey.timeWindow('old-account')), findsNothing);
      expect(find.byKey(CalendarKey.timeWindow('new-account')), findsOneWidget);
      expect(harness.auth.state.user?.id, 'other-account');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'logout clears both calendars while remote logout and old reads are held',
    (tester) async {
      _setViewport(tester);
      final remote = _HeldLogoutRepository();
      final auth = TestAuthBloc(
        authRepository: remote,
        localAuthSession: _PresentSessionStore(),
      );
      final harness = _Harness(auth: auth);
      harness.calendarRepository
        ..hold = true
        ..holdMonth = true
        ..monthDays = [
          calendarDayFixture(
            date: DateTime(2026, 10, 24),
            tag: AstrologyTag.supportive,
          ),
        ];
      await tester.pumpWidget(harness);
      await tester.pump();
      expect(harness.calendarRepository.calls, hasLength(1));
      expect(harness.calendarRepository.monthCalls, hasLength(1));
      auth.add(const AuthEvent.loggedOut());
      await tester.pump();
      await tester.pump();
      expect(auth.isEndingSession, isTrue);
      expect(harness.month.state.status, CalendarMonthStatus.initial);
      expect(harness.muhurta.state.day, isNull);
      expect(harness.calendarRepository.calls, hasLength(1));
      expect(harness.calendarRepository.monthCalls, hasLength(1));
      harness.calendarRepository
        ..release()
        ..releaseMonths();
      await tester.pump();
      await tester.pump();
      expect(harness.month.state.days, isEmpty);
      expect(harness.muhurta.state.windows, isEmpty);
      expect(find.byKey(CalendarKey.askPriest), findsNothing);
      remote.completion.complete();
      await tester.pump();
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        await auth.close();
        await harness.month.close();
        await harness.muhurta.close();
      });
    },
  );

  testWidgets('locale changes clear prior hours and reload EN to VI to EN', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    addTearDown(harness.locale.dispose);
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();
    final window = find.byKey(
      CalendarKey.timeWindow(_todayId(MuhurtaPurpose.fallback)),
    );
    expect(window, findsOneWidget);
    expect(harness.calendarRepository.calls, hasLength(1));

    for (final language in ['vi', 'en']) {
      harness.calendarRepository.hold = true;
      harness.locale.value = Locale(language);
      await tester.pump();
      expect(window, findsNothing);
      await tester.pump();

      expect(window, findsNothing);
      expect(find.byKey(CalendarKey.muhurtaLoading), findsOneWidget);
      expect(
        harness.calendarRepository.calls,
        hasLength(language == 'vi' ? 2 : 3),
      );
      expect(harness.calendarRepository.calls.last.languageCode, language);
      expect(
        harness.calendarRepository.monthCalls.map((call) => call.languageCode),
        language == 'vi' ? ['en', 'vi'] : ['en', 'vi', 'en'],
      );

      harness.calendarRepository.release();
      await tester.pump();
      await tester.pump();
      expect(window, findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('old-language completion never renders after a locale switch', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    addTearDown(harness.locale.dispose);
    CalendarTimeWindow window(String id, String description) =>
        CalendarTimeWindow(
          id: id,
          start: _today().add(const Duration(hours: 10)),
          end: _today().add(const Duration(hours: 11)),
          polarity: CalendarWindowPolarity.lucky,
          description: description,
        );
    harness.calendarRepository
      ..hold = true
      ..windows = [window('old-en', 'English hours')];
    await tester.pumpWidget(harness);
    await tester.pump();
    expect(harness.calendarRepository.calls, hasLength(1));
    harness.calendarRepository
      ..hold = false
      ..windows = [window('current-vi', 'Vietnamese hours')];

    harness.locale.value = const Locale('vi');
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(
      tester
          .widget<Text>(
            find.byKey(CalendarKey.timeWindowDescription('current-vi')),
          )
          .data,
      'Vietnamese hours',
    );

    harness.calendarRepository.release();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(CalendarKey.timeWindow('old-en')), findsNothing);
    expect(
      tester
          .widget<Text>(
            find.byKey(CalendarKey.timeWindowDescription('current-vi')),
          )
          .data,
      'Vietnamese hours',
    );
    expect(harness.calendarRepository.calls.map((call) => call.languageCode), [
      'en',
      'vi',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'pull to refresh reloads the month and selected hours, then waits '
    'for both reads',
    (tester) async {
      _setViewport(tester);
      final harness = _Harness();
      await tester.pumpWidget(harness);
      await tester.pump();
      await tester.pump();
      final day = DateTime(2026, 10, 14);
      await tester.tap(find.byKey(CalendarKey.day(day)));
      await tester.pump();
      await tester.tap(find.byKey(CalendarKey.purposeChip('weddings')));
      await tester.pump();
      await tester.pump();
      final monthCalls = harness.calendarRepository.monthCalls.length;
      final hourCalls = harness.calendarRepository.calls.length;
      harness.calendarRepository
        ..holdMonth = true
        ..hold = true
        ..monthDays = [
          calendarDayFixture(date: day, tag: AstrologyTag.caution),
        ];

      await tester.drag(find.byKey(CalendarKey.month), const Offset(0, 350));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(harness.calendarRepository.monthCalls, hasLength(monthCalls + 1));
      expect(harness.calendarRepository.calls, hasLength(hourCalls + 1));
      expect(harness.calendarRepository.calls.last.day, day);
      expect(
        harness.calendarRepository.calls.last.purpose,
        MuhurtaPurpose.weddings,
      );
      expect(find.byKey(RefreshWrapperKey.indicator), findsOneWidget);
      expect(harness.calendar.state.selectedDay, day);
      expect(harness.calendar.state.month, DateTime(2026, 10));

      harness.calendarRepository.releaseMonths();
      await tester.pump();
      await tester.pump();
      expect(find.byKey(RefreshWrapperKey.indicator), findsOneWidget);
      final dot = tester.widget<DecoratedBox>(
        find.byKey(CalendarKey.statusMarker(day)),
      );
      expect(
        (dot.decoration as BoxDecoration).color,
        AppColors.calendarCaution,
      );

      harness.calendarRepository.release();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);
      expect(harness.muhurta.state.purpose, MuhurtaPurpose.weddings);
      expect(harness.muhurta.state.selectedWindows, isNotEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('pull to refresh recovers from month and hours errors', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    harness.calendarRepository
      ..failMonth = true
      ..fail = true;
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(CalendarKey.monthMessage), findsOneWidget);
    expect(find.byKey(CalendarKey.muhurtaMessage), findsOneWidget);
    harness.calendarRepository
      ..failMonth = false
      ..fail = false;

    await tester.drag(find.byKey(CalendarKey.month), const Offset(0, 350));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(harness.calendarRepository.monthCalls, hasLength(2));
    expect(harness.calendarRepository.calls, hasLength(2));
    expect(find.byKey(CalendarKey.monthMessage), findsNothing);
    expect(find.byKey(CalendarKey.muhurtaMessage), findsNothing);
    expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('canonical phase tags determine dots independently of reasons', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    harness.calendarRepository.monthDays = [
      for (final (day, tag) in [
        (1, AstrologyTag.supportive),
        (2, AstrologyTag.caution),
        (3, AstrologyTag.neutral),
      ])
        calendarDayFixture(
          date: DateTime(2026, 10, day),
          tag: tag,
          periods: [calendarPersonalFixture],
        ),
    ];
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();
    for (final (day, color) in [
      (1, AppColors.calendarSupportive),
      (2, AppColors.calendarCaution),
      (3, AppColors.calendarNeutral),
    ]) {
      final dot = tester.widget<DecoratedBox>(
        find.byKey(CalendarKey.statusMarker(DateTime(2026, 10, day))),
      );
      expect((dot.decoration as BoxDecoration).color, color);
    }
    for (final status in AstrologyTag.values) {
      expect(
        find.byKey(CalendarKey.statusLegendItem(status.name)),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('month loading shimmers and resolves to real status dots', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    harness.calendarRepository
      ..holdMonth = true
      ..monthDays = [
        calendarDayFixture(
          date: DateTime(2026, 10),
          tag: AstrologyTag.supportive,
        ),
        calendarDayFixture(
          date: DateTime(2026, 10, 2),
          tag: AstrologyTag.neutral,
        ),
        calendarDayFixture(
          date: DateTime(2026, 10, 3),
          tag: AstrologyTag.caution,
        ),
      ];
    await tester.pumpWidget(harness);
    await tester.pump();
    expect(
      tester.widget(find.byKey(CalendarKey.monthLoading)),
      isA<AppShimmerV2>(),
    );
    expect(find.byKey(CalendarKey.statusLegend), findsOneWidget);
    harness.calendarRepository.releaseMonths();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(CalendarKey.monthLoading), findsNothing);
    for (final day in [1, 2, 3]) {
      expect(
        find.byKey(CalendarKey.statusMarker(DateTime(2026, 10, day))),
        findsOneWidget,
      );
    }
    for (final status in AstrologyTag.values) {
      expect(
        find.byKey(CalendarKey.statusLegendItem(status.name)),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  for (final available in [true, false]) {
    testWidgets(
      'all five Muhurta qualities and every description line remain visible '
      'with available=$available',
      (tester) async {
        _setViewport(tester);
        final harness = _Harness();
        harness.calendarRepository.windows = MuhurtaResponse.fromJson({
          'available': available,
          'windows': [
            for (final (index, quality) in [
              'HighlySuitable',
              'Suitable',
              'Mixed',
              'Caution',
              'NotRecommended',
            ].indexed)
              {
                'startTime': '${index + 10}:05',
                'endTime': '${index + 10}:55',
                'quality': quality,
                'infoTags': ['Purpose timing', 'Another named hour'],
                'supportiveReasons': [
                  'Support one',
                  'Support two',
                  'Support one',
                ],
                'cautionReasons': ['Caution one', 'Caution two', 'Caution one'],
              },
          ],
        }).toEntities(_now);
        await tester.pumpWidget(harness);
        await tester.pump();
        await tester.pump();
        final labels = [
          en.calendarWindowVeryLucky,
          en.calendarWindowLucky,
          en.calendarWindowNeutral,
          en.calendarWindowCaution,
          en.calendarWindowBadLuck,
        ];
        for (var index = 0; index < labels.length; index++) {
          final id = '${index + 10}:05-${index + 10}:55';
          await tester.dragUntilVisible(
            find.byKey(CalendarKey.timeWindowBadge(id)),
            find.byKey(CalendarKey.personalizedView),
            const Offset(0, -100),
          );
          expect(
            tester
                .widget<Semantics>(find.byKey(CalendarKey.timeWindowBadge(id)))
                .properties
                .label,
            labels[index],
          );
          expect(
            tester
                .widget<Text>(find.byKey(CalendarKey.timeWindowRange(id)))
                .data,
            '${index + 10}:05 – ${index + 10}:55',
          );
          final description = tester.widget<Text>(
            find.byKey(CalendarKey.timeWindowDescription(id)),
          );
          expect(
            description.data,
            [
              'Purpose timing',
              'Another named hour',
              '+ Support one',
              '+ Support two',
              '+ Support one',
              '- Caution one',
              '- Caution two',
              '- Caution one',
            ].join('\n'),
          );
          expect(description.maxLines, isNull);
        }
        expect(harness.calendarRepository.calls, hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Priest footer uses the wide action above its caption', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_Harness());
    await tester.pump();
    await tester.pump();
    await tester.ensureVisible(find.byKey(CalendarKey.askPriest));
    await tester.pump();
    final action = tester.getSize(find.byKey(CalendarKey.askPriest));
    expect(action.width, 342);
    expect(action.height, greaterThanOrEqualTo(52));
    expect(
      tester.getTopLeft(find.byKey(CalendarKey.askPriestCaption)).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.byKey(CalendarKey.askPriest)).dy + 8,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ending auth clears monthly statuses even on Journal', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness(unlocked: true);
    harness.calendarRepository.monthDays = [
      calendarDayFixture(
        date: DateTime(2026, 10),
        tag: AstrologyTag.supportive,
      ),
    ];
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();
    expect(harness.month.state.days, hasLength(1));
    await tester.tap(find.byKey(CalendarKey.journalTab));
    await tester.pump();
    harness.auth.emit(const AuthState.unauthenticated());
    await tester.pump();
    expect(harness.month.state.days, isEmpty);
    expect(harness.month.state.status, CalendarMonthStatus.initial);
  });

  testWidgets('month retry is independent of the loaded time windows', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    harness.calendarRepository.failMonth = true;
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(CalendarKey.monthMessage), findsOneWidget);
    expect(find.byKey(CalendarKey.statusLegend), findsOneWidget);
    expect(harness.calendarRepository.calls, hasLength(1));
    harness.calendarRepository.failMonth = false;
    harness.calendarRepository.monthDays = [
      calendarDayFixture(
        date: DateTime(2026, 10, 2),
        tag: AstrologyTag.neutral,
      ),
    ];
    await tester.tap(find.byKey(CalendarKey.monthRetry));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(CalendarKey.monthMessage), findsNothing);
    expect(find.byKey(CalendarKey.statusLegendItem('neutral')), findsOneWidget);
    expect(harness.calendarRepository.calls, hasLength(1));
  });

  testWidgets('Journal hides personalized markers and the status legend', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness(unlocked: true);
    harness.calendarRepository.monthDays = [
      calendarDayFixture(
        date: DateTime(2026, 10, 14),
        tag: AstrologyTag.supportive,
      ),
    ];
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(CalendarKey.statusLegend), findsOneWidget);
    await tester.tap(find.byKey(CalendarKey.journalTab));
    await tester.pump();
    expect(find.byKey(CalendarKey.statusLegend), findsNothing);
    expect(
      find.byKey(CalendarKey.statusMarker(DateTime(2026, 10, 14))),
      findsNothing,
    );
  });

  testWidgets('opens on Personalized Calendar under the month grid', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_Harness());
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
      en.calendarTitle,
    );
    expect(find.byKey(CalendarKey.month), findsOneWidget);
    expect(find.byKey(CalendarKey.personalizedView), findsOneWidget);
    expect(find.byKey(CalendarKey.journalView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Personalized Calendar reads today\'s Finance hours and lists '
      'them above Ask Priest', (tester) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    expect(
      harness.calendarRepository.calls.single.purpose,
      MuhurtaPurpose.fallback,
    );
    // With no day picked the Calendar shows the real today.
    expect(harness.calendarRepository.calls.single.day, _today());
    expect(
      harness.calendarRepository.calls.single.timezone,
      'Asia/Ho_Chi_Minh',
    );
    final id = _todayId(MuhurtaPurpose.fallback);
    expect(find.byKey(CalendarKey.timeWindow(id)), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(CalendarKey.timeWindowRange(id))).data,
      '10:55 – 11:55',
    );
    // The badge's text is baked into its artwork, so a screen reader reads
    // the window's polarity from the badge's label, as part of its row.
    expect(
      tester.getSemantics(find.byKey(CalendarKey.timeWindow(id))).label,
      startsWith('${en.calendarWindowLucky}\n10:55 – 11:55'),
    );
    final askPriest = find.byKey(CalendarKey.askPriest);
    await tester.dragUntilVisible(
      askPriest,
      find.byKey(CalendarKey.personalizedView),
      const Offset(0, -200),
    );
    expect(askPriest, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('purpose chips name each purpose, the fallback selected first', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_Harness());
    await tester.pump();

    expect(find.byKey(CalendarKey.purposeChips), findsOneWidget);
    final labels = {
      MuhurtaPurpose.finance: en.calendarPurposeFinance,
      MuhurtaPurpose.contract: en.calendarPurposeContract,
      MuhurtaPurpose.construction: en.calendarPurposeConstruction,
      MuhurtaPurpose.business: en.calendarPurposeBusiness,
      MuhurtaPurpose.property: en.calendarPurposeProperty,
    };
    for (final MapEntry(key: purpose, value: label) in labels.entries) {
      final chip = find.byKey(CalendarKey.purposeChip(purpose.name));
      expect(chip, findsOneWidget);
      expect(
        tester.getSemantics(chip),
        isSemantics(
          label: label,
          isButton: true,
          hasTapAction: true,
          isSelected: purpose == MuhurtaPurpose.fallback,
        ),
      );
    }
  });

  for (final locale in ['en', 'vi']) {
    testWidgets('all 12 SDK purpose chips are reachable in $locale', (
      tester,
    ) async {
      _setViewport(tester);
      final harness = _Harness(locale: Locale(locale));
      await tester.pumpWidget(harness);
      await tester.pump();
      await tester.pump();

      final labels = locale == 'en'
          ? {
              'contract': 'Contract',
              'construction': 'Construction',
              'business': 'Business',
              'property': 'Property',
              'weddings': 'Weddings',
              'grandOpening': 'Grand opening',
              'longTravel': 'Long travel',
              'litigation': 'Litigation',
              'medicalTreatment': 'Medical treatment',
              'study': 'Study',
              'finance': 'Finance',
              'other': 'Other',
            }
          : {
              'contract': 'Hợp đồng',
              'construction': 'Xây dựng',
              'business': 'Kinh doanh',
              'property': 'Bất động sản',
              'weddings': 'Cưới hỏi',
              'grandOpening': 'Khai trương',
              'longTravel': 'Đi xa',
              'litigation': 'Kiện tụng',
              'medicalTreatment': 'Điều trị y tế',
              'study': 'Học tập',
              'finance': 'Tài chính',
              'other': 'Khác',
            };
      for (final MapEntry(key: name, value: label) in labels.entries) {
        final chip = find.byKey(CalendarKey.purposeChip(name));
        expect(chip, findsOneWidget);
        // The row scrolls sideways in both directions; bring the chip on
        // screen before tapping instead of dragging one way.
        await tester.ensureVisible(chip);
        await tester.pump();
        expect(chip.hitTestable(), findsOneWidget);
        final callsBefore = harness.calendarRepository.calls.length;
        await tester.tap(chip);
        await tester.pump();
        await tester.pump();
        expect(
          tester.getSemantics(chip),
          isSemantics(
            label: label,
            isButton: true,
            hasTapAction: true,
            isSelected: true,
          ),
        );
        // The fallback chip is already selected and read on open; every
        // other chip makes exactly one new read for its own purpose.
        if (name == MuhurtaPurpose.fallback.name) {
          expect(harness.calendarRepository.calls, hasLength(callsBefore));
        } else {
          expect(harness.calendarRepository.calls, hasLength(callsBefore + 1));
          expect(harness.calendarRepository.calls.last.purpose.name, name);
        }
        expect(
          find.byKey(CalendarKey.timeWindow('$name-${_today().toYYYYMMDD()}')),
          findsOneWidget,
        );
      }
      expect(harness.calendarRepository.calls, hasLength(12));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a chip shows its own hours, and coming back to one already '
      'read that day does not read it again', (tester) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    // The row scrolls sideways; Property starts past the right edge.
    final property = find.byKey(
      CalendarKey.purposeChip(MuhurtaPurpose.property.name),
    );
    await tester.ensureVisible(property);
    await tester.pump();
    await tester.tap(property);
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(CalendarKey.timeWindow(_todayId(MuhurtaPurpose.property))),
      findsOneWidget,
    );
    expect(
      find.byKey(CalendarKey.timeWindow(_todayId(MuhurtaPurpose.fallback))),
      findsNothing,
    );

    final fallback = find.byKey(
      CalendarKey.purposeChip(MuhurtaPurpose.fallback.name),
    );
    await tester.ensureVisible(fallback);
    await tester.pump();
    await tester.tap(fallback);
    await tester.pump();
    expect(
      find.byKey(CalendarKey.timeWindow(_todayId(MuhurtaPurpose.fallback))),
      findsOneWidget,
    );
    expect(harness.calendarRepository.calls.map((call) => call.purpose), [
      MuhurtaPurpose.fallback,
      MuhurtaPurpose.property,
    ]);
  });

  testWidgets('picking another day reads the selected chip for that day', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.day(DateTime(2026, 10, 14))));
    await tester.pump();
    await tester.pump();

    expect(harness.calendarRepository.calls.last.day, DateTime(2026, 10, 14));
    expect(
      find.byKey(CalendarKey.timeWindow('finance-2026-10-14')),
      findsOneWidget,
    );
  });

  testWidgets('shimmers placeholder rows until the hours arrive', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness()..calendarRepository.hold = true;
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    // A shimmer shaped like the hours, not a spinner, so the list keeps
    // its place when they land.
    final loading = find.byKey(CalendarKey.muhurtaLoading);
    expect(loading, findsOneWidget);
    expect(tester.widget(loading), isA<AppShimmerV2>());
    for (var index = 0; index < 3; index++) {
      expect(
        find.byKey(CalendarKey.timeWindowPlaceholder(index)),
        findsOneWidget,
      );
    }
    expect(find.byKey(CalendarKey.askPriest), findsNothing);

    harness.calendarRepository.release();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(CalendarKey.muhurtaLoading), findsNothing);
  });

  testWidgets('a failed read explains itself and retries on tap', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness()..calendarRepository.fail = true;
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(CalendarKey.muhurtaMessage)).data,
      en.calendarMuhurtaLoadFailed,
    );
    harness.calendarRepository.fail = false;
    await tester.tap(find.byKey(CalendarKey.muhurtaRetry));
    await tester.pump();
    await tester.pump();

    expect(harness.calendarRepository.calls, hasLength(2));
    expect(
      find.byKey(CalendarKey.timeWindow(_todayId(MuhurtaPurpose.fallback))),
      findsOneWidget,
    );
  });

  testWidgets('without any location it asks for one instead of reading', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness(location: FakeLocationManager());
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    expect(harness.calendarRepository.calls, isEmpty);
    expect(
      tester.widget<Text>(find.byKey(CalendarKey.muhurtaMessage)).data,
      en.calendarMuhurtaNoLocation,
    );
  });

  testWidgets('Ask Priest opens a conversation draft quoting the shown day', (
    tester,
  ) async {
    _setViewport(tester);
    Object? draftExtra;
    final harness = _Harness();
    harness.calendarRepository.monthDays = [
      calendarMultiPhaseFixture(DateTime(2026, 10, 14)),
    ];
    final router = GoRouter(
      initialLocation: '/calendar',
      routes: [
        GoRoute(path: '/calendar', builder: (context, state) => harness),
        GoRoute(
          path: Routes.conversationDraft,
          builder: (context, state) {
            draftExtra = state.extra;
            return const Scaffold(key: _draftKey);
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(_RoutedApp(router));
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.day(DateTime(2026, 10, 14))));
    await tester.pump();
    await tester.pump();
    final askPriest = find.byKey(CalendarKey.askPriest);
    await tester.ensureVisible(askPriest);
    await tester.pumpAndSettle();
    await tester.tap(askPriest);
    await tester.pumpAndSettle();

    expect(find.byKey(_draftKey), findsOneWidget);
    final args = draftExtra! as ConversationDraftArgs;
    expect(args.transit, isNull);
    expect(args.quote, startsWith('14/10/2026\n'));
    expect(args.quote, contains('10:55 – 11:55 · '));
    expect(args.quote, contains('18:00:00 – 24:00:00'));
    expect(args.quote!.length, lessThanOrEqualTo(500));
    expect(args.quote, isNot(endsWith('…')));
  });

  testWidgets('switching to Journal builds nothing of the journal before the '
      'PIN lets the visit in', (tester) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.journalTab));
    await tester.pump();

    expect(harness.calendar.state.tab, CalendarTab.journal);
    expect(find.byKey(CalendarKey.journalView), findsOneWidget);
    expect(find.byKey(NavJournalKey.shellLoading), findsOneWidget);
    expect(find.byKey(NavJournalKey.listScreen), findsNothing);
    expect(harness.repository.getEntriesCalls, 0);
    expect(harness.repository.calendarMonths, isEmpty);
  });

  testWidgets('an unlocked Journal shows the entries and stars the days that '
      'have one', (tester) async {
    _setViewport(tester);
    final harness = _Harness(tab: CalendarTab.journal, unlocked: true);
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(harness.repository.calendarMonths, ['2026-10']);
    expect(
      find.byKey(CalendarKey.journalMarker(DateTime(2026, 10, 14))),
      findsOneWidget,
    );
    expect(
      find.byKey(CalendarKey.journalMarker(DateTime(2026, 10, 15))),
      findsNothing,
    );
  });

  testWidgets('Journal entries and month share one scroll without moving '
      'the Personalized Calendar position', (tester) async {
    _setViewport(tester);
    final harness = _Harness(tab: CalendarTab.journal, unlocked: true);
    harness.repository.entries = [
      for (var index = 0; index < 12; index++)
        JournalEntry(
          id: 'scroll-$index',
          calendarDayId: 'day-$index',
          body: 'A controlled journal entry for the scrolling journey.',
          title: 'Journal entry $index',
          entryTimestamp: _now,
          createdAt: _now,
          updatedAt: _now,
        ),
    ];
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    await tester.runAsync(() async {
      final root = tester.element(find.byKey(CalendarKey.captureBoundary));
      final images = <ImageProvider>[];
      void collectImages(Element element) {
        if (element.widget case Image(:final image)) images.add(image);
        element.visitChildren(collectImages);
      }

      collectImages(root);
      for (final image in images) {
        await precacheImage(image, root).timeout(const Duration(seconds: 5));
      }
    });
    await tester.pump();
    final month = find.byKey(CalendarKey.month);
    final initialMonthTop = tester.getTopLeft(month).dy;
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        CalendarKey.captureBoundary,
        screen: 'calendar-journal',
        state: 'after-initial',
        locale: 'en',
        theme: 'western',
      ),
    );
    await tester.drag(
      find.byKey(NavJournalKey.listScrollable),
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    final journalMonthTop = tester.getTopLeft(month).dy;
    expect(journalMonthTop, lessThan(initialMonthTop - 80));
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        CalendarKey.captureBoundary,
        screen: 'calendar-journal',
        state: 'after-shared-scroll',
        locale: 'en',
        theme: 'western',
      ),
    );

    harness.calendar.tabSelected(CalendarTab.personalized);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(month).dy, closeTo(initialMonthTop, 1));
    expect(find.byKey(CalendarKey.journalView), findsNothing);

    await tester.drag(find.byKey(CalendarKey.month), const Offset(0, -80));
    await tester.pumpAndSettle();
    final personalizedMonthTop = tester.getTopLeft(month).dy;
    harness.calendar.tabSelected(CalendarTab.journal);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(month).dy, closeTo(journalMonthTop, 1));

    harness.calendar.tabSelected(CalendarTab.personalized);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(month).dy, closeTo(personalizedMonthTop, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty Journal content scrolls with the month grid', (
    tester,
  ) async {
    _setViewport(tester);
    tester.view.physicalSize = const Size(390, 600);
    final harness = _Harness(tab: CalendarTab.journal, unlocked: true);
    await tester.pumpWidget(harness);
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.byKey(CalendarKey.month)).dy;
    await tester.drag(
      find.byKey(NavJournalKey.emptyState),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(CalendarKey.month)).dy,
      lessThan(before - 50),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Personalized Calendar never shows the journal\'s markers', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness(tab: CalendarTab.journal, unlocked: true);
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.personalizedTab));
    await tester.pump();

    expect(
      find.byKey(CalendarKey.journalMarker(DateTime(2026, 10, 14))),
      findsNothing,
    );
  });

  testWidgets('clearing the selected day restores today notes and Muhurta', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    final today = _today();
    final picked = DateTime(today.year, today.month, today.day == 1 ? 2 : 1);
    final todaySummary = calendarDayFixture(
      date: today,
      tag: AstrologyTag.neutral,
    );
    final pickedSummary = calendarDayFixture(
      date: picked,
      tag: AstrologyTag.supportive,
    );
    final todayNote = find.byKey(
      CalendarKey.phaseLabel(todaySummary.dayTags.single.startAt),
    );
    final pickedNote = find.byKey(
      CalendarKey.phaseLabel(pickedSummary.dayTags.single.startAt),
    );
    harness.calendar.monthChanged(
      (today.year - _now.year) * 12 + today.month - _now.month,
    );
    harness.calendarRepository.monthDays = [todaySummary, pickedSummary];
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();
    expect(tester.widget<Text>(todayNote).data, 'Neutral: 00:00 – 24:00');
    expect(harness.muhurta.state.day, today);

    final day = find.byKey(CalendarKey.day(picked));
    await tester.tap(day);
    await tester.pump();
    await tester.pump();
    expect(harness.calendar.state.selectedDay, picked);
    expect(tester.widget<Text>(pickedNote).data, 'Supportive: 00:00 – 24:00');
    expect(todayNote, findsNothing);
    expect(harness.muhurta.state.day, picked);

    await tester.tap(day);
    await tester.pump();
    await tester.pump();
    expect(harness.calendar.state.selectedDay, isNull);
    expect(tester.widget<Text>(todayNote).data, 'Neutral: 00:00 – 24:00');
    expect(pickedNote, findsNothing);
    expect(harness.muhurta.state.day, today);
  });

  testWidgets('the chevrons turn the month', (tester) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.nextMonth));
    await tester.pump();
    expect(harness.calendar.state.month, DateTime(2026, 11));

    await tester.tap(find.byKey(CalendarKey.prevMonth));
    await tester.tap(find.byKey(CalendarKey.prevMonth));
    await tester.pump();
    expect(harness.calendar.state.month, DateTime(2026, 9));
  });
}

const _draftKey = ValueKey<String>('test.conversationDraft');

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// [FakeCalendarRepository]'s window id for [purpose] on the real today.
String _todayId(MuhurtaPurpose purpose) =>
    '${purpose.name}-${_today().toYYYYMMDD()}';

/// [_Harness]'s app shell driven by a router, for the Ask Priest push.
class _RoutedApp extends StatelessWidget {
  const _RoutedApp(this.router);

  final GoRouter router;

  @override
  Widget build(BuildContext context) => ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp.router(
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The Calendar with the state the home shell would give it.
// ignore: must_be_immutable
class _Harness extends StatelessWidget {
  _Harness({
    CalendarTab tab = CalendarTab.personalized,
    bool unlocked = false,
    FakeLocationManager? location,
    Locale locale = const Locale('en'),
    TestAuthBloc? auth,
    this.textScale = 1,
    this.direction = TextDirection.ltr,
  }) : auth = auth ?? TestAuthBloc(),
       locale = ValueNotifier(locale),
       calendar = CalendarViewCubit(initialTab: tab, now: _now),
       gate = JournalTabCubit() {
    if (unlocked) gate.unlocked(gate.entered());
    journal = JournalListBloc(repository);
    muhurta = CalendarMuhurtaCubit(
      calendarRepository,
      location ?? FakeLocationManager(testCoordinate()),
    );
    month = CalendarMonthCubit(calendarRepository);
  }

  final ValueNotifier<Locale> locale;
  final repository = _JournalRepository();
  final calendarRepository = FakeCalendarRepository();
  final TestAuthBloc auth;
  final double textScale;
  final TextDirection direction;
  final CalendarViewCubit calendar;
  final JournalTabCubit gate;
  late final JournalListBloc journal;
  late final CalendarMuhurtaCubit muhurta;
  late final CalendarMonthCubit month;

  /// The Calendar under the shell's providers, without an app around it.
  Widget get screen => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: calendar),
      BlocProvider.value(value: gate),
      BlocProvider.value(value: journal),
      BlocProvider<AuthBloc>.value(value: auth),
      BlocProvider.value(value: muhurta),
      BlocProvider.value(value: month),
    ],
    child: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CalendarBackground(),
          CalendarScreen(onJournalUnlock: () {}),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Inside a router the app already exists.
    if (Router.maybeOf(context) != null) return screen;
    return ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, locale, _) => MaterialApp(
          theme: AppTheme.western,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => Directionality(
            textDirection: direction,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
          home: RepaintBoundary(
            key: CalendarKey.captureBoundary,
            child: screen,
          ),
        ),
      ),
    );
  }
}

final class _JournalRepository implements IJournalRepository {
  int getEntriesCalls = 0;
  final calendarMonths = <String>[];
  List<JournalEntry> entries = const [];

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    getEntriesCalls++;
    return JournalEntryPage(
      entries: entries,
      page: 1,
      limit: 20,
      total: entries.length,
      totalPages: entries.isEmpty ? 0 : 1,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async {
    calendarMonths.add(month);
    return const [JournalCalendarDay(day: '2026-10-14', hasJournal: true)];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _HeldLogoutRepository implements IAuthRepository {
  final completion = Completer<void>();
  @override
  Future<void> logout() => completion.future;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _PresentSessionStore extends LocalAuthSessionStore {
  _PresentSessionStore() : super(_CalendarSecureStore());
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<void> clear() async {}
}

final class _CalendarSecureStore implements SecureStore {
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<void> delete(String key) async {}
}

Future<void> _precacheCalendarImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    final root = tester.element(find.byKey(CalendarKey.captureBoundary));
    final images = <ImageProvider>[];
    void walk(Element element) {
      if (element.widget case Image(:final image)) images.add(image);
      element.visitChildren(walk);
    }

    walk(root);
    for (final image in images) {
      await precacheImage(image, root);
    }
  });
  await tester.pump();
}
