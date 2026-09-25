import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Selected page, plus any tab still resolving whether it may be opened.
@immutable
class HomePageControllerState {
  const HomePageControllerState({required this.page, this.busyIndex});

  /// Currently selected destination in the home `PageView`.
  final int page;

  /// Tab whose destination is still being resolved — its icon renders a
  /// spinner and the page has not changed yet. Null while nothing is pending.
  ///
  /// The journal tab probes its PIN gate before the page is allowed to change,
  /// so the bar has to show progress for a tab that is not selected.
  final int? busyIndex;

  HomePageControllerState copyWith({int? page, int? busyIndex}) =>
      HomePageControllerState(
        page: page ?? this.page,
        busyIndex: busyIndex,
      );

  @override
  bool operator ==(Object other) =>
      other is HomePageControllerState &&
      other.page == page &&
      other.busyIndex == busyIndex;

  @override
  int get hashCode => Object.hash(page, busyIndex);
}

/// Coordinates the selected page in the home `PageView`.
class HomePageControllerCubit extends Cubit<HomePageControllerState> {
  HomePageControllerCubit({int initialPage = 0})
    : super(HomePageControllerState(page: initialPage));

  /// Updates the selected page after a swipe or a completed page animation.
  void pageChanged(int index) {
    if (index == state.page) return;
    emit(state.copyWith(page: index, busyIndex: state.busyIndex));
  }

  /// Requests a destination change from the bottom navigation bar.
  ///
  /// Clears [HomePageControllerState.busyIndex]: arriving at the destination
  /// is the end of whatever was being resolved to get there.
  void selectPage(int index) {
    if (index == state.page && state.busyIndex == null) return;
    emit(HomePageControllerState(page: index));
  }

  /// Marks [index] as resolving whether it can be opened, without changing the
  /// selected page.
  void markBusy(int index) {
    if (state.busyIndex == index) return;
    emit(state.copyWith(busyIndex: index));
  }

  /// Clears the pending marker, leaving the selected page untouched — the
  /// destination either opened, was cancelled, or failed.
  void clearBusy() {
    if (state.busyIndex == null) return;
    emit(HomePageControllerState(page: state.page));
  }
}
