// Controlled Calendar visual fixture: the REAL CalendarScreen, cubits and
// HomeScaffold over deterministic fakes; no network, no private data.
//
// Simulator launch: flutter run -t test/visual/calendar_capture_app.dart
// (month status pattern and windows follow Figma 2174:26629, Oct 2026).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lifelight/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:lifelight/data/calendar/models/responses/muhurta_response.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/calendar/i_calendar_repository.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/calendar_screen.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/calendar_background.dart';
import 'package:lifelight/presentation/nav_journal/cubit/journal_tab_cubit.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

import '../support/test_auth_bloc.dart';

// --dart-define=CALENDAR_CAPTURE_LOCALE=vi|en,
// CALENDAR_CAPTURE_STATE=all|partial|none|error|legacy|loading|five-tiers|refresh
void main() {
  const state = String.fromEnvironment(
    'CALENDAR_CAPTURE_STATE',
    defaultValue: 'all',
  );
  const locale = String.fromEnvironment(
    'CALENDAR_CAPTURE_LOCALE',
    defaultValue: 'en',
  );
  // ignore: avoid_redundant_argument_values, prefer_const_constructors
  runApp(CalendarCaptureApp(state: state, locale: locale));
}

/// Fixture states: `all` (full month + 3 windows, Figma Vietnamese copy), `partial` (some days
/// tagged, one window), `none` (no tags, no windows), `error` (reads fail).
class CalendarCaptureApp extends StatefulWidget {
  const CalendarCaptureApp({
    this.state = 'all',
    this.locale = 'en',
    this.textScale = 1.0,
    this.boundaryKey = CalendarKey.captureBoundary,
    super.key,
  });

  final String state;
  final String locale;
  final double textScale;

  /// Key of the RepaintBoundary wrapping the whole HomeScaffold frame.
  final Key boundaryKey;

  @override
  State<CalendarCaptureApp> createState() => _CalendarCaptureAppState();
}

class _CalendarCaptureAppState extends State<CalendarCaptureApp> {
  late final _repository = _FixtureCalendarRepository(state: widget.state);
  late final TestAuthBloc _auth;
  late final CalendarViewCubit _view;
  late final CalendarMonthCubit _month;
  late final CalendarMuhurtaCubit _muhurta;
  final _journalTab = JournalTabCubit();
  final _journalList = JournalListBloc(_EmptyJournalRepository());

  @override
  void initState() {
    super.initState();
    _auth = TestAuthBloc(
      user: UserEntity(
        id: 'visual-calendar-fixture',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: widget.locale,
        timezone: 'Asia/Ho_Chi_Minh',
      ),
    );
    // Figma shows October 2026 with Sat 24 picked.
    _view = CalendarViewCubit(now: DateTime(2026, 10))
      ..dayTapped(DateTime(2026, 10, 24));
    _month = CalendarMonthCubit(_repository);
    _muhurta = CalendarMuhurtaCubit(_repository, _FixtureLocation());
  }

  @override
  void dispose() {
    _auth.close();
    _view.close();
    _month.close();
    _muhurta.close();
    _journalTab.close();
    _journalList.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (_, _) => MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _auth),
        BlocProvider<CalendarViewCubit>.value(value: _view),
        BlocProvider<CalendarMonthCubit>.value(value: _month),
        BlocProvider<CalendarMuhurtaCubit>.value(value: _muhurta),
        BlocProvider<JournalTabCubit>.value(value: _journalTab),
        BlocProvider<JournalListBloc>.value(value: _journalList),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: rootNavigatorKey,
        theme: AppTheme.western,
        locale: Locale(widget.locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(widget.textScale)),
          child: child!,
        ),
        home: RepaintBoundary(
          key: widget.boundaryKey,
          child: HomeScaffold(
            selectedIndex: AppBottomNavDestination.calendar.index,
            onNavigationTap: (_) {},
            background: const CalendarBackground(key: CalendarKey.background),
            body: CalendarScreen(onJournalUnlock: () {}),
          ),
        ),
      ),
    ),
  );
}

/// Figma `2174:26629` day tags for October 2026 (day 1 is Thursday).
const _supportive = AstrologyTag.supportive;
const _neutral = AstrologyTag.neutral;
const _caution = AstrologyTag.caution;
const _octoberTags = <AstrologyTag>[
  _caution, _caution, _caution, //                 1-3
  _neutral, _neutral, _neutral, _neutral, //       4-7
  _supportive, _supportive, _supportive, //        8-10
  _neutral, _caution, _caution, //                 11-13
  _supportive, _supportive, _caution, _supportive, // 14-17
  _neutral, _caution, _neutral, _supportive, //    18-21
  _neutral, _neutral, _supportive, //              22-24
  _supportive, _neutral, _caution, _caution, //    25-28
  _caution, _neutral, _neutral, //                 29-31
];

