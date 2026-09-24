import 'dart:async';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_page_controller_cubit.dart';
import 'package:lifelight/presentation/nav_home/home_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_shell_screen.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/journal_pin_screen.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/presentation/nav_profile/profile_screen.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';

/// Post-auth landing screen.
class HomePageView extends StatelessWidget {
  const HomePageView({this.initialIndex = 0, this.user, super.key});

  /// The page shown when the home shell is first built.
  final int initialIndex;

  /// Current authenticated profile, supplied by the route composition boundary.
  final UserEntity? user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomePageControllerCubit>(
      create: (_) => HomePageControllerCubit(initialPage: initialIndex),
      child: _HomeScreenView(user: user),
    );
  }
}

class _HomeScreenView extends StatefulWidget {
  const _HomeScreenView({this.user});

  final UserEntity? user;

  @override
  State<_HomeScreenView> createState() => _HomeScreenViewState();
}

class _HomeScreenViewState extends State<_HomeScreenView>
    with WidgetsBindingObserver {
  late final PageController _pageController;

  bool isFirstBuild = true;
  bool _journalAuthorized = false;
  bool _journalHasLoaded = false;
  bool _journalCovered = false;
  bool _backgrounded = false;
  bool _pinOpen = false;
  bool _journalEntryPending = false;
  int _journalAttempt = 0;
  Timer? _journalKeepalive;

  IJournalRepository get _journal => sl<IJournalRepository>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController(
      initialPage: context.read<HomePageControllerCubit>().state.page,
    );

    final user = context.read<AuthBloc>().state.user;

    if (user == null) {
      AppToast.error(message: l10n.userNotAuthenticated);
      return;
    }

    context.read<InterpretationDeepDiveBloc>().add(
      InterpretationDeepDiveEvent.started(
        domain: InterpretationDomain.summary,
        user: user,
      ),
    );
    if (context.read<HomePageControllerCubit>().state.page ==
        AppBottomNavDestination.journal.index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _enterJournal();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _journalKeepalive?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final previous = context.read<HomePageControllerCubit>().state.page;
    context.read<HomePageControllerCubit>().pageChanged(index);
    if (previous == AppBottomNavDestination.journal.index &&
        index != previous && _journalAuthorized) {
      _concealJournal();
    } else if (index == AppBottomNavDestination.journal.index &&
        index != previous && !_journalEntryPending) {
      _enterJournal();
    }

    if (index == AppBottomNavDestination.ask.index) {
      if (!isFirstBuild) {
        context.read<ConversationListBloc>().add(
          const ConversationListEvent.refreshed(),
        );
      }
      isFirstBuild = false;
    }
  }

  void _concealJournal() {
    _journalKeepalive?.cancel();
    _journalAttempt++;
    _journalEntryPending = false;
    setState(() {
      _journalAuthorized = false;
      _journalCovered = true;
    });
    unawaited(_journal.lock());
    if (_pinOpen) Navigator.of(context, rootNavigator: true).pop(false);
  }

  void _enterJournal() {
    _journalEntryPending = true;
    _journalAttempt++;
    _journal.clearLease();
    setState(() {
      _journalAuthorized = false;
      _journalCovered = true;
    });
    if (_pinOpen) return;
    unawaited(_requestJournalPin(_journalAttempt));
  }

  Future<void> _requestJournalPin(int attempt) async {
    if (_pinOpen || !mounted) return;
    _pinOpen = true;
    try {
      final gate = context.read<JournalGateBloc>();
      gate.add(const JournalGateEvent.started(requirePin: true));
      final unlocked = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => BlocProvider<JournalGateBloc>.value(
          value: gate,
          child: Dialog(
            insetPadding: const EdgeInsets.all(12),
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: double.infinity,
              height: MediaQuery.sizeOf(dialogContext).height - 24,
              child: const JournalPinScreen(inTab: true),
            ),
          ),
        ),
      );
      if (!mounted ||
          attempt != _journalAttempt ||
          _backgrounded ||
          unlocked != true) {
        return;
      }
      setState(() {
        _journalAuthorized = true;
        _journalHasLoaded = true;
        _journalCovered = false;
      });
      _startJournalKeepalive(attempt);
    } finally {
      _pinOpen = false;
      final reopen = mounted &&
          !_backgrounded &&
          _journalEntryPending &&
          attempt != _journalAttempt &&
          context.read<HomePageControllerCubit>().state.page ==
              AppBottomNavDestination.journal.index;
      _journalEntryPending = false;
      if (reopen) _enterJournal();
    }
  }

  Future<void> _resumeJournal() async {
    final attempt = ++_journalAttempt;
    final gate = context.read<JournalGateBloc>();
    gate.add(const JournalGateEvent.started());
    final state = await gate.stream.firstWhere((s) => s is! JournalGateChecking);
    if (!mounted || attempt != _journalAttempt || _backgrounded) return;
    if (state is JournalGateUnlocked) {
      try {
        await _journal.keepalive();
      } on ApiException {
        if (mounted && attempt == _journalAttempt) _enterJournal();
        return;
      }
      if (!mounted || attempt != _journalAttempt || _backgrounded) return;
      setState(() {
        _journalAuthorized = true;
        _journalCovered = false;
      });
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
    _journalKeepalive = Timer.periodic(
      AppConstants.journalKeepaliveInterval,
      (timer) async {
        if (!mounted || attempt != _journalAttempt || _backgrounded) {
          timer.cancel();
          return;
        }
        try {
          await _journal.keepalive();
        } on ApiException {
          // The lease is gone (revoked session, or expired against a clock this
          // client cannot see). Retrying cannot revive it, so stop and re-gate
          // rather than polling a refusal.
          timer.cancel();
          if (mounted && attempt == _journalAttempt && !_backgrounded) {
            _enterJournal();
          }
        }
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_backgrounded) return;
      _backgrounded = false;
      if (context.read<HomePageControllerCubit>().state.page ==
          AppBottomNavDestination.journal.index) {
        if (!_pinOpen) unawaited(_resumeJournal());
      }
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgrounded = true;
      // Stopped but not locked: the lease stays alive so a quick return
      // continues the visit, while a backgrounded app holds no journal
      // authorization open in the background.
      _journalKeepalive?.cancel();
      setState(() {
        _journalCovered = true;
        _journalAuthorized = false;
      });
    }
  }

  void _onNavigationTap(int index) {
    final pages = context.read<HomePageControllerCubit>();
    if (pages.state.page == index) return;
    if (pages.state.page == AppBottomNavDestination.journal.index) {
      _concealJournal();
    }
    if (index == AppBottomNavDestination.journal.index) {
      _enterJournal();
    }
    pages.selectPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeTransitBloc>(
      create: (context) => sl<HomeTransitBloc>()
        ..add(
          HomeTransitEvent.started(
            context.read<AuthBloc>().state.user?.mode ??
                AstrologyMode.western,
          ),
        ),
      child: BlocConsumer<HomePageControllerCubit, HomePageControllerState>(
        listenWhen: (previous, current) => previous.page != current.page,
        listener: (context, state) {
          if (!_pageController.hasClients ||
              _pageController.page?.round() == state.page) {
            return;
          }
          _pageController.jumpToPage(state.page);
        },
        builder: (context, pageState) {
          final tabBodies = [
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.home.name),
              child: const HomeScreen(),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.ask.name),
              child: const ConversationListScreen(),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.journal.name),
              child: JournalShellScreen(
                authorized: _journalAuthorized,
                concealed: _journalCovered,
                hasLoaded: _journalHasLoaded,
              ),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.synastry.name),
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<SynastryWorkflowBloc>(
                    create: (context) => sl<SynastryWorkflowBloc>()
                      ..add(
                        SynastryWorkflowEvent.modeSelected(
                          context.read<AuthBloc>().state.user?.mode ??
                              AstrologyMode.western,
                        ),
                      )
                      ..add(const SynastryWorkflowEvent.started()),
                  ),
                  BlocProvider<AddressSearchBloc>(
                    create: (_) => sl<AddressSearchBloc>(),
                  ),
                ],
                child: const SynastryScreen(),
              ),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.profile.name),
              child: BlocProvider(
                create: (ctx) => sl<UserProfileBloc>()
                  ..add(
                    UserProfileEvent.started(
                      initialUser: ctx.read<AuthBloc>().state.user,
                      needFetch: true,
                    ),
                  ),
                child: const ProfileScreen(),
              ),
            ),
          ];

          return HomeScaffold(
            key: HomeKey.screen,
            body: PageView(
              key: HomeKey.content,
              controller: _pageController,
              onPageChanged: _onPageChanged,
              children: tabBodies,
            ),
            selectedIndex: pageState.page,
            busyIndex: pageState.busyIndex,
            onNavigationTap: _onNavigationTap,
            backgroundKey: HomeKey.background,
          );
        },
      ),
    );
  }
}
