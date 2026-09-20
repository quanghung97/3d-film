import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_page_controller_cubit.dart';

void main() {
  test('emits the selected page for bottom navigation and swipes', () async {
    final cubit = HomePageControllerCubit(initialPage: 1);
    addTearDown(cubit.close);

    final states = expectLater(cubit.stream, emitsInOrder([3, 2]));
    cubit.selectPage(3);
    cubit.pageChanged(2);

    await states;
    expect(cubit.state, 2);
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
    expect(cubit.state, 1);
  });
}