final class _FixtureCalendarRepository implements ICalendarRepository {
  _FixtureCalendarRepository({required this.state});

  final String state;
  int _monthReads = 0;
  int _hourReads = 0;

  @override
  Future<List<CalendarDaySummary>> loadMonth({
    required DateTime month,
    required AstrologyMode mode,
    required String languageCode,
    String? timezone,
  }) => guardFailure(() async {
    if (state == 'refresh' && _monthReads++ > 0) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    if (state == 'error') {
      throw ApiException.customError(errorMessage: 'fixture month failure');
    }
    if (state == 'none') return const [];
    if (state == 'loading') return Completer<List<CalendarDaySummary>>().future;
    if (state == 'legacy') {
      return PersonalizedCalendarResponse.fromJson({
        'days': [
          for (var index = 0; index < _octoberTags.length; index++)
            {
              'date': DateTime(month.year, month.month, index + 1).toYYYYMMDD(),
              'personal': {
                'supportive': [
                  if (_octoberTags[index] == AstrologyTag.supportive ||
                      (_octoberTags[index] == AstrologyTag.neutral &&
                          index.isEven))
                    'Supportive signal',
                ],
                'cautions': [
                  if (_octoberTags[index] == AstrologyTag.caution ||
                      (_octoberTags[index] == AstrologyTag.neutral &&
                          index.isEven))
                    'Cautionary signal',
                ],
              },
            },
        ],
      }).toEntities();
    }
    final partial = state == 'partial';
    return [
      for (var i = 0; i < _octoberTags.length; i++)
        // Partial: the engine judged only the first half of the month.
        if (!partial || i < 14)
          CalendarDaySummary(
            date: DateTime(month.year, month.month, i + 1),
            tag: _octoberTags[i],
          ),
    ];
  });

  @override
  Future<List<CalendarTimeWindow>> loadMuhurta({
    required DateTime day,
    required MuhurtaPurpose purpose,
    required AstrologyMode mode,
    required double latitude,
    required double longitude,
    required String timezone,
    String? languageCode,
  }) => guardFailure(() async {
    if (state == 'refresh' && _hourReads++ > 0) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    if (state == 'error') {
      throw ApiException.customError(errorMessage: 'fixture hours failure');
    }
    if (state == 'none') return const [];
    if (state == 'five-tiers') {
      return MuhurtaResponse.fromJson({
        'available': true,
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
              'infoTags': ['Purpose-specific timing'],
              'supportiveReasons': <String>[],
              'cautionReasons': <String>[],
            },
        ],
      }).toEntities(day);
    }
    // Figma 2174:26629 copy, kept in Vietnamese for every locale: the source
    // frame has no English translation, so `en` shows the same strings.
    const departure =
        'Thời điểm thuận lợi để khởi hành, đón nhận năng lượng tích cực.';
    const creative =
        'Thời điểm lý tưởng cho công việc sáng tạo, học tập và giải quyết '
        'vấn đề.';
    CalendarTimeWindow window(
      String id,
      (int, int) from,
      (int, int) to,
      String text,
    ) => CalendarTimeWindow(
      id: id,
      start: DateTime(day.year, day.month, day.day, from.$1, from.$2),
      end: DateTime(day.year, day.month, day.day, to.$1, to.$2),
      polarity: CalendarWindowPolarity.lucky,
      description: text,
    );
    return [
      window('w1', (10, 55), (11, 55), departure),
      if (state == 'all') ...[
        window('w2', (13, 40), (14, 55), creative),
        // Figma repeats 13:40 – 14:55 for the third row.
        window('w3', (13, 40), (14, 55), creative),
      ],
    ];
  });
}

final class _FixtureLocation implements ILocationManager {
  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async => LocationCoordinate(
    latitude: 10.7769,
    longitude: 106.7009,
    timestamp: DateTime.utc(2026, 10, 19),
  );

  @override
  Future<LocationPermissionState> ensureLocationPermission() =>
      throw UnimplementedError();

  @override
  Future<void> openLocationSettings() async {}

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

/// Never reads a journal: every lookup is empty.
final class _EmptyJournalRepository implements IJournalRepository {
  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async => JournalEntryPage(
    entries: const [],
    page: page,
    limit: limit,
    total: 0,
    totalPages: 1,
    hasNextPage: false,
    hasPrevPage: false,
  );

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async =>
      const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('journal fixture: ${invocation.memberName}');
}
