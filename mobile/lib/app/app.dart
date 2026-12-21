import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/domain/film/film_locale.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:astara/gen/assets.gen.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;
import 'package:astara/app/di/injection.dart';
import 'package:astara/app/notifications/push_notification_coordinator.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/app_debug_log_button.dart';
import 'package:astara/core/config/app_config.dart';
import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/loading/app_loading_dialog.dart';
import 'package:astara/common/failures/sign_out_reason_display.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc_wrapper.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/app_language/keys/app_language_key.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';
import 'package:astara/presentation/privacy/widgets/ads_consent_dialog.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_visibility.dart';

/// Root widget of the app.
///
/// Initializes responsive sizing via [ScreenUtilPlusInit] against the
/// 390×844 design size, then boots `MaterialApp.router` with the central
/// GoRouter. The app-scoped [AuthBloc] is provided once here and reused
/// across every route.
class AstaraApp extends StatefulWidget {
  /// Recreates route-owned UI at Home while retaining the app session.
  static void restartUi(BuildContext context, {VoidCallback? onRestarted}) {
    context.findAncestorStateOfType<_AstaraAppState>()!._restartUi(
      onRestarted: onRestarted,
    );
  }

  const AstaraApp({
    super.key,
    this.authBloc,
    this.onStartupReady,
    this.appLanguageBloc,
    this.appLanguageManager,
    this.routerConfig,
    this.adsConsent,
    this.pushNotificationService,
    this.notificationNavigationService,
    this.filmVoicePackFor,
  });

  /// Releases the native launch screen once the initial destination is painted.
  final VoidCallback? onStartupReady;

  final AuthBloc? authBloc;
  final AppLanguageBloc? appLanguageBloc;
  final AppLanguageManager? appLanguageManager;
  final GoRouter? routerConfig;
  final AdsConsentService? adsConsent;

  /// The FCM transport whose foreground/tap events this app turns into a toast
  /// and a route. Absent in tests that do not exercise push; the app then
  /// simply wires no push coordinator.
  final PushNotificationService? pushNotificationService;

  /// Resolves the notification destinations that depend on server state.
  /// Only used alongside [pushNotificationService].
  final NotificationNavigationService? notificationNavigationService;

  /// Supplies the device's shared Film voices.
  final FilmVoicePackStore? Function(String locale)? filmVoicePackFor;

  @override
  State<AstaraApp> createState() => _AstaraAppState();
}

class _AstaraAppState extends State<AstaraApp> with WidgetsBindingObserver {
  // App-scoped @lazySingleton — its lifecycle is owned by DI, so it is
  // provided (not created/closed) here and lives for the whole app.
  late final AuthBloc _authBloc = widget.authBloc ?? sl<AuthBloc>()
    ..add(const AuthEvent.startupRequested());
  late final AppLanguageBloc _appLanguageBloc =
      widget.appLanguageBloc ?? sl<AppLanguageBloc>()
        ..add(const AppLanguageEvent.initialRequested());
  late final AppLanguageManager _appLanguageManager =
      widget.appLanguageManager ?? sl<AppLanguageManager>();
  late final GoRouter _router =
      widget.routerConfig ??
      buildAppRouter(_authBloc, analytics: sl<IAnalyticsService>());
  String? _activeLanguage;
  CancelToken? _filmVoiceDownload;
  bool _restartingUi = false;
  bool _restartScheduled = false;
  VoidCallback? _onUiRestarted;
  Future<bool> Function()? _beforeUiRestart;
  bool _restartAtHome = false;
  int _lastLanguageAcknowledgement = 0;
  bool _confirmedLanguageRefreshPending = false;
  bool _startupPreparing = false;
  bool _startupReleased = false;
  bool _consentShowing = false;
  bool _trackingAttempted = false;

