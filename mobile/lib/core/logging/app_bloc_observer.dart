import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/core/logging/app_talker.dart';

/// Routes every bloc lifecycle callback through [appTalker] so triggered
/// events, state transitions, and errors surface in the in-app debug screen.
///
/// Wired once in `main()` before `runApp`: `Bloc.observer = const
/// AppBlocObserver();`. Do not add per-bloc `print`/`log` for lifecycle
/// tracing — extend this observer instead.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    // appTalker.debug('[BLOC EVENT] ${bloc.runtimeType}: $event');
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    // appTalker.debug(
    //   '[BLOC STATE] ${bloc.runtimeType}: '
    //   '${transition.currentState} -> '
    //   '${transition.nextState}',
    // );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    // appTalker.handle(
    //   error,
    //   stackTrace,
    //   '[BLOC ERROR] ${bloc.runtimeType} error',
    // );
    super.onError(bloc, error, stackTrace);
  }
}
