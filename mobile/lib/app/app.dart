import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/notifications/push_notification_coordinator.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/loading/app_loading_dialog.dart';
import 'package:lifelight/common/failures/sign_out_reason_display.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc_wrapper.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/app_language/keys/app_language_key.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';
import 'package:lifelight/presentation/component_audit/keys/component_audit_key.dart';

/// Root widget of the app.
///
/// Initializes responsive sizing via [ScreenUtilPlusInit] against the
/// 390×844 design size, then boots `MaterialApp.router` with the central
/// GoRouter. The app-scoped [AuthBloc] is provided once here and reused
/// across every route.
class LifelightApp extends StatefulWidget {
  /// Recreates route-owned UI at Home while retaining the app session.
  static void restartUi(BuildContext context, {VoidCallback? onRestarted}) {
    context.findAncestorStateOfType<_LifelightAppState>()!._restartUi(
      onRestarted: onRestarted,
    );
  }

  const LifelightApp({
    super.key,
    this.authBloc,
    this.appLanguageBloc,
    this.appLanguageManager,
    this.routerConfig,
    this.pushNotificationService,
    this.notificationNavigationService,
  });

  final AuthBloc? authBloc;
  final AppLanguageBloc? appLanguageBloc;
  final AppLanguageManager? appLanguageManager;
  final GoRouter? routerConfig;

  /// The FCM transport whose foreground/tap events this app turns into a toast
  /// and a route. Absent in tests that do not exercise push; the app then
  /// simply wires no push coordinator.
  final PushNotificationService? pushNotificationService;

  /// Resolves the notification destinations that depend on server state.
  /// Only used alongside [pushNotificationService].
  final NotificationNavigationService? notificationNavigationService;

  @override
  State<LifelightApp> createState() => _LifelightAppState();
}

class _LifelightAppState extends State<LifelightApp>
    with WidgetsBindingObserver {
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
      widget.routerConfig ?? buildAppRouter(_authBloc);
  String? _activeLanguage;
  bool _restartingUi = false;
  bool _restartScheduled = false;
  VoidCallback? _onUiRestarted;

  /// Owns what a push does to the UI — the transport only publishes events.
  ///
  /// Built here because the navigator it routes through is this app's router:
  /// the coordinator reads it back through a callback instead of the transport
  /// holding a static `BuildContext`.
  PushNotificationCoordinator? _pushCoordinator;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_appLanguageBloc.state case AppLanguageReady(:final languageCode)) {
      _activeLanguage = languageCode;
      _appLanguageManager.updateLanguage(languageCode);
    }
    final pushService = widget.pushNotificationService;
    if (pushService == null) return;
    _pushCoordinator = PushNotificationCoordinator(
      service: pushService,
      resolveContext: () => _router.routerDelegate.navigatorKey.currentContext,
      navigationService: widget.notificationNavigationService,
      readAuthState: () => _authBloc.state,
      authChanges: _authBloc.stream,
    )..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _authBloc.add(const AuthEvent.timezoneRefreshRequested());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pushCoordinator?.dispose();
    super.dispose();
  }

  void _languageListener(BuildContext context, AppLanguageState state) {
    if (state case AppLanguageReady(:final languageCode)) {
      final previousLanguage = _activeLanguage;
      _activeLanguage = languageCode;
      _appLanguageManager.updateLanguage(languageCode);
      if (previousLanguage == null || previousLanguage == languageCode) return;
      _restartUi();
    }
  }

  void _restartUi({VoidCallback? onRestarted}) {
    AppLoadingDialog.dismiss();
    _onUiRestarted = onRestarted ?? _onUiRestarted;
    setState(() => _restartingUi = true);
  }

  void _completeUiRestart() {
    if (_restartScheduled) return;
    _restartScheduled = true;
    // A completed empty frame disposes even globally keyed navigators instead
    // of reparenting their old screens and providers into the refreshed UI.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _router.go(Routes.home);
      final onRestarted = _onUiRestarted;
      _onUiRestarted = null;
      setState(() {
        _restartingUi = false;
        _restartScheduled = false;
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<AppLanguageBloc>.value(value: _appLanguageBloc),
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
                  locale: Locale(selectedLanguage),
                  routerConfig: _router,
                  builder: kDebugMode
                      ? (context, child) => _ComponentAuditLauncher(
                          onTap: () => _router.push(Routes.componentAudit),
                          child: child ?? const SizedBox.shrink(),
                        )
                      : null,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Debug-only shortcut above the router, retained across route changes.
class _ComponentAuditLauncher extends StatefulWidget {
  const _ComponentAuditLauncher({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_ComponentAuditLauncher> createState() =>
      _ComponentAuditLauncherState();
}

class _ComponentAuditLauncherState extends State<_ComponentAuditLauncher> {
  static const _diameter = 56.0;
  Offset? _position;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxX = (constraints.maxWidth - _diameter).clamp(
          0.0,
          double.infinity,
        );
        final minY = padding.top.clamp(0.0, constraints.maxHeight);
        final maxY = (constraints.maxHeight - padding.bottom - _diameter).clamp(
          minY,
          double.infinity,
        );
        final position = Offset(
          (_position?.dx ?? maxX - 16).clamp(0.0, maxX),
          (_position?.dy ?? maxY - 100.h).clamp(minY, maxY),
        );

        return Stack(
          children: [
            widget.child,
            Positioned(
              left: position.dx,
              top: position.dy,
              child: GestureDetector(
                key: ComponentAuditKey.launcher,
                onTap: widget.onTap,
                onPanUpdate: (details) => setState(() {
                  _position = Offset(
                    (position.dx + details.delta.dx).clamp(0.0, maxX),
                    (position.dy + details.delta.dy).clamp(minY, maxY),
                  );
                }),
                child: Material(
                  color: context.appColors.action.primary,
                  elevation: 6,
                  shape: const CircleBorder(),
                  child: SizedBox.square(
                    dimension: _diameter,
                    child: Center(
                      child: Text(
                        'TEST',
                        style: context.textTheme.body.compact.semibold
                            .copyWith(color: context.appColors.text.onPrimary)
                            .fontNormal,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
