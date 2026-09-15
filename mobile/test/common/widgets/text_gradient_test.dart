import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';

void main() {
  testWidgets('keeps the text child and configurable shader settings', (
    tester,
  ) async {
    const gradient = LinearGradient(colors: [Colors.amber, Colors.brown]);
    const text = Text(
      'Priest',
      textAlign: TextAlign.right,
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
    );
    const key = ValueKey<String>('textGradient.test');

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TextGradient(
            key: key,
            gradient: gradient,
            blendMode: BlendMode.multiply,
            child: text,
          ),
        ),
      ),
    );

    final widget = tester.widget<TextGradient>(find.byKey(key));
    expect(widget.gradient, gradient);
    expect(widget.blendMode, BlendMode.multiply);
    expect(widget.child, text);
  });
}
