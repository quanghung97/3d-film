import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_page_controller_cubit.dart';

void main() {
  test('emits the selected page for bottom navigation and swipes', () async {
    final cubit = HomePageControllerCubit(initialPage: 1);
    addTearDown(cubit.close);

    final states = expectLater(
      cubit.stream.map((state) => state.page),
      emitsInOrder([3, 2]),
    );
    cubit.selectPage(3);
    cubit.pageChanged(2);

    await states;
    expect(cubit.state.page, 2);
  });

  test('does not emit when the page is already selected', () async {
    final cubit = HomePageControllerCubit(initialPage: 1);
    addTearDown(cubit.close);

    var emissions = 0;
    final subscription = cubit.stream.listen((_) => emissions++);
    addTearDown(subscription.cancel);

    cubit.selectPage(1);
    cubit.pageChanged(1);
    await Future<void>.delayed(Duration.zero);

    expect(emissions, 0);
    expect(cubit.state.page, 1);
  });

  test('marks a tab busy without changing the selected page', () async {
    final cubit = HomePageControllerCubit();
    addTearDown(cubit.close);

    // The journal tab probes its PIN gate before the page may change, so the
    // bar shows progress on a tab that is not selected.
    cubit.markBusy(2);
    expect(cubit.state.busyIndex, 2);
    expect(cubit.state.page, 0);

    cubit.clearBusy();
    expect(cubit.state.busyIndex, isNull);
    expect(cubit.state.page, 0);
  });

  test('selecting a page clears the pending marker', () async {
    final cubit = HomePageControllerCubit();
    addTearDown(cubit.close);

    cubit.markBusy(2);
    cubit.selectPage(2);

    // Arriving at the destination ends whatever was being resolved to get
    // there — a spinner left turning would outlive its own request.
    expect(cubit.state.page, 2);
    expect(cubit.state.busyIndex, isNull);
  });

  test('a swipe keeps a pending marker for another tab', () async {
    final cubit = HomePageControllerCubit();
    addTearDown(cubit.close);

    cubit.markBusy(2);
    cubit.pageChanged(1);

    expect(cubit.state.page, 1);
    expect(cubit.state.busyIndex, 2);
  });
}
