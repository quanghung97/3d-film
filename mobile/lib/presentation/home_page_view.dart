import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/screen_view_tracker.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/scaffold/home_scaffold.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:astara/common/widgets/loading/app_loading.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/toast/app_toast_type.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/conversation_ask_screen.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_night_backdrop.dart';
import 'package:astara/presentation/nav_calendar/calendar_screen.dart';
import 'package:astara/presentation/nav_calendar/widgets/calendar_background.dart';
import 'package:astara/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:astara/presentation/nav_chart/chart_screen.dart';
import 'package:astara/presentation/film/film_screen.dart';
import 'package:astara/presentation/film/model/film_chart_identity.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/nav_home/cubit/home_page_controller_cubit.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_home/home_transit_orbit_screen.dart';
import 'package:astara/presentation/nav_home/home_upcoming/home_upcoming_screen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/home_shell/widgets/home_sidebar.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:astara/presentation/nav_journal/cubit/journal_tab_cubit.dart';
import 'package:astara/presentation/nav_journal/journal_pin/journal_pin_screen.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:astara/presentation/nav_profile/profile_screen.dart';
import 'package:astara/presentation/home_dependencies.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/synastry/synastry_screen.dart';

/// Post-auth landing screen.
class HomePageView extends StatelessWidget {
  const HomePageView({
    required this.dependencies,
    this.initialIndex,
    this.initialCalendarTab = CalendarTab.personalized,
    this.user,
    this.notificationNavigation,
    this.screenTracking,
    this.sidebarNavigation = false,
    super.key,
  });

  /// Everything the shell and its tabs need from the container, resolved once
  /// at the route composition boundary. Nothing below this widget reaches for
  /// the service locator.
  final HomeDependencies dependencies;

  /// The page shown when the home shell is first built.
  final int? initialIndex;

  /// The Calendar sub-tab shown first — Journal for the journal deep link.
  final CalendarTab initialCalendarTab;

  /// Current authenticated profile, supplied by the route composition boundary.
  final UserEntity? user;

  final NotificationNavigationService? notificationNavigation;
  final ScreenViewTracker? screenTracking;
  final bool sidebarNavigation;

  @override
  Widget build(BuildContext context) {
    final initialIndex =
        this.initialIndex ?? AppBottomNavDestination.home.index;
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomePageControllerCubit>(
          create: (_) => HomePageControllerCubit(initialPage: initialIndex),
        ),
        BlocProvider<JournalTabCubit>(create: (_) => JournalTabCubit()),
        BlocProvider<CalendarViewCubit>(
          create: (_) => CalendarViewCubit(initialTab: initialCalendarTab),
        ),
        BlocProvider<CalendarMuhurtaCubit>(
          create: (_) => dependencies.createCalendarMuhurta(),
        ),
        BlocProvider<CalendarMonthCubit>(
          create: (_) => dependencies.createCalendarMonth(),
        ),
        BlocProvider<NotificationStatusCubit>(
          lazy: false,
          create: (_) {
            final cubit = dependencies.createNotificationStatus();
            if (initialIndex == AppBottomNavDestination.profile.index) {
              unawaited(cubit.load());
            }
            return cubit;
          },
        ),
      ],
      child: _HomeScreenView(
        sidebarNavigation: sidebarNavigation,
        dependencies: dependencies,
        user: user,
        notificationNavigation: notificationNavigation,
        screenTracking: screenTracking,
      ),
    );
  }
}

class _HomeScreenView extends StatefulWidget {
  const _HomeScreenView({
    required this.dependencies,
    required this.sidebarNavigation,
    this.user,
    this.notificationNavigation,
    this.screenTracking,
  });

  final HomeDependencies dependencies;
  final bool sidebarNavigation;
  final UserEntity? user;
  final NotificationNavigationService? notificationNavigation;
  final ScreenViewTracker? screenTracking;

  @override
  State<_HomeScreenView> createState() => _HomeScreenViewState();
}

