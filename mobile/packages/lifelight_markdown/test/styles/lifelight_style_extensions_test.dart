import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

void main() {
  test('style sheet merges and copies Lifelight-specific styles', () {
    const defaults = LifelightMarkdownStyleSheet(
      blockSpacing: 4,
      strongStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      emphasisStyle: TextStyle(fontStyle: FontStyle.italic),
    );
    const overrides = LifelightMarkdownStyleSheet(
      blockSpacing: 10,
      strongStyle: TextStyle(color: Colors.yellow),
    );

    final merged = overrides.merge(defaults);
    expect(merged.blockSpacing, 10);
    expect(merged.strongStyle?.color, Colors.yellow);
    expect(merged.strongStyle?.fontWeight, FontWeight.bold);
    expect(merged.emphasisStyle?.fontStyle, FontStyle.italic);
    expect(merged.copyWith(blockSpacing: 12).blockSpacing, 12);
  });

  test('heading and link styles preserve level and decoration overrides', () {
    final defaults = HeadingStyle(
      showDivider: false,
      levelTextStyles: const {1: TextStyle(fontSize: 24)},
      levelPaddings: const {1: EdgeInsets.only(top: 8)},
    );
    final overrides = HeadingStyle(
      levelTextStyles: const {2: TextStyle(fontSize: 18)},
    );
    final heading = overrides.merge(defaults);
    final link = const LinkStyle(
      color: Colors.white,
      decorationColor: Colors.white54,
    ).merge(const LinkStyle(decoration: TextDecoration.underline));

    expect(heading.showDivider, isFalse);
    expect(heading.levelTextStyles?[1]?.fontSize, 24);
    expect(heading.levelTextStyles?[2]?.fontSize, 18);
    expect(heading.levelPaddings?[1], const EdgeInsets.only(top: 8));
    expect(link.color, Colors.white);
    expect(link.decorationColor, Colors.white54);
    expect(link.decoration, TextDecoration.underline);
  });
}
