import 'package:flutter/material.dart';
import 'package:astara_markdown/astara_markdown.dart';

/// Selects whether a preview shows full text or reveals a story by word.
enum TransitOrbitWordWindowMode {
  /// Shows the full text in a bounded, ellipsized viewport.
  title,

  /// Reveals a story progressively while preserving its full semantics.
  stream,
}

/// Renders a bounded orbit preview without shifting its visible text.
class TransitOrbitMeasuredWordWindow extends StatefulWidget {
  const TransitOrbitMeasuredWordWindow({
    required this.text,
    required this.style,
    required this.maxLines,
    required this.progress,
    required this.mode,
    this.reduceMotion = false,
    this.markdown = false,
    this.styleSheet,
    this.viewportKey,
    this.textKey,
    this.semanticsKey,
    super.key,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final double progress;
  final TransitOrbitWordWindowMode mode;
  final bool reduceMotion;
  final bool markdown;
  final AstaraMarkdownStyleSheet? styleSheet;
  final Key? viewportKey;
  final Key? textKey;
  final Key? semanticsKey;

  @override
  State<TransitOrbitMeasuredWordWindow> createState() =>
      _TransitOrbitMeasuredWordWindowState();
}

class _TransitOrbitMeasuredWordWindowState
    extends State<TransitOrbitMeasuredWordWindow> {
  _MeasuredWordLayout? _layout;
  TextStyle? _layoutStyle;
  String? _layoutText;
  bool? _layoutMarkdown;
  AstaraMarkdownStyleSheet? _layoutStyleSheet;
  ColorScheme? _layoutColorScheme;

  _MeasuredWordLayout _layoutFor(ColorScheme colorScheme) {
    final style = widget.style;
    if (_layout != null &&
        _layoutStyle == style &&
        _layoutText == widget.text &&
        _layoutMarkdown == widget.markdown &&
        _layoutStyleSheet == widget.styleSheet &&
        _layoutColorScheme == colorScheme) {
      return _layout!;
    }
    _layoutStyle = style;
    _layoutText = widget.text;
    _layoutMarkdown = widget.markdown;
    _layoutStyleSheet = widget.styleSheet;
    _layoutColorScheme = colorScheme;
    _layout = _MeasuredWordLayout(
      words: _wordWindowTokens(
        widget.markdown
            ? _markdownWindowRuns(
                widget.text,
                style,
                widget.styleSheet,
                colorScheme,
              )
            : [_StyledWindowRun(widget.text, style)],
      ),
    );
    return _layout!;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final direction = Directionality.of(context);
      final textScaler = MediaQuery.textScalerOf(context);
      final layout = _layoutFor(Theme.of(context).colorScheme);
      final width = constraints.maxWidth.isFinite ? constraints.maxWidth : null;

      if (widget.mode == TransitOrbitWordWindowMode.title) {
        final visible = widget.markdown
            ? Text.rich(
                TextSpan(style: widget.style, children: layout.spansForRange()),
                key: widget.textKey,
                semanticsLabel: layout.plainText,
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
                style: widget.style,
              )
            : Text(
                layout.plainText,
                key: widget.textKey,
                semanticsLabel: layout.plainText,
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
                style: widget.style,
              );
        return SizedBox(
          width: width,
          child: ClipRect(key: widget.viewportKey, child: visible),
        );
      }

      final revealed = widget.reduceMotion
          ? layout.words.length.toDouble()
          : (widget.progress.clamp(0.0, 1.0) * layout.words.length);
      final end = revealed.ceil().clamp(0, layout.words.length);
      final spans = <TextSpan>[];
      for (var index = 0; index < end; index++) {
        final opacity = widget.reduceMotion
            ? 1.0
            : (revealed - index).clamp(0.0, 1.0);
        for (final run in layout.words[index].runs) {
          spans.add(
            TextSpan(
              text: run.text,
              style: run.style.copyWith(
                color: run.style.color?.withValues(
                  alpha: run.style.color!.a * opacity,
                ),
              ),
            ),
          );
        }
      }
      return SizedBox(
        width: width,
        child: Semantics(
          key: widget.semanticsKey,
          container: true,
          label: layout.plainText,
          child: ExcludeSemantics(
            child: ClipRect(
              key: widget.viewportKey,
              child: RichText(
                key: widget.textKey,
                text: TextSpan(style: widget.style, children: spans),
                textDirection: direction,
                textScaler: textScaler,
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _StyledWindowRun {
  const _StyledWindowRun(this.text, this.style);

  final String text;
  final TextStyle style;
}

class _WindowWord {
  const _WindowWord(this.runs);

  final List<_StyledWindowRun> runs;

  String get text => runs.map((run) => run.text).join();

  List<String> get graphemes => [
    for (final run in runs)
      for (final grapheme in run.text.characters) grapheme,
  ];
}

class _MeasuredWordLayout {
  const _MeasuredWordLayout({required this.words});

  final List<_WindowWord> words;

  String get plainText => words.map((word) => word.text).join();

  List<TextSpan> spansForRange() => [
    for (final word in words)
      for (final run in word.runs) TextSpan(text: run.text, style: run.style),
  ];
}

List<_WindowWord> _wordWindowTokens(List<_StyledWindowRun> runs) {
  final graphemes = [
    for (final run in runs)
      for (final grapheme in run.text.characters)
        _StyledWindowRun(grapheme, run.style),
  ];
  final words = <_WindowWord>[];
  final current = <_StyledWindowRun>[];
  final pendingWhitespace = <_StyledWindowRun>[];
  bool? currentIsUnspacedScript;
  var unspacedScriptLength = 0;

  void flush() {
    if (current.isEmpty) return;
    words.add(_WindowWord([...pendingWhitespace, ...current]));
    pendingWhitespace.clear();
    current.clear();
    currentIsUnspacedScript = null;
    unspacedScriptLength = 0;
  }

  for (final grapheme in graphemes) {
    if (RegExp(r'^\s+$').hasMatch(grapheme.text)) {
      flush();
      pendingWhitespace.add(grapheme);
      continue;
    }
    final isUnspacedScript = RegExp(
      r'[\u0E00-\u0E7F\u3040-\u30FF\u3400-\u9FFF\uAC00-\uD7AF]',
    ).hasMatch(grapheme.text);
    if (current.isNotEmpty && currentIsUnspacedScript != isUnspacedScript) {
      flush();
    }
    if (isUnspacedScript && unspacedScriptLength == 3) flush();
    current.add(grapheme);
    currentIsUnspacedScript = isUnspacedScript;
    if (isUnspacedScript && ++unspacedScriptLength == 3) flush();
  }
  flush();
  if (pendingWhitespace.isNotEmpty) {
    if (words.isEmpty) {
      words.add(_WindowWord([...pendingWhitespace]));
    } else {
      words[words.length - 1] = _WindowWord([
        ...words.last.runs,
        ...pendingWhitespace,
      ]);
    }
  }
  return words;
}

List<_StyledWindowRun> _markdownWindowRuns(
  String text,
  TextStyle baseStyle,
  AstaraMarkdownStyleSheet? styleSheet,
  ColorScheme colorScheme,
) {
  final runs = <_StyledWindowRun>[];

  void add(String text, TextStyle style) {
    if (text.isEmpty) return;
    if (runs.isNotEmpty && runs.last.style == style) {
      final previous = runs.removeLast();
      runs.add(_StyledWindowRun(previous.text + text, style));
    } else {
      runs.add(_StyledWindowRun(text, style));
    }
  }

  late void Function(MdNode, TextStyle) addNode;

  void addNodes(List<MdNode> nodes, TextStyle style, {String separator = ''}) {
    for (var index = 0; index < nodes.length; index++) {
      if (index > 0) add(separator, style);
      addNode(nodes[index], style);
    }
  }

  addNode = (MdNode node, TextStyle style) {
    if (node is MdParagraph) {
      addNodes(node.children, style);
    } else if (node is MdHeading) {
      addNodes(node.children, style.merge(styleSheet?.heading?.textStyle));
    } else if (node is MdBlockQuote) {
      addNodes(node.children, style.merge(styleSheet?.blockQuote?.textStyle));
    } else if (node is MdBold) {
      addNodes(
        node.children,
        style
            .copyWith(fontWeight: FontWeight.bold)
            .merge(styleSheet?.strongStyle),
      );
    } else if (node is MdItalic) {
      addNodes(
        node.children,
        style
            .copyWith(fontStyle: FontStyle.italic)
            .merge(styleSheet?.emphasisStyle),
      );
    } else if (node is MdStrike) {
      addNodes(
        node.children,
        style.copyWith(decoration: TextDecoration.lineThrough),
      );
    } else if (node is MdUnderline) {
      addNodes(
        node.children,
        style.copyWith(decoration: TextDecoration.underline),
      );
    } else if (node is MdLink) {
      final link = styleSheet?.link;
      addNodes(
        node.children,
        style.copyWith(
          color: link?.color ?? style.color,
          decoration: link?.decoration ?? TextDecoration.underline,
          decorationColor: link?.decorationColor ?? link?.color ?? style.color,
          fontWeight: link?.fontWeight ?? style.fontWeight,
        ),
      );
    } else if (node is MdInlineCode) {
      final code = (styleSheet?.inlineCode ?? const InlineCodeStyle()).resolve(
        colorScheme,
      );
      add(
        node.text,
        code.applyTo(style).copyWith(backgroundColor: code.backgroundColor),
      );
    } else if (node is MdText) {
      add(node.text, style);
    } else if (node is MdLineBreak) {
      add('\n', style);
    } else if (node is MdImage) {
      add(node.alt, style);
    } else if (node is MdSourceTag) {
      add('[${node.id}]', style);
    } else if (node is MdInlineLatex) {
      add(node.tex, style);
    } else if (node is MdBlockLatex) {
      add(node.tex, style);
    } else if (node is MdCodeBlock) {
      add(node.code, style);
    } else if (node is MdUnorderedList) {
      for (var index = 0; index < node.items.length; index++) {
        if (index > 0) add('\n', style);
        add('• ', style);
        addNodes(node.items[index].children, style);
      }
    } else if (node is MdOrderedList) {
      for (var index = 0; index < node.items.length; index++) {
        if (index > 0) add('\n', style);
        add('${node.start + index}. ', style);
        addNodes(node.items[index].children, style);
      }
    } else if (node is MdCheckbox) {
      add(node.checked ? '☑ ' : '☐ ', style);
      addNodes(node.children, style);
    } else if (node is MdRadio) {
      add(node.selected ? '◉ ' : '○ ', style);
      addNodes(node.children, style);
    } else if (node is MdTable) {
      final rows = [node.header, ...node.rows];
      for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
        if (rowIndex > 0) add('\n', style);
        for (
          var cellIndex = 0;
          cellIndex < rows[rowIndex].cells.length;
          cellIndex++
        ) {
          if (cellIndex > 0) add(' | ', style);
          addNodes(rows[rowIndex].cells[cellIndex].content, style);
        }
      }
    } else if (node is MdHorizontalRule) {
      add('\n', style);
    } else if (node is MdCustomBlock) {
      add(node.body, style);
    }
  };

  addNodes(Plusparse.parse(text).children, baseStyle, separator: '\n\n');
  return runs;
}