class _HomeScreenViewState extends State<_HomeScreenView>
    with WidgetsBindingObserver {
  PageController? _pageController;
  int _profileReturnIndex = AppBottomNavDestination.home.index;
  int _askReturnIndex = AppBottomNavDestination.home.index;

  bool _backgrounded = false;
  bool _pinOpen = false;
  bool _journalEntryPending = false;
  Timer? _journalKeepalive;
  VoidCallback? _unbindNotificationNavigation;

  IJournalRepository get _journal => widget.dependencies.journalRepository;
  JournalTabCubit get _journalTab => context.read<JournalTabCubit>();
  CalendarViewCubit get _calendarView => context.read<CalendarViewCubit>();

  /// Whether [page] shows the journal with the Calendar on [tab]: the PIN gate
  /// applies to the Calendar's Journal sub-tab only.
  bool _showsJournal(int page, CalendarTab tab) =>
      page == AppBottomNavDestination.calendar.index &&
      tab == CalendarTab.journal;

  bool get _onJournal => _showsJournal(
    context.read<HomePageControllerCubit>().state.page,
    _calendarView.state.tab,
  );

  late final Map<InterpretationDomain, InterpretationDeepDiveBloc>
  _deepDiveBlocs;

  late ValueNotifier<InterpretationDomain> _currentDomainNotifier;

  void _initialBlocsData() {
    final user = context.read<AuthBloc>().state.user!;

    _deepDiveBlocs = {
      for (final domain in InterpretationDomain.values)
        domain: widget.dependencies.createDeepDive(domain),
    };

    if (user.hasVerifiedBirthTime) {
      _deepDiveBlocs[InterpretationDomain.summary]!.add(
        InterpretationDeepDiveEvent.started(user: user),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _initialBlocsData();
    final auth = context.read<AuthBloc>();
    if (auth.state.paymentState == null &&
        !auth.state.isRefreshingEntitlement &&
        auth.state.entitlementRefreshError == null) {
      auth.add(const AuthEvent.entitlementRefreshRequested());
    }
    WidgetsBinding.instance.addObserver(this);
    _currentDomainNotifier = ValueNotifier(InterpretationDomain.summary);
    _setJournalReadAccess(authorized: false);

    if (_onJournal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _enterJournal();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reportSelectedScreen();
    _unbindNotificationNavigation?.call();
    final navigation = widget.notificationNavigation;
    if (navigation == null) return;
    final homeRoute = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    final shellRoute = ModalRoute.of(navigator.context);
    final router = GoRouter.of(context);
    if (homeRoute == null) return;
    _unbindNotificationNavigation = navigation.bindHomeNavigation((
      location,
      isSessionCurrent,
    ) async {
      bool isActive() {
        if (!mounted || !homeRoute.isActive) return false;
        bool containsHome(List<RouteMatchBase> matches) => matches.any(
          (match) =>
              match.pageKey == (homeRoute.settings as Page).key ||
              match is ShellRouteMatch && containsHome(match.matches),
        );
        return containsHome(router.routerDelegate.currentConfiguration.matches);
      }

      if (!isActive()) return false;
      // Home lives in the shell navigator; Notifications and the PIN popup
      // cover the shell on the root navigator. Reveal both before selecting.
      while (isSessionCurrent() &&
          isActive() &&
          (!homeRoute.isCurrent ||
              shellRoute != null && !shellRoute.isCurrent)) {
        final coveringNavigator = shellRoute != null && !shellRoute.isCurrent
            ? shellRoute.navigator!
            : navigator;
        Route<dynamic>? coveringRoute;
        coveringNavigator.popUntil((route) {
          coveringRoute = route;
          return true;
        });
        if (!await coveringNavigator.maybePop()) return true;
        await WidgetsBinding.instance.endOfFrame;
        if (coveringRoute?.isActive ?? true) return true;
      }
      if (!mounted || !isSessionCurrent() || !isActive()) return true;
      if (location == Routes.conversationList) {
        _onNavigationTap(AppBottomNavDestination.ask.index);
        context.read<ConversationListBloc>().add(
          const ConversationListEvent.refreshed(),
        );
        unawaited(router.push<void>(Routes.conversationHistory));
      } else {
        if (location == Routes.calendarTab) {
          _calendarView.tabSelected(CalendarTab.personalized);
          _onNavigationTap(AppBottomNavDestination.calendar.index);
          return true;
        }
        _onNavigationTap(AppBottomNavDestination.calendar.index);
        // Finish the page change before the sub-tab listener enters Journal.
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || !isSessionCurrent() || !isActive()) return true;
        if (_calendarView.state.tab != CalendarTab.journal) {
          _calendarView.tabSelected(CalendarTab.journal);
        } else if (!_journalTab.state.authorized && !_pinOpen) {
          _enterJournal();
        }
      }
      return true;
    });
  }

  @override
  void dispose() {
    _unbindNotificationNavigation?.call();
    WidgetsBinding.instance.removeObserver(this);
    _journalKeepalive?.cancel();
    _pageController?.dispose();

    _currentDomainNotifier.dispose();

    for (final bloc in _deepDiveBlocs.values) {
      bloc.close();
    }

    super.dispose();
  }

  void _onPageChanged(int index) {
    final previous = context.read<HomePageControllerCubit>().state.page;
    context.read<HomePageControllerCubit>().pageChanged(index);
    if (previous != index && index == AppBottomNavDestination.profile.index) {
      unawaited(context.read<NotificationStatusCubit>().load());
    }
    final tab = _calendarView.state.tab;
    final wasOnJournal = _showsJournal(previous, tab);
    final nowOnJournal = _showsJournal(index, tab);
    if (wasOnJournal && !nowOnJournal && _journalTab.state.authorized) {
      _concealJournal();
    } else if (nowOnJournal && !wasOnJournal && !_journalEntryPending) {
      _enterJournal();
    }
  }

  void _setJournalReadAccess({required bool authorized, bool refresh = true}) {
    final view = _calendarView.state;
    context.read<JournalListBloc>().setVisitAccess(
      visit: _journalTab.state.visit,
      authorized: authorized,
      month: view.month,
      selectedDay: view.selectedDay,
      refresh: refresh,
    );
  }

  void _concealJournal() {
    _journalKeepalive?.cancel();
    _journalEntryPending = false;
    _journalTab.left();
    _setJournalReadAccess(authorized: false);
    unawaited(_journal.lock());
    if (_pinOpen) Navigator.of(context, rootNavigator: true).pop(false);
  }

  void _enterJournal() {
    _journalEntryPending = true;
    final visit = _journalTab.entered();
    _setJournalReadAccess(authorized: false);
    _journal.clearLease();
    if (_pinOpen) return;
    unawaited(_requestJournalPin(visit));
  }

  Future<void> _requestJournalPin(int attempt) async {
    if (_pinOpen || !mounted) return;
    _pinOpen = true;
    try {
      final gate = context.read<JournalGateBloc>();
      gate.add(const JournalGateEvent.started(requirePin: true));
      final unlocked = await AppDialogWrapper.showFullHeightDialog<bool>(
        context: context,
        routeSettings: const RouteSettings(name: Routes.journalPin),
        content: (_) => BlocProvider<JournalGateBloc>.value(
          value: gate,
          child: const JournalPinScreen(inTab: true),
        ),
      );
      if (!mounted || attempt != _journalTab.state.visit || _backgrounded) {
        return;
      }
      if (unlocked != true) {
        // Dismissed without unlocking. The user stays on Journal rather than
        // being moved elsewhere, so the tab has to say why it is empty and
        // offer the way back in.
        _journalTab.dismissed(attempt);
        return;
      }
      _journalTab.unlocked(attempt);
      _setJournalReadAccess(authorized: true);
      _startJournalKeepalive(attempt);
    } finally {
      _pinOpen = false;
      final reopen =
          mounted &&
          !_backgrounded &&
          _journalEntryPending &&
          attempt != _journalTab.state.visit &&
          _onJournal;
      _journalEntryPending = false;
      if (reopen) _enterJournal();
    }
  }

  Future<void> _resumeJournal() async {
    final attempt = _journalTab.entered();
    final gate = context.read<JournalGateBloc>();
    gate.add(const JournalGateEvent.started());
    final state = await gate.stream.firstWhere(
      (s) => s is! JournalGateChecking,
    );
    if (!mounted || attempt != _journalTab.state.visit || _backgrounded) return;
    if (state is JournalGateUnlocked) {
      try {
        await _journal.keepalive();
      } on AppFailure {
        if (mounted && attempt == _journalTab.state.visit) _enterJournal();
        return;
      }
      if (!mounted || attempt != _journalTab.state.visit || _backgrounded) {
        return;
      }
      _journalTab.unlocked(attempt);
      _setJournalReadAccess(authorized: true, refresh: false);
      _startJournalKeepalive(attempt);
    } else {
      _enterJournal();
    }
  }

  /// Renews the server lease while an authorized visit stays in the foreground.
  ///
  /// The lease expires after 60 idle minutes server-side and browsing does not
  /// renew it, so without this a visit left open is refused mid-read and the
  /// user is asked for the PIN again despite never having left. Keyed to
  /// [attempt] so a timer belonging to a superseded visit cannot extend the
  /// lease of the one that replaced it.
  void _startJournalKeepalive(int attempt) {
    _journalKeepalive?.cancel();
    _journalKeepalive = Timer.periodic(AppConstants.journalKeepaliveInterval, (
      timer,
    ) async {
      if (!mounted || attempt != _journalTab.state.visit || _backgrounded) {
        timer.cancel();
        return;
      }
      try {
        await _journal.keepalive();
      } on AppFailure {
        // The lease is gone (revoked session, or expired against a clock this
        // client cannot see). Retrying cannot revive it, so stop and re-gate
        // rather than polling a refusal.
        timer.cancel();
        if (mounted && attempt == _journalTab.state.visit && !_backgrounded) {
          _enterJournal();
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_backgrounded) return;
      _backgrounded = false;
      // A push may have arrived while backgrounded; the header's badge only
      // ever loaded once, at Home's own composition.
      context.read<NotificationBadgeCubit>().load();
      if (context.read<HomePageControllerCubit>().state.page ==
          AppBottomNavDestination.profile.index) {
        context.read<NotificationStatusCubit>().refresh();
      }
      if (_onJournal && !_pinOpen) unawaited(_resumeJournal());
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgrounded = true;
      // Stopped but not locked: the lease stays alive so a quick return
      // continues the visit, while a backgrounded app holds no journal
      // authorization open in the background.
      _journalKeepalive?.cancel();
      _journalTab.concealed();
      _setJournalReadAccess(authorized: false);
    }
  }

  void _onNavigationTap(int index) {
    final pages = context.read<HomePageControllerCubit>();
    if (pages.state.page == index) return;
    if (index == AppBottomNavDestination.ask.index) {
      _askReturnIndex = pages.state.page;
    }
    if (index == AppBottomNavDestination.profile.index) {
      _profileReturnIndex = pages.state.page;
      // The page cubit changes before PageView fires onPageChanged.
      unawaited(context.read<NotificationStatusCubit>().load());
    }
    final tab = _calendarView.state.tab;
    if (_showsJournal(pages.state.page, tab)) _concealJournal();
    if (_showsJournal(index, tab)) _enterJournal();
    pages.selectPage(index);
  }

  void _openUpcomingEvent(BuildContext context, TransitEvent event) {
    final dependencies = widget.dependencies;
    final selection = (
      id: event.id,
      at: DateTime.now().millisecondsSinceEpoch,
      language: Localizations.localeOf(context).languageCode,
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: BlocSelector<AuthBloc, AuthState, FilmChartIdentity>(
            selector: (state) => filmChartIdentity(state.user),
            builder: (_, identity) => BlocProvider(
              key: ValueKey(identity),
              create: (_) =>
                  dependencies.createLifeMapChart()
                    ..add(const LifeMapChartEvent.started()),
              child: FilmScreen(
                isActive: true,
                chartIdentity: identity,
                nativeChrome: true,
                skyRepository: dependencies.filmSkyRepository,
                upcomingRepository: dependencies.filmUpcomingRepository,
                upcomingEvent: selection,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _reportSelectedScreen() {
    final route = ModalRoute.of(context);
    final tracking = widget.screenTracking;
    if (route == null || tracking == null) return;
    final destination = AppBottomNavDestination
        .values[context.read<HomePageControllerCubit>().state.page];
    final screen = switch (destination) {
      AppBottomNavDestination.home => AnalyticsScreen.home,
      AppBottomNavDestination.ask => AnalyticsScreen.ask,
      AppBottomNavDestination.chart => AnalyticsScreen.chart,
      AppBottomNavDestination.profile => AnalyticsScreen.profile,
      AppBottomNavDestination.film => AnalyticsScreen.film,
      AppBottomNavDestination.calendar =>
        _calendarView.state.tab != CalendarTab.journal
            ? AnalyticsScreen.calendar
            : _journalTab.state.authorized
            ? AnalyticsScreen.journalList
            : AnalyticsScreen.journalLocked,
    };
    tracking.setScreen(route, screen);
  }

  void _reloadSelectedLifeMapReading(UserEntity user) {
    _deepDiveBlocs[_currentDomainNotifier.value]!.add(
      InterpretationDeepDiveEvent.started(user: user, isRetry: true),
    );
  }

  bool _hasBirthInputsChanged(UserEntity previous, UserEntity current) =>
      previous.birthDate != current.birthDate ||
      previous.birthCity != current.birthCity ||
      previous.birthTimezone != current.birthTimezone ||
      previous.birthLatitude != current.birthLatitude ||
      previous.birthLongitude != current.birthLongitude ||
      previous.birthHour != current.birthHour ||
      previous.birthMinute != current.birthMinute;

  void _onDeleteAccountStatusChanged(BuildContext context, AuthState state) {
    if (state.deleteAccountStatus.isLoading) {
      AppLoading.show();
      return;
    }
    AppLoading.dismiss(context);
    if (state.deleteAccountStatus.isFailure) {
      final l10n = AppLocalizations.of(context)!;
      AppToast.show(
        message: state.deleteAccountError.displayMessageOrGeneric(l10n),
        type: AppToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeUpcomingTransitsCubit>(
          create: (context) {
            final auth = context.read<AuthBloc>();
            final revision = auth.cacheSessionRevision;
            final owner = auth.state.user?.id;
            return widget.dependencies.createUpcomingTransits()
              ..isSessionCurrent = () =>
                  !auth.isEndingSession &&
                  auth.cacheSessionRevision == revision &&
                  auth.state.user?.id == owner;
          },
        ),
        BlocProvider<SynastryWorkflowBloc>(
          create: (context) => widget.dependencies.createSynastryWorkflow()
            ..add(
              SynastryWorkflowEvent.modeSelected(
                context.read<AuthBloc>().state.user?.mode ??
                    AstrologyMode.western,
              ),
            )
            ..add(const SynastryWorkflowEvent.started()),
        ),
      ],
      child: _UpcomingTransitsLocaleLoader(
        forceRefresh: widget.dependencies.forceLocalizedRefresh,
        child: MultiBlocListener(
          listeners: [
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  previous.deleteAccountStatus != current.deleteAccountStatus,
              listener: _onDeleteAccountStatusChanged,
            ),
            BlocListener<JournalTabCubit, JournalTabState>(
              listenWhen: (previous, current) =>
                  previous.authorized != current.authorized,
              listener: (_, _) => _reportSelectedScreen(),
            ),
            BlocListener<JournalListBloc, JournalListState>(
              listenWhen: (previous, current) =>
                  !previous.unlockRequired && current.unlockRequired,
              listener: (context, _) {
                if (_onJournal &&
                    _journalTab.state.authorized &&
                    !_backgrounded &&
                    !_pinOpen) {
                  _enterJournal();
                }
              },
            ),
            BlocListener<CalendarViewCubit, CalendarViewState>(
              listenWhen: (previous, current) =>
                  previous.month != current.month ||
                  previous.selectedDay != current.selectedDay,
              listener: (context, view) {
                if (!_onJournal ||
                    !_journalTab.state.authorized ||
                    _backgrounded) {
                  return;
                }
                final list = context.read<JournalListBloc>();
                if (list.state.month != view.month) {
                  list.add(JournalListEvent.calendarMonthShown(view.month));
                }
                if (list.state.selectedDay != view.selectedDay) {
                  final day = view.selectedDay;
                  list.add(
                    day == null
                        ? const JournalListEvent.calendarDayCleared()
                        : JournalListEvent.calendarDaySelected(day),
                  );
                }
              },
            ),
            BlocListener<CalendarViewCubit, CalendarViewState>(
              // A sub-tab switch runs the same gate as a page change.
              listenWhen: (previous, current) => previous.tab != current.tab,
              listener: (context, state) {
                _reportSelectedScreen();
                final page = context.read<HomePageControllerCubit>().state.page;
                if (page != AppBottomNavDestination.calendar.index) return;
                if (state.tab == CalendarTab.journal) {
                  _enterJournal();
                } else {
                  _concealJournal();
                }
              },
            ),
          ],
          child: BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) {
              final previousUser = previous.user;
              final currentUser = current.user;
              if (previousUser == null || currentUser == null) return false;

              return previousUser.hasVerifiedBirthTime !=
                      currentUser.hasVerifiedBirthTime ||
                  (currentUser.hasVerifiedBirthTime &&
                      _hasBirthInputsChanged(previousUser, currentUser));
            },
            listener: (context, state) {
              final user = state.user;
              if (user != null) _reloadSelectedLifeMapReading(user);
            },
            child: BlocConsumer<HomePageControllerCubit, HomePageControllerState>(
              buildWhen: (previous, current) =>
                  previous.page != current.page ||
                  previous.busyIndex != current.busyIndex,
              listenWhen: (previous, current) => previous.page != current.page,
              listener: (context, state) {
                _reportSelectedScreen();
                final controller = _pageController;
                if (controller == null ||
                    !controller.hasClients ||
                    controller.page?.round() == state.page) {
                  return;
                }
                controller.jumpToPage(state.page);
              },
              builder: (context, pageState) {
                final tabBodies = [
                  KeyedSubtree(
                    key: HomeKey.tabBody(AppBottomNavDestination.home.name),
                    child: widget.sidebarNavigation
                        ? Builder(
                            builder: (context) => HomeUpcomingScreen(
                              onOpenSidebar: Scaffold.of(context).openDrawer,
                              onOpenEvent: (event) =>
                                  _openUpcomingEvent(context, event),
                              onAsk: () => _onNavigationTap(
                                AppBottomNavDestination.ask.index,
                              ),
                            ),
                          )
                        : HomeTransitOrbitScreen(
                            isVisible:
                                pageState.page ==
                                AppBottomNavDestination.home.index,
                          ),
                  ),
                  KeyedSubtree(
                    key: HomeKey.tabBody(AppBottomNavDestination.calendar.name),
                    child: CalendarScreen(
                      onJournalUnlock: _enterJournal,
                      managedJournal: true,
                    ),
                  ),
                  KeyedSubtree(
                    key: HomeKey.tabBody(AppBottomNavDestination.ask.name),
                    child: ConversationAskScreen(
                      createCubit: widget.dependencies.createConversationAsk,
                      onBack: widget.sidebarNavigation
                          ? () => _onNavigationTap(_askReturnIndex)
                          : null,
                      isActive:
                          pageState.page == AppBottomNavDestination.ask.index,
                    ),
                  ),
                  KeyedSubtree(
                    key: HomeKey.tabBody(AppBottomNavDestination.chart.name),
                    child: ChartScreen(
                      deepDiveBlocs: _deepDiveBlocs,
                      currentDomainNotifier: _currentDomainNotifier,
                      createRectificationEntry:
                          widget.dependencies.createRectificationEntry,
                      createLifeMapChart:
                          widget.dependencies.createLifeMapChart,
                      onSynastryTap: () => Navigator.of(context).push(
                        SynastryScreen.route(
                          workflow: context.read<SynastryWorkflowBloc>(),
                          createAddressSearch:
                              widget.dependencies.createAddressSearch,
                        ),
                      ),
                    ),
                  ),
                  KeyedSubtree(
                    key: HomeKey.tabBody(AppBottomNavDestination.profile.name),
                    child: BlocProvider(
                      create: (ctx) =>
                          widget.dependencies.createUserProfile()..add(
                            UserProfileEvent.started(
                              initialUser: ctx.read<AuthBloc>().state.user,
                              needFetch: true,
                            ),
                          ),
                      child: ProfileScreen(
                        onBack: () => _onNavigationTap(_profileReturnIndex),
                        createPreferences:
                            widget.dependencies.createInterpretationPreferences,
                      ),
                    ),
                  ),
                  KeyedSubtree(
                    key: HomeKey.tabBody(AppBottomNavDestination.film.name),
                    child: BlocSelector<AuthBloc, AuthState, FilmChartIdentity>(
                      selector: (state) => filmChartIdentity(state.user),
                      builder: (context, chartIdentity) => KeyedSubtree(
                        key: ValueKey<FilmChartIdentity>(chartIdentity),
                        child: BlocProvider<LifeMapChartBloc>(
                          create: (_) =>
                              widget.dependencies.createLifeMapChart()
                                ..add(const LifeMapChartEvent.started()),
                          child: FilmScreen(
                            nativeChrome: widget.sidebarNavigation,
                            downloadMissingVoicePack: widget.sidebarNavigation,
                            onOpenSidebar: widget.sidebarNavigation
                                ? () => Scaffold.of(context).openDrawer()
                                : null,
                            onOpenProfile: widget.sidebarNavigation
                                ? () => _onNavigationTap(
                                    AppBottomNavDestination.profile.index,
                                  )
                                : null,
                            chartIdentity: chartIdentity,
                            repository: widget.dependencies.filmRepository,
                            skyRepository:
                                widget.dependencies.filmSkyRepository,
                            upcomingRepository:
                                widget.dependencies.filmUpcomingRepository,
                            isActive:
                                pageState.page ==
                                AppBottomNavDestination.film.index,
                          ),
                        ),
                      ),
                    ),
                  ),
                ];

                final ownsChrome =
                    pageState.page == AppBottomNavDestination.film.index ||
                    pageState.page == AppBottomNavDestination.home.index ||
                    pageState.page == AppBottomNavDestination.ask.index ||
                    pageState.page == AppBottomNavDestination.profile.index;
                final pages = PageView(
                  physics: const NeverScrollableScrollPhysics(),
                  key: HomeKey.content,
                  controller: _pageController ??= PageController(
                    initialPage: pageState.page,
                  ),
                  onPageChanged: _onPageChanged,
                  // Home's planet backdrop reaches past its page, up behind the
                  // status bar; pages still fill the screen width, so nothing
                  // spills sideways into a neighbouring page.
                  clipBehavior: Clip.none,
                  children: tabBodies,
                );
                return HomeScaffold(
                  key: HomeKey.screen,
                  drawer: widget.sidebarNavigation
                      ? HomeSidebar(
                          selected:
                              AppBottomNavDestination.values[pageState.page],
                          onSelected: (destination) =>
                              _onNavigationTap(destination.index),
                        )
                      : null,
                  edgeToEdge: widget.sidebarNavigation && ownsChrome,
                  body: widget.sidebarNavigation
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!ownsChrome)
                              Builder(
                                builder: (context) => IconButton(
                                  key: HomeKey.openSidebar,
                                  tooltip: MaterialLocalizations.of(
                                    context,
                                  ).openAppDrawerTooltip,
                                  onPressed: Scaffold.of(context).openDrawer,
                                  icon: const Icon(Icons.menu),
                                ),
                              ),
                            Expanded(child: pages),
                          ],
                        )
                      : pages,
                  selectedIndex: pageState.page,
                  busyIndex: pageState.busyIndex,
                  onNavigationTap: _onNavigationTap,
                  backgroundKey: HomeKey.background,
                  background:
                      pageState.page == AppBottomNavDestination.calendar.index
                      ? const CalendarBackground(key: CalendarKey.background)
                      : pageState.page == AppBottomNavDestination.ask.index
                      ? const ColoredBox(
                          key: HomeKey.background,
                          color: Colors.black,
                          child: ConversationNightBackdrop(showAskStar: true),
                        )
                      : null,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the orbit tied to the current chart, rendered locale and app lifecycle.
class _UpcomingTransitsLocaleLoader extends StatefulWidget {
  const _UpcomingTransitsLocaleLoader({
    required this.child,
    required this.forceRefresh,
  });

  final Widget child;
  final bool forceRefresh;

  @override
  State<_UpcomingTransitsLocaleLoader> createState() =>
      _UpcomingTransitsLocaleLoaderState();
}

class _UpcomingTransitsLocaleLoaderState
    extends State<_UpcomingTransitsLocaleLoader>
    with WidgetsBindingObserver {
  late final HomeUpcomingTransitsCubit _cubit;
  String? _languageCode;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    _cubit = context.read<HomeUpcomingTransitsCubit>();
    final lifecycle = binding.lifecycleState;
    _cubit.setForeground(
      lifecycle == null || lifecycle == AppLifecycleState.resumed,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _cubit.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final languageCode = Localizations.localeOf(context).languageCode;
    if (languageCode == _languageCode) return;
    _languageCode = languageCode;
    if (context.read<AuthBloc>().state.user case final user?) {
      _load(user);
    }
  }

  void _load(UserEntity user) {
    unawaited(
      _cubit.load(
        ownerUserId: user.id,
        mode: user.astrologyMode,
        languageCode: Localizations.localeOf(context).languageCode,
        contextKey: _contextKey(user),
        forceRefresh: widget.forceRefresh,
      ),
    );
  }

  String _contextKey(UserEntity user) => sha256
      .convert(
        utf8.encode(
          jsonEncode([
            user.birthDate?.toIso8601String(),
            user.birthCity,
            user.birthTimezone,
            user.birthLatitude,
            user.birthLongitude,
            user.birthHour,
            user.birthMinute,
            user.birthTimeKnowledge?.name,
            user.timezone,
          ]),
        ),
      )
      .toString();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listenWhen: (previous, current) {
      final previousUser = previous.user;
      final currentUser = current.user;
      return currentUser != null &&
          (previousUser == null ||
              previousUser.id != currentUser.id ||
              previousUser.astrologyMode != currentUser.astrologyMode ||
              _contextKey(previousUser) != _contextKey(currentUser));
    },
    listener: (context, state) {
      if (state.user case final user?) _load(user);
    },
    child: widget.child,
  );
}
