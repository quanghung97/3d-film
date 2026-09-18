import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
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

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<AppLanguageBloc>.value(value: _appLanguageBloc),
      ],
      child: BlocListener<AppLanguageBloc, AppLanguageState>(
        listenWhen: (previous, current) =>
            current is AppLanguageReady && current != previous,
        listener: (context, state) {
          if (state case AppLanguageReady(:final languageCode)) {
            _appLanguageManager.updateLanguage(languageCode);
          }
        },
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          autoRebuild: false,
          builder: (context, child) {
            return BlocBuilder<AppLanguageBloc, AppLanguageState>(
              builder: (context, state) {
                if (state is AppLanguageInitial) {
                  return const SizedBox.shrink();
                }
                final languageCode = (state as AppLanguageReady).languageCode;
                return MaterialApp.router(
                  key: AppLanguageKey.materialApp,
                  onGenerateTitle: (context) =>
                      AppLocalizations.of(context)!.appTitle,
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: ThemeMode.light,
                  locale: Locale(languageCode),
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
