import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/scroll_to_item_controller.dart';

/// A lazy list does not build an item that is far below the fold, so the
/// item has no context to scroll to. [ScrollToItemController] lands near it
/// first, lets that frame build, then centres it exactly.
void main() {
  testWidgets('brings an unbuilt item far down a lazy list into view', (
    tester,
  ) async {
    final keys = {for (var i = 0; i < 60; i++) i: GlobalKey()};
    final controller = ScrollToItemController();
    addTearDown(controller.dispose);

    await _pump(tester, controller, keys);
    expect(
      find.byKey(_itemKey(55)),
      findsNothing,
      reason: 'the item must start unbuilt for this to prove anything',
    );

    controller.scrollToItem(index: 55, itemCount: 60, keyOf: keys.and);
    await tester.pumpAndSettle();

    expect(find.byKey(_itemKey(55)), findsOneWidget);
    final rect = tester.getRect(find.byKey(_itemKey(55)));
    expect(rect.top, inInclusiveRange(0, 600));
  });

  testWidgets('leaves the list alone when the index is out of range', (
    tester,
  ) async {
    final keys = {for (var i = 0; i < 60; i++) i: GlobalKey()};
    final controller = ScrollToItemController();
    addTearDown(controller.dispose);

    await _pump(tester, controller, keys);
    final before = controller.offset;

    controller.scrollToItem(index: -1, itemCount: 60, keyOf: keys.and);
    await tester.pumpAndSettle();

    expect(controller.offset, before);
  });

  testWidgets('does nothing before the list is attached', (tester) async {
    final controller = ScrollToItemController();
    addTearDown(controller.dispose);

    controller.scrollToItem(
      index: 3,
      itemCount: 10,
      keyOf: (_) => GlobalKey(),
    );

    expect(controller.hasClients, isFalse);
  });
}

ValueKey<String> _itemKey(int index) => ValueKey<String>('item.$index');

Future<void> _pump(
  WidgetTester tester,
  ScrollToItemController controller,
  Map<int, GlobalKey> keys,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView.builder(
          controller: controller,
          itemCount: keys.length,
          itemBuilder: (_, index) => KeyedSubtree(
            key: keys[index],
            child: SizedBox(
              key: _itemKey(index),
              height: 120,
              child: Text('row $index'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

extension on Map<int, GlobalKey> {
  GlobalKey? and(int index) => this[index];
}
