import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Root widget of the app.
///
/// Initializes responsive sizing via [ScreenUtilPlusInit] against the
/// 390×844 design size, then boots `MaterialApp.router` with the central
/// GoRouter. The app-scoped [AuthBloc] is provided once here and reused
/// across every route.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // App-scoped @lazySingleton — its lifecycle is owned by DI, so it is
  // provided (not created/closed) here and lives for the whole app.
  late final AuthBloc _authBloc = sl<AuthBloc>()
    ..add(const AuthEvent.startupRequested());
  late final GoRouter _router = buildAppRouter(_authBloc);

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: _authBloc,
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        autoRebuild: false,
        builder: (context, child) {
          return MaterialApp.router(
            onGenerateTitle: (context) =>
                AppLocalizations.of(context)!.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            locale: const Locale('en'),
            routerConfig: _router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
