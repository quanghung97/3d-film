import 'dart:convert';
import 'dart:io';

import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/identifiers/client_message_id_generator.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_chart_identity.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../test/support/conversation_location_test_doubles.dart';
import '../test/support/fake_lifemap_chart_repository.dart';
import '../test/support/test_auth_bloc.dart';

const _workQuestion =
    'Đợt dịch chuyển này tác động thế nào đến công việc của tôi?';
const _relationshipQuestion =
    'Tôi nên nuôi dưỡng mối quan hệ nào trong giai đoạn này?';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('asks about the chart reading and the selected Upcoming topic', (
    tester,
  ) async {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final user = UserEntity(
      id: 'film-ask',
      hasCompletedOnboarding: true,
      isNewUser: false,
      language: 'vi',
      mode: AstrologyMode.vedic,
      accessMode: AccessMode.lifeMap,
      birthDate: DateTime(1993, 8, 22),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'Asia/Ho_Chi_Minh',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(FakeLifeMapChartRepository(chart: _chart))
      ..add(const LifeMapChartEvent.started());
    addTearDown(auth.close);
    addTearDown(chart.close);
    ConversationDraftArgs? opened;
    final drafts = <ConversationDraftArgs>[];
    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, _) => Scaffold(
                body: SafeArea(
                  child: FilmScreen(
                    chartIdentity: filmChartIdentity(user),
                    isActive: true,
                    skyRepository: const _Sky(),
                    upcomingRepository: const _Upcoming(),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: Routes.conversationList,
              builder: (_, _) => const SizedBox.shrink(),
              routes: [
                GoRoute(
                  path: ':conversationId',
                  builder: (_, state) {
                    final args = state.extra! as ConversationDraftArgs;
                    opened = args;
                    if (!drafts.contains(args)) drafts.add(args);
                    return BlocProvider(
                      create: (_) =>
                          ConversationDetailBloc(
                            _UnusedRepository(),
                            _UnusedCache(),
                            FakeLocationManager(testCoordinate()),
                            testLanguageManager(),
                            const UuidClientMessageIdGenerator(),
                            EventTrackingManager(const NoopAnalyticsService()),
                            user.id,
                            auth,
                          )..add(
                            ConversationDetailEvent.draftStarted(
                              transit: args.transit,
                              mode: args.mode,
                            ),
                          ),
                      child: ConversationDetailScreen(
                        initialMessage: args.question,
                        autoSubmitInitialMessage: args.submitImmediately,
                        isDraft: true,
                        fromFilm: args.fromFilm,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    final appLocale = ValueNotifier(const Locale('vi'));
    addTearDown(appLocale.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => ValueListenableBuilder(
            valueListenable: appLocale,
            builder: (_, locale, _) => MaterialApp.router(
              theme: AppTheme.vedic,
              locale: locale,
              debugShowCheckedModeBanner: false,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    final viewKey = find.byKey(FilmKey.webView);
    await _until(
      tester,
      'mounted its WebView',
      () async => viewKey.evaluate().length == 1,
    );
    final view = tester.widget<WebViewWidget>(viewKey);
    final web = WebViewController.fromPlatform(view.platform.params.controller);
    Future<bool> has(String js) async =>
        (await web.runJavaScriptReturningResult(js)).toString() == 'true';
    Future<void> click(String selector) => web.runJavaScript(
      'document.querySelector(${jsonEncode(selector)}).click()',
    );
    Future<void> tapAsk(String selector) async {
      expect(
        await has('''
          (() => {
            const button = document.querySelector('$selector:enabled');
            const box = button?.getBoundingClientRect();
            return !!box && box.height >= 39 &&
              button.contains(document.elementFromPoint(box.x + box.width / 2, box.y + box.height / 2));
          })()
        '''),
        isTrue,
        reason: 'The Ask button stays visible and reachable in the Film dock.',
      );
      await click(selector);
    }

    Future<void> capture(String state, {bool film = false}) async {
      if (!Platform.isIOS || !const bool.fromEnvironment('FILM_CAPTURE_ASK')) {
        return;
      }
      if (film) {
        await web.runJavaScript('''
          window.filmAskEvidenceReady = false;
          requestAnimationFrame(() => requestAnimationFrame(() => {
            window.filmAskEvidenceReady = true;
          }));
        ''');
        await _until(
          tester,
          'presented the updated Film controls',
          () async =>
              find.byKey(FilmKey.loading).evaluate().isEmpty &&
              await has('window.filmAskEvidenceReady'),
        );
      }
      await tester.pump();
      final date = DateTime.now().toIso8601String();
      final stamp =
          '${date.substring(0, 10).replaceAll('-', '')}-'
          '${date.substring(11, 19).replaceAll(':', '')}';
      final name =
          'film-ask--$state--iphone-17e--${appLocale.value.languageCode}--vedic--$stamp';
      final bytes = await binding.takeScreenshot(name);
      final directory = await getApplicationDocumentsDirectory();
      await File(
        '${directory.path}/$name.png',
      ).writeAsBytes(bytes, flush: true);
    }

    final field = find.byKey(ConversationComposeKey.questionField);
    Future<String> question(int visit) async {
      await _until(tester, 'opened the question composer', () async {
        final fields = field.evaluate();
        if (drafts.length != visit || fields.length != 1) return false;
        final route = ModalRoute.of(fields.single);
        return route?.isCurrent == true &&
            route?.animation?.status == AnimationStatus.completed &&
            await has(
              "document.querySelector('.layer[data-film-inactive]') !== null",
            );
      });
      expect(find.byKey(ConversationDetailKey.filmGuide), findsOneWidget);
      expect(find.byKey(ConversationComposeKey.inputBar), findsOneWidget);
      final title = find.byKey(ConversationComposeKey.askTitle);
      final more = find.byKey(ConversationDetailKey.filmGuideMore);
      expect(
        tester.getTopLeft(field).dy,
        greaterThan(tester.getBottomLeft(title).dy),
      );
      expect(
        tester.getBottomLeft(field).dy,
        lessThan(tester.getTopLeft(more).dy),
      );
      return tester.widget<TextField>(field).controller!.text;
    }

    Future<void> backToFilm() async {
      await tester.tap(find.byKey(AppBarWrapperKey.backButton));
      await _until(
        tester,
        'dismissed the question composer and reactivated Film',
        () async =>
            field.evaluate().isEmpty &&
            await has(
              "document.querySelector('.layer[data-film-inactive]') === null",
            ),
      );
    }

    const allReadings = '[data-film-all-readings]';
    const readingAsk = '.film-reading [data-film-ask]';
    const upcomingAsk = '.film-upcoming-panel [data-film-ask]';
    await _until(
      tester,
      'showed All Readings',
      () => has("document.querySelector('$allReadings') !== null"),
    );
    await click(allReadings);
    await _until(
      tester,
      'showed the reading collection',
      () => has("document.querySelector('.drawer .chip') !== null"),
    );
    final translatedDrawer = await has('''
      [...document.querySelectorAll('.drawer h3')]
        .some(heading => heading.textContent === 'HÀNH TINH') &&
      [...document.querySelectorAll('.drawer .chip span')]
        .some(title => title.textContent === 'Sao Mộc ở Cự Giải')
    ''');
    await capture(
      translatedDrawer
          ? 'after-localized-reading-list'
          : 'before-localized-reading-list',
      film: true,
    );
    expect(
      translatedDrawer,
      isTrue,
      reason: 'The reading catalogue follows the app locale.',
    );
    await web.runJavaScript('''
      [...document.querySelectorAll('.drawer .chip')]
        .find(button => button.querySelector('span')?.textContent === 'Sao Mộc ở Cự Giải').click();
    ''');
    await _until(
      tester,
      'opened Jupiter’s reading',
      () => has('''
        document.querySelector('#film-reading-content')?.lang === 'vi' &&
        document.querySelector('#film-reading-title')?.textContent === 'Sao Mộc ở Cự Giải' &&
        /Sao Mộc ở Cự Giải.*Nhà 5/.test(document.querySelector('.film-caption-markdown')?.textContent)
        '''),
    );
    await capture('after-chart-reading', film: true);
    await tapAsk(readingAsk);
    expect(
      await question(1),
      matches(r'Sao Mộc.*Cự Giải.*[Nn]hà 5.*ảnh hưởng đến tôi như thế nào\?'),
    );
    expect(opened?.mode, AstrologyMode.vedic);
    expect(opened?.submitImmediately, isFalse);
    expect(tester.widget<TextField>(field).enabled, isTrue);
    await capture('after-chart-question');
    await backToFilm();
    await _until(
      tester,
      'restored the same reading',
      () => has(
        "document.querySelector('$readingAsk:enabled') !== null && document.querySelector('#film-reading-title')?.textContent === 'Sao Mộc ở Cự Giải'",
      ),
    );

    await click('[data-film-reading-action="sky"]');
    await _until(
      tester,
      'returned to the chart',
      () => has("document.querySelector('$allReadings') !== null"),
    );
    await click(allReadings);
    await click('.drawer [data-film-upcoming-entry]');
    const event = '[data-upcoming-card="mars-ingress"]';
    await _until(
      tester,
      'loaded the Upcoming event',
      () => has("document.querySelector('$event') !== null"),
    );
    await click(event);
    await click('[data-upcoming-topic="legacy"]');
    await _until(
      tester,
      'hid Ask for a topic without a suggested question',
      () => has('''
        document.querySelector('[data-upcoming-topic="legacy"]')?.getAttribute('aria-pressed') === 'true' &&
        document.querySelector('$upcomingAsk') === null
      '''),
    );
    await click('[data-upcoming-topic="relationships"]');
    await _until(
      tester,
      'activated the relationships topic and its Ask action',
      () => has('''
        document.querySelector('$upcomingAsk:enabled') !== null &&
        document.querySelector('[data-upcoming-topic="relationships"]')?.getAttribute('aria-pressed') === 'true'
      '''),
    );
    await capture('after-upcoming-topic', film: true);
    await tapAsk(upcomingAsk);
    expect(await question(2), _relationshipQuestion);
    expect(opened?.submitImmediately, isFalse);
    expect(opened?.transit?.eventId, 'mars-ingress');
    expect(opened?.transit?.planet, AstrologyPlanet.mars);
    expect(
      opened?.transit?.description,
      'Hãy trò chuyện thẳng thắn với người bạn tin tưởng.',
    );
    await capture('after-upcoming-question');
    await backToFilm();
    await _until(
      tester,
      'restored the selected topic',
      () => has('''
      document.querySelector('$upcomingAsk:enabled') !== null &&
      document.querySelector('[data-upcoming-topic="relationships"]').getAttribute('aria-pressed') === 'true'
    '''),
    );
    await click('[data-upcoming-topic="work"]');
    await _until(
      tester,
      'activated the work topic',
      () => has(
        "document.querySelector('[data-upcoming-topic=work]')?.getAttribute('aria-pressed') === 'true'",
      ),
    );
    await tapAsk(upcomingAsk);
    expect(await question(3), _workQuestion);
    await backToFilm();

    appLocale.value = const Locale('ja');
    await _until(
      tester,
      'reloaded the retained Film in Japanese',
      () => has(
        "document.querySelector('$allReadings')?.textContent === 'すべての解説'",
      ),
    );
    await click(allReadings);
    await _until(
      tester,
      'showed the Japanese reading catalogue',
      () => has('''
        document.querySelector('.drawer')?.lang === 'ja' &&
        [...document.querySelectorAll('.drawer .chip span')]
          .some(title => title.textContent === '蟹座の木星')
      '''),
    );
    await web.runJavaScript('''
      [...document.querySelectorAll('.drawer .chip')]
        .find(button => button.querySelector('span')?.textContent === '蟹座の木星').click();
    ''');
    await _until(
      tester,
      'rendered the Japanese title and reading body',
      () => has('''
        document.querySelector('#film-reading-content')?.lang === 'ja' &&
        document.querySelector('#film-reading-title')?.textContent === '蟹座の木星' &&
        /木星.*蟹座.*第5ハウス/.test(document.querySelector('.film-caption-markdown')?.textContent)
      '''),
    );
    await capture('after-chart-reading', film: true);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<void> _until(
  WidgetTester tester,
  String expected,
  Future<bool> Function() condition,
) async {
  final timer = Stopwatch()..start();
  while (timer.elapsed < const Duration(seconds: 20)) {
    if (await condition()) return;
    await tester.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('Timed out before Film $expected');
}

const _chart = VedicPartnerChartResult(
  ascendant: VedicPartnerChartAscendant(
    sign: ZodiacSign.pisces,
    degree: '14°00′',
  ),
  houses: [
    VedicPartnerChartHouse(
      house: 1,
      sign: ZodiacSign.pisces,
      houseLord: AstrologyPlanet.jupiter,
    ),
    VedicPartnerChartHouse(
      house: 5,
      sign: ZodiacSign.cancer,
      planets: [
        VedicPartnerChartPlanet(
          planet: AstrologyPlanet.jupiter,
          sign: ZodiacSign.cancer,
          degree: '8°00′',
        ),
      ],
    ),
  ],
);

FilmSkySample _sample(int at) => FilmSkySample(
  utcMs: at,
  bodies: const [
    FilmSkyBody(
      planet: AstrologyPlanet.mars,
      longitudeDeg: 350,
      latitudeDeg: 0,
      distanceAu: 1.5,
      longitudeSpeedDegPerDay: 0.5,
    ),
  ],
);

final class _Sky implements IFilmSkyRepository {
  const _Sky();

  @override
  Stream<List<FilmSkySample>> read({
    required int atUtcMs,
    required bool includeTimeline,
  }) => Stream.value([_sample(atUtcMs)]);
}

final class _Upcoming implements IFilmUpcomingRepository {
  const _Upcoming();

  @override
  Stream<FilmUpcoming> read({required int atUtcMs, required String language}) {
    final entry = DateTime.fromMillisecondsSinceEpoch(
      atUtcMs,
      isUtc: true,
    ).add(const Duration(days: 1));
    return Stream.value(
      FilmUpcoming(
        sky: _sample(atUtcMs),
        cards: [
          FilmUpcomingCard(
            id: 'mars-ingress',
            masterTitle: 'Sao Hỏa vào cung Song Ngư',
            sortAtUtc: entry,
            entryAtUtc: entry,
            exitAtUtc: entry.add(const Duration(days: 5)),
            timing: UpcomingTransitTiming.future,
            topics: const [
              TransitEventTopic(
                topicId: 'work',
                label: 'Công việc',
                title: 'Nhịp độ trong công việc',
                narrative:
                    'Dành thời gian để xem lại những ưu tiên quan trọng.',
                chatQuestion: _workQuestion,
              ),
              TransitEventTopic(
                topicId: 'relationships',
                label: 'Mối quan hệ',
                title: 'Lắng nghe nhau',
                narrative: 'Hãy trò chuyện thẳng thắn với người bạn tin tưởng.',
                chatQuestion: _relationshipQuestion,
              ),
              TransitEventTopic(
                topicId: 'legacy',
                label: 'Tổng quan',
                title: 'Tổng quan',
                narrative: 'Bài đọc cũ.',
                chatQuestion: ' ',
              ),
            ],
            scene: FilmUpcomingScene(
              bodyIds: const [AstrologyPlanet.mars],
              eventAtUtc: entry,
            ),
          ),
        ],
      ),
    );
  }
}

final class _UnusedRepository implements IConversationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedCache implements IConversationCache {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