  void _startupRouteChanged() {
    if (_startupReleased || widget.onStartupReady == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _router.routerDelegate.navigatorKey.currentContext;
      if (mounted && context != null) {
        _prepareStartupFrame(context);
        WidgetsBinding.instance.scheduleFrame();
      }
    });
  }

  void _prepareStartupFrame(BuildContext context) {
    if (widget.onStartupReady == null ||
        _startupReleased ||
        _startupPreparing) {
      return;
    }
    _startupPreparing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final configuration = _router.routerDelegate.currentConfiguration;
      if (configuration.isEmpty ||
          configuration.last.matchedLocation == Routes.splash) {
        _startupPreparing = false;
        return;
      }
      if (configuration.last.matchedLocation == Routes.login) {
        // Decode the full-screen raster assets before replacing the native
        // launch screen. Image failures are reported by precacheImage but must
        // not trap startup behind the launch screen.
        await Future.wait([
          precacheImage(
            Assets.images.imageWelcomeBackground.provider(),
            context,
          ),
          precacheImage(Assets.images.imageWelcomeHero.provider(), context),
        ]);
      }
      if (!mounted) return;
      // The next frame paints the decoded images, not just their image streams.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _startupReleased) return;
        if (_router.routerDelegate.currentConfiguration != configuration) {
          _startupPreparing = false;
          _prepareStartupFrame(context);
          WidgetsBinding.instance.scheduleFrame();
          return;
        }
        _startupReleased = true;
        widget.onStartupReady?.call();
        _scheduleMeasurementPrompt();
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  /// Owns what a push does to the UI — the transport only publishes events.
  ///
  /// Built here because the navigator it routes through is this app's router:
  /// the coordinator reads it back through a callback instead of the transport
  /// holding a static `BuildContext`.
  PushNotificationCoordinator? _pushCoordinator;
  final _detailVisibility = ConversationDetailVisibility();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_appLanguageBloc.state case AppLanguageReady(:final languageCode)) {
      _activeLanguage = languageCode;
      _preloadFilmVoice(languageCode);
      _appLanguageManager.updateLanguage(languageCode);
      _notifyEffectiveLanguage(languageCode);
    }
    _router.routeInformationProvider.addListener(
      _refreshConfirmedLanguageAtHome,
    );
    _router.routerDelegate.addListener(_startupRouteChanged);
    widget.adsConsent?.addListener(_scheduleMeasurementPrompt);
    final pushService = widget.pushNotificationService;
    if (pushService == null) return;
    _pushCoordinator = PushNotificationCoordinator(
      service: pushService,
      resolveContext: () => _router.routerDelegate.navigatorKey.currentContext,
      navigationService: widget.notificationNavigationService,
      readAuthState: () => _authBloc.state,
      authChanges: _authBloc.stream,
      isConversationDetailVisible: () => _detailVisibility.hasVisibleDetail,
    )..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_activeLanguage case final language?) _preloadFilmVoice(language);
      unawaited(widget.adsConsent?.refresh());
      _scheduleMeasurementPrompt();
      _authBloc.add(const AuthEvent.timezoneRefreshRequested());
      _authBloc.add(const AuthEvent.languageRefreshRequested());
    }
  }

  @override
  void dispose() {
    _filmVoiceDownload?.cancel();
    widget.adsConsent?.removeListener(_scheduleMeasurementPrompt);
    WidgetsBinding.instance.removeObserver(this);
    _pushCoordinator?.dispose();
    _router.routerDelegate.removeListener(_startupRouteChanged);
    _router.routeInformationProvider.removeListener(
      _refreshConfirmedLanguageAtHome,
    );
    super.dispose();
  }

  void _scheduleMeasurementPrompt() {
    if (widget.adsConsent == null ||
        !_startupReleased ||
        !mounted ||
        _consentShowing ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_updateMeasurementPermission());
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _updateMeasurementPermission() async {
    final consent = widget.adsConsent;
    final navigator = _router.routerDelegate.navigatorKey;
    final context = navigator.currentContext;
    if (consent == null ||
        context == null ||
        _consentShowing ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _consentShowing = true;
    try {
      if (consent.claimPrompt()) {
        final choice = await AdsConsentDialog.show(context);
        if (choice != null) await consent.setDecision(choice);
      }
      if (!mounted ||
          _trackingAttempted ||
          !consent.mayRequestTracking ||
          defaultTargetPlatform != TargetPlatform.iOS ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      _trackingAttempted = true;
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (!mounted || !consent.mayRequestTracking) return;
      if (status == TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
      await consent.refresh();
    } on Exception {
      // Permission presentation must not block app startup or sign-in.
    } finally {
      _consentShowing = false;
    }
  }

  void _languageListener(BuildContext context, AppLanguageState state) {
    if (state case AppLanguageReady(:final languageCode)) {
      final previousLanguage = _activeLanguage;
      _activeLanguage = languageCode;
      if (previousLanguage != languageCode) {
        _filmVoiceDownload?.cancel();
        _filmVoiceDownload = null;
        _preloadFilmVoice(languageCode);
      }
      _appLanguageManager.updateLanguage(languageCode);
      _notifyEffectiveLanguage(languageCode);
      if (previousLanguage == null || previousLanguage == languageCode) return;
      _appLanguageManager.invalidateContent();
      if (_authBloc.state is AuthAuthenticated && state.restartFromSettings) {
        _restartUi();
      }
    }
  }

  void _preloadFilmVoice(String languageCode) {
    final locale = supportedFilmLocale(languageCode);
    if (locale == null || _filmVoiceDownload != null) return;
    final pack = widget.filmVoicePackFor?.call(locale);
    if (pack == null) return;
    final token = CancelToken();
    _filmVoiceDownload = token;
    unawaited(() async {
      try {
        await pack.install(cancelToken: token, onProgress: (_) {});
      } on Exception {
        // Playback can retry preparation; startup does not depend on the pack.
      } finally {
        if (identical(_filmVoiceDownload, token)) _filmVoiceDownload = null;
      }
    }());
  }

  void _notifyEffectiveLanguage(String languageCode) {
    final choice = AppLanguageChoice.fromCode(languageCode);
    if (choice != null) _authBloc.add(AuthEvent.languageSyncRequested(choice));
  }

  void _accountLanguageListener(BuildContext context, AuthState state) {
    final revision = state.languageAcknowledgementRevision;
    if (revision == 0) {
      _confirmedLanguageRefreshPending = false;
      return;
    }
    if (revision == _lastLanguageAcknowledgement) return;
    _lastLanguageAcknowledgement = revision;
    if (state.acknowledgedLanguage?.code != _activeLanguage) return;
    _appLanguageManager.invalidateContent();
    if (state is! AuthAuthenticated) return;
    _confirmedLanguageRefreshPending = true;
    _refreshConfirmedLanguageAtHome();
  }

  void _refreshConfirmedLanguageAtHome() {
    if (!mounted ||
        !_confirmedLanguageRefreshPending ||
        _authBloc.state is! AuthAuthenticated ||
        _router.routerDelegate.currentConfiguration.isEmpty ||
        !const {Routes.home, Routes.birthChart}.contains(
          _router.routerDelegate.currentConfiguration.last.matchedLocation,
        )) {
      return;
    }
    _confirmedLanguageRefreshPending = false;
    final owner = _authBloc.state.user!.id;
    _restartUi(
      beforeRestart: () => _authBloc.clearLocalizedContentCaches(userId: owner),
      restartAtHome: false,
    );
  }

  void _restartUi({
    VoidCallback? onRestarted,
    Future<bool> Function()? beforeRestart,
    bool restartAtHome = true,
  }) {
    AppLoadingDialog.dismiss();
    _restartAtHome = _restartAtHome || restartAtHome;
    _onUiRestarted = onRestarted ?? _onUiRestarted;
    _beforeUiRestart = beforeRestart ?? _beforeUiRestart;
    setState(() => _restartingUi = true);
  }

  void _completeUiRestart() {
    if (_restartScheduled) return;
    _restartScheduled = true;
    // A completed empty frame disposes even globally keyed navigators instead
    // of reparenting their old screens and providers into the refreshed UI.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      var mayNavigate = true;
      while (_beforeUiRestart != null) {
        final barrier = _beforeUiRestart!;
        _beforeUiRestart = null;
        mayNavigate = await barrier();
      }
      if (!mounted) return;
      // A cache refresh may overlap the post-onboarding Aha push. Only an
      // explicit UI reset owns the destination; content refresh preserves it.
      if (mayNavigate &&
          _restartAtHome &&
          _authBloc.state is AuthAuthenticated) {
        _router.go(Routes.home);
      }
      final onRestarted = _onUiRestarted;
      _onUiRestarted = null;
      setState(() {
        _restartingUi = false;
        _restartScheduled = false;
        _restartAtHome = false;
      });
      if (onRestarted != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) onRestarted();
        });
      }
    });
  }

  void _unAuthenticatedReasonListener(BuildContext context, AuthState state) {
    if (state is! AuthUnauthenticated) return;
    _detailVisibility.clear();
    final reason = state.reason;
    if (reason == null) return;

    // This listener sits ABOVE `MaterialApp.router`, so `context` has no
    // localizations of its own. The copy is therefore resolved in the
    // post-frame callback from the router's context — the same context the
    // toast overlay itself renders into, so the message and the surface that
    // shows it always agree on the locale.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routerContext = rootNavigatorKey.currentContext;
      if (routerContext == null) return;
      final l10n = AppLocalizations.of(routerContext);
      if (l10n == null) return;
      final message = reason.signOutMessage(l10n);
      if (message.isEmpty) return;
      AppToast.show(message: message, type: reason.signOutToastType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ConversationDetailVisibilityScope(
      visibility: _detailVisibility,
      child: MultiBlocProvider(
        providers: [
          if (widget.adsConsent case final consent?)
            ChangeNotifierProvider<AdsConsentService>.value(value: consent),
          BlocProvider<AuthBloc>.value(value: _authBloc),
          BlocProvider<AppLanguageBloc>.value(value: _appLanguageBloc),
          if (sl.isRegistered<IFilmPlaybackCache>())
            RepositoryProvider<IFilmPlaybackCache>.value(
              value: sl<IFilmPlaybackCache>(),
            ),
        ],
        child: MultiBlocListener(
          listeners: [
            BlocListener<AppLanguageBloc, AppLanguageState>(
              listenWhen: (previous, current) =>
                  current is AppLanguageReady && current != previous,
              listener: _languageListener,
            ),
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  current.languageAcknowledgementRevision !=
                  previous.languageAcknowledgementRevision,
              listener: _accountLanguageListener,
            ),
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  current is AuthUnauthenticated && current != previous,
              listener: _unAuthenticatedReasonListener,
            ),
          ],
          child: ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            autoRebuild: false,
            builder: (context, child) {
              return AppLanguageBlocWrapper(
                builder: (context, selectedLanguage) {
                  if (_restartingUi) {
                    _completeUiRestart();
                    return const SizedBox.shrink();
                  }
                  // Locale restoration and UI restarts can mount the navigator
                  // after initState's first frame. The coordinator drains after
                  // this MaterialApp has built its actual router context.
                  _pushCoordinator?.navigationReady();
                  return MaterialApp.router(
                    key: AppLanguageKey.materialApp,
                    onGenerateTitle: (context) =>
                        AppLocalizations.of(context)!.appTitle,
                    debugShowCheckedModeBanner: false,
                    // AppTheme.western/.vedic currently resolve to identical
                    // colors/typography (only mode-specific asset selection
                    // differs, via AppThemeAssets), and themeMode was already
                    // pinned to light — so darkTheme was unreachable dead
                    // config. A single explicit theme is simplest and
                    // behaviorally identical to before.
                    theme: AppTheme.western,
                    locale: AppConstants.supportedLocales.firstWhere(
                      (locale) => locale.languageCode == selectedLanguage,
                      orElse: () => AppConstants.supportedLocales.first,
                    ),
                    builder: (context, child) {
                      _prepareStartupFrame(context);
                      final page = child ?? const SizedBox.shrink();
                      if (!AppConfig.showChucker) return page;
                      return Stack(
                        children: [
                          page,
                          const AppDebugLogButton(
                            enabled: AppConfig.showChucker,
                            onPressed: ChuckerFlutter.showChuckerScreen,
                          ),
                        ],
                      );
                    },
                    routerConfig: _router,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppConstants.supportedLocales,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
