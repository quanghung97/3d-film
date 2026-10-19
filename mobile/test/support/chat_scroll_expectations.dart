import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> expectClampedChatTranscript(
  WidgetTester tester,
  Key transcriptKey,
) async {
  final transcript = find.byKey(transcriptKey);
  expect(transcript, findsOneWidget);
  final list = tester.widget<ScrollView>(transcript);
  final position = list.controller!.position;

  for (final atTop in [true, false]) {
    // Lazy rows can revise the estimated extent after the first edge jump.
    for (var frame = 0; frame < 3; frame++) {
      position.jumpTo(
        atTop ? position.minScrollExtent : position.maxScrollExtent,
      );
      await tester.pump();
    }
    final gesture = await tester.startGesture(tester.getCenter(transcript));
    await gesture.moveBy(Offset(0, atTop ? 180 : -180));
    final draggedPixels = position.pixels;
    final minScrollExtent = position.minScrollExtent;
    final maxScrollExtent = position.maxScrollExtent;
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      draggedPixels,
      inInclusiveRange(minScrollExtent, maxScrollExtent),
      reason:
          'the transcript must not overscroll while dragging at either edge',
    );
  }

  expect(list.physics, isA<ClampingScrollPhysics>());
}
