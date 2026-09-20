import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc_wrapper.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/app_language/keys/app_language_key.dart';

/// Root widget of the app.
///
/// Initializes responsive sizing via [ScreenUtilPlusInit] against the
/// 390×844 design size, then boots `MaterialApp.router` with the central
/// GoRouter. The app-scoped [AuthBloc] is provided once here and reused
/// across every route.
class LifelightApp extends StatefulWidget {
  const LifelightApp({
    super.key,
    this.authBloc,
    this.appLanguageBloc,
    this.appLanguageManager,
    this.routerConfig,
  });

  final AuthBloc? authBloc;
  final AppLanguageBloc? appLanguageBloc;
  final AppLanguageManager? appLanguageManager;
  final GoRouter? routerConfig;

  @override
  State<LifelightApp> createState() => _LifelightAppState();
}

class _LifelightAppState extends State<LifelightApp> {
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

  void _unAuthenticatedReasonListener(BuildContext context, AuthState state) {
    if (state is AuthUnauthenticated) {
      final reason = state.reason;
      final msg = reason?.displayMessage ?? '';
      if (msg.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AppToast.show(message: msg, type: reason!.displayToastType);
        });
      }
    }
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
            listener: (context, state) {
              if (state case AppLanguageReady(:final languageCode)) {
                _appLanguageManager.updateLanguage(languageCode);
              }
            },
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
