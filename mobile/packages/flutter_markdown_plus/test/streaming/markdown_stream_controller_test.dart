import 'dart:async';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkdownStreamController', () {
    late MarkdownStreamController controller;

    setUp(() {
      controller = MarkdownStreamController(
        vsync: const TestVSync(),
        charsPerTick: 2,
        tickInterval: const Duration(milliseconds: 20),
      );
    });

    tearDown(() => controller.dispose());

    test('starts empty and not streaming', () {
      expect(controller.visibleText, '');
      expect(controller.isStreaming, isFalse);
      expect(controller.isComplete, isTrue);
    });

    testWidgets('reveals appended text gradually rather than all at once', (tester) async {
      controller.append('abcdef');

      expect(controller.visibleText, '', reason: 'nothing is revealed before the first tick');

      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.visibleText, 'ab');

      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.visibleText, 'abcd');

      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.visibleText, 'abcdef');
    });

    testWidgets('stops ticking once the buffer is drained', (tester) async {
      controller.append('ab');
      await tester.pump(const Duration(milliseconds: 20));

      expect(controller.visibleText, 'ab');
      expect(controller.isStreaming, isFalse);
    });

    testWidgets('notifies listeners only while text is revealed', (tester) async {
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.append('abcd');
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));
      final int afterDrain = notifications;

      await tester.pump(const Duration(milliseconds: 100));
      expect(notifications, afterDrain, reason: 'an idle controller must not rebuild its listeners');
    });

    testWidgets('catches up faster when the pending buffer grows large', (tester) async {
      controller.append('x' * 400);
      await tester.pump(const Duration(milliseconds: 20));

      expect(
        controller.visibleText.length,
        greaterThan(2),
        reason: 'a large backlog must reveal more than charsPerTick to avoid falling behind',
      );

      controller.skipToEnd();
    });

    testWidgets('skipToEnd reveals everything immediately', (tester) async {
      controller.append('abcdef');
      controller.skipToEnd();

      expect(controller.visibleText, 'abcdef');
      expect(controller.isStreaming, isFalse);
    });

    testWidgets('appending after a drain resumes revealing', (tester) async {
      controller.append('ab');
      await tester.pump(const Duration(milliseconds: 20));

      controller.append('cd');
      await tester.pump(const Duration(milliseconds: 20));

      expect(controller.visibleText, 'abcd');
    });

    testWidgets('setText replaces the target and keeps the revealed prefix', (tester) async {
      controller.setText('abcdef');
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.visibleText, 'ab');

      // A growing full-text source: the new value extends the old one.
      controller.setText('abcdefgh');
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.visibleText, 'abcd', reason: 'revealed text must not restart from empty');

      controller.skipToEnd();
    });

    testWidgets('setText with unrelated text restarts the reveal', (tester) async {
      controller.setText('abcdef');
      await tester.pump(const Duration(milliseconds: 20));

      controller.setText('zzz');
      expect(controller.visibleText, '', reason: 'a non-prefix change is a new message');

      controller.skipToEnd();
    });

    testWidgets('attach consumes a chunk stream', (tester) async {
      final chunks = StreamController<String>();
      controller.attach(chunks.stream);

      chunks.add('ab');
      chunks.add('cd');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));

      expect(controller.visibleText, 'abcd');
      await chunks.close();
    });

    testWidgets('a closed source stream still finishes revealing the buffer', (tester) async {
      final chunks = StreamController<String>();
      controller.attach(chunks.stream);

      chunks.add('abcd');
      await tester.pump();
      await chunks.close();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));

      expect(controller.visibleText, 'abcd');
      expect(controller.isComplete, isTrue);
    });

    testWidgets('dispose during an active reveal does not tick again', (tester) async {
      controller.append('abcdef');
      await tester.pump(const Duration(milliseconds: 20));
      controller.dispose();

      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.takeException(), isNull);

      // Guard the tearDown against a second dispose.
      controller = MarkdownStreamController(vsync: const TestVSync());
    });
  });
}
