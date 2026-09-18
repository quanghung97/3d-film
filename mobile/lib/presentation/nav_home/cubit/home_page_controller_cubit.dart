import 'package:flutter_bloc/flutter_bloc.dart';

/// Coordinates the selected page in the home [PageView].
class HomePageControllerCubit extends Cubit<int> {
  HomePageControllerCubit({int initialPage = 0}) : super(initialPage);

  /// Updates the selected page after a swipe or a completed page animation.
  void pageChanged(int index) {
    if (index == state) return;
    emit(index);
  }

  /// Requests a destination change from the bottom navigation bar.
  void selectPage(int index) {
    if (index == state) return;
    emit(index);
  }
}
