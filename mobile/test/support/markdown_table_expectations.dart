import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks table geometry inside the keyed renderer, including WidgetSpan cells.
void expectMarkdownTablesFit(
  WidgetTester tester,
  Key rendererKey, {
  bool expectWrappedText = false,
}) {
  final root = tester.element(find.byKey(rendererKey));
  final bounds = tester.getRect(find.byKey(rendererKey));
  var tables = 0;
  var wrapped = false;

  void visit(Element element, {bool inTable = false}) {
    final widget = element.widget;
    if (widget is Table) {
      element.visitAncestorElements((ancestor) {
        if (identical(ancestor, root)) return false;
        final parent = ancestor.widget;
        if (parent is Scrollable) {
          expect(
            axisDirectionToAxis(parent.axisDirection),
            isNot(Axis.horizontal),
            reason: 'Markdown tables must not require horizontal scrolling',
          );
        }
        return true;
      });
      tables++;
      inTable = true;
      final box = element.renderObject! as RenderBox;
      final left = box.localToGlobal(Offset.zero).dx;
      expect(left, greaterThanOrEqualTo(bounds.left - 0.1));
      expect(left + box.size.width, lessThanOrEqualTo(bounds.right + 0.1));
    }
    if (inTable && widget is RichText) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = widget.text.toPlainText();
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      );
      if (boxes.map((box) => box.top).toSet().length > 1) wrapped = true;
      // Wrapped trailing spaces can extend past the line; visible glyphs cannot.
      for (final word in RegExp(r'\S+').allMatches(text)) {
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        )) {
          expect(box.left, greaterThanOrEqualTo(-0.1), reason: word.group(0));
          expect(
            box.right,
            lessThanOrEqualTo(paragraph.size.width + 0.1),
            reason: word.group(0),
          );
          expect(box.bottom, lessThanOrEqualTo(paragraph.size.height + 0.1));
        }
      }
      expect(paragraph.didExceedMaxLines, isFalse);
    }
    element.visitChildren((child) => visit(child, inTable: inTable));
  }

  visit(root);
  expect(tables, greaterThan(0), reason: 'The fixture must render a table');
  if (expectWrappedText) {
    expect(wrapped, isTrue, reason: 'Long table text must wrap, not shrink');
  }
}
