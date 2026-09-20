import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:markdown/markdown.dart' as md;

/// Renders Markdown as one or more ellipsized lines without expanding a list
/// preview beyond its allotted space.
class MarkdownPreview extends StatelessWidget {
  const MarkdownPreview({
    required this.data,
    required this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.linkStyle,
    super.key,
  });

  final String data;
  final TextStyle style;
  final int maxLines;
  final TextOverflow overflow;
  final TextStyle? linkStyle;

  @override
  Widget build(BuildContext context) {
    final document = md.Document(extensionSet: md.ExtensionSet.gitHubFlavored);
    final nodes = document.parseLines(const LineSplitter().convert(data));

    return Text.rich(
      TextSpan(style: style, children: _spans(nodes, style)),
      maxLines: maxLines,
      overflow: overflow,
      softWrap: maxLines != 1,
    );
  }

  List<InlineSpan> _spans(List<md.Node> nodes, TextStyle inheritedStyle) {
    final spans = <InlineSpan>[];
    for (final node in nodes) {
      spans.addAll(_spansForNode(node, inheritedStyle));
    }
    return spans;
  }

  List<InlineSpan> _spansForNode(md.Node node, TextStyle inheritedStyle) {
    if (node is md.Text) return [TextSpan(text: node.text, style: inheritedStyle)];
    if (node is! md.Element) return const [];

    final style = switch (node.tag) {
      'strong' => inheritedStyle.copyWith(fontWeight: FontWeight.bold),
      'em' => inheritedStyle.copyWith(fontStyle: FontStyle.italic),
      'del' => inheritedStyle.copyWith(decoration: TextDecoration.lineThrough),
      'code' => inheritedStyle.copyWith(fontFamily: 'monospace'),
      'a' => linkStyle ?? inheritedStyle,
      _ => inheritedStyle,
    };
    final spans = <InlineSpan>[];
    if (node.tag == 'li') spans.add(TextSpan(text: '• ', style: style));
    spans.addAll(_spans(node.children ?? const [], style));
    if (_isBlock(node.tag)) spans.add(TextSpan(text: ' ', style: style));
    return spans;
  }

  bool _isBlock(String tag) => switch (tag) {
        'blockquote' ||
        'div' ||
        'h1' ||
        'h2' ||
        'h3' ||
        'h4' ||
        'h5' ||
        'h6' ||
        'li' ||
        'ol' ||
        'p' ||
        'pre' ||
        'ul' =>
          true,
        _ => false,
      };
}
