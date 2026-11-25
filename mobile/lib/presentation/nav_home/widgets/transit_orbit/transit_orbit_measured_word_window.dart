import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara_markdown/astara_markdown.dart';

/// Selects whether a measured text window scrolls a title or reveals a story.
enum TransitOrbitWordWindowMode {
  /// Slides a title through a bounded two-line window.
  title,

  /// Reveals a story progressively while preserving its full semantics.
  stream,
}

/// Measures text for a bounded word window used by orbit titles and stories.
class TransitOrbitMeasuredWordWindow extends StatefulWidget {
  const TransitOrbitMeasuredWordWindow({
    required this.text,
    required this.style,
    required this.maxLines,
    required this.progress,
    required this.mode,
    required this.reduceMotion,
    this.markdown = false,
    this.styleSheet,
    this.measureStyle,
    this.viewportKey,
    this.textKey,
    this.semanticsKey,
    this.onOverflowChanged,
    super.key,
  });

  final String text;
  final TextStyle style;
  final TextStyle? measureStyle;
  final int maxLines;
  final double progress;
  final TransitOrbitWordWindowMode mode;
  final bool reduceMotion;
  final bool markdown;
  final AstaraMarkdownStyleSheet? styleSheet;
  final Key? viewportKey;
  final Key? textKey;
  final Key? semanticsKey;
  final ValueChanged<bool>? onOverflowChanged;

  @override
  State<TransitOrbitMeasuredWordWindow> createState() =>
      _TransitOrbitMeasuredWordWindowState();
}

class _TransitOrbitMeasuredWordWindowState
    extends State<TransitOrbitMeasuredWordWindow> {
  _MeasuredWordLayout? _layout;
  double? _layoutWidth;
  TextStyle? _layoutStyle;
  TextDirection? _layoutDirection;
  TextScaler? _layoutTextScaler;
  Locale? _layoutLocale;
  String? _layoutText;
  int? _layoutMaxLines;
  bool? _layoutMarkdown;
  AstaraMarkdownStyleSheet? _layoutStyleSheet;
  ColorScheme? _layoutColorScheme;
  bool? _reportedOverflow;

  _MeasuredWordLayout _measure({
    required double width,
    required TextDirection direction,
    required TextScaler textScaler,
    required Locale? locale,
    required ColorScheme colorScheme,
  }) {
    final measureStyle = widget.measureStyle ?? widget.style;
    if (_layout != null &&
        _layoutWidth == width &&
        _layoutStyle == measureStyle &&
        _layoutDirection == direction &&
        _layoutTextScaler == textScaler &&
        _layoutLocale == locale &&
        _layoutText == widget.text &&
        _layoutMaxLines == widget.maxLines &&
        _layoutMarkdown == widget.markdown &&
        _layoutStyleSheet == widget.styleSheet &&
        _layoutColorScheme == colorScheme) {
      return _layout!;
    }
    _layoutWidth = width;
    _layoutStyle = measureStyle;
    _layoutDirection = direction;
    _layoutTextScaler = textScaler;
    _layoutLocale = locale;
    _layoutText = widget.text;
    _layoutMaxLines = widget.maxLines;
    _layoutMarkdown = widget.markdown;
    _layoutStyleSheet = widget.styleSheet;
    _layoutColorScheme = colorScheme;
    _reportedOverflow = null;
    _layout = _MeasuredWordLayout.measure(
      style: measureStyle,
      runs: widget.markdown
          ? _markdownWindowRuns(
              widget.text,
              measureStyle,
              widget.styleSheet,
              colorScheme,
            )
          : [_StyledWindowRun(widget.text, measureStyle)],
      width: width,
      maxLines: widget.maxLines,
      direction: direction,
      textScaler: textScaler,
      locale: locale,
    );
    return _layout!;
  }

  void _reportOverflow(bool value) {
    final callback = widget.onOverflowChanged;
    if (callback == null || _reportedOverflow == value) return;
    _reportedOverflow = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _reportedOverflow == value) callback(value);
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : ScreenUtilPlus().screenWidth;
      final textScaler = MediaQuery.textScalerOf(context);
      final locale = Localizations.maybeLocaleOf(context);
      final direction = Directionality.of(context);
      final layout = _measure(
        width: width,
        direction: direction,
        textScaler: textScaler,
        locale: locale,
        colorScheme: Theme.of(context).colorScheme,
      );

      if (widget.mode == TransitOrbitWordWindowMode.title) {
        final range = layout.titleRange(
          progress: widget.progress,
          reduceMotion: widget.reduceMotion,
        );
        final visible = widget.markdown
            ? Text.rich(
                TextSpan(
                  style: widget.style,
                  children: layout.spansForRange(range.$1, range.$2),
                ),
                key: widget.textKey,
                semanticsLabel: layout.plainText,
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
                style: widget.style,
              )
            : Text(
                layout.textForRange(range.$1, range.$2),
                key: widget.textKey,
                semanticsLabel: layout.plainText,
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
                style: widget.style,
              );
        return SizedBox(
          width: constraints.maxWidth.isFinite ? width : null,
          child: ClipRect(key: widget.viewportKey, child: visible),
        );
      }

      final needsSlide = layout.needsSlide;
      _reportOverflow(needsSlide);
      final revealed = widget.reduceMotion
          ? layout.words.length.toDouble()
          : (widget.progress.clamp(0.0, 1.0) * layout.words.length);
      final end = revealed.ceil().clamp(0, layout.words.length);
      final start = widget.reduceMotion
          ? layout.startsForEnd[layout.words.length]
          : layout.startsForEnd[end];
      final spans = <TextSpan>[];
      for (var index = start; index < end; index++) {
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
        width: constraints.maxWidth.isFinite ? width : null,
        child: Semantics(
          key: widget.semanticsKey,
          container: widget.mode == TransitOrbitWordWindowMode.stream,
          label: widget.mode == TransitOrbitWordWindowMode.stream
              ? layout.plainText
              : null,
          child: ExcludeSemantics(
            excluding: widget.mode == TransitOrbitWordWindowMode.stream,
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
  const _MeasuredWordLayout({
    required this.words,
    required this.startsForEnd,
    required this.endsForStart,
  });

  final List<_WindowWord> words;
  final List<int> startsForEnd;
  final List<int> endsForStart;

  String get plainText => words.map((word) => word.text).join();

  bool get needsSlide =>
      words.isNotEmpty &&
      (startsForEnd.last > 0 || endsForStart.first < words.length);

  (int, int) titleRange({
    required double progress,
    required bool reduceMotion,
  }) {
    if (!needsSlide) return (0, words.length);
    final tailStart = startsForEnd.last;
    final start = reduceMotion
        ? tailStart
        : (progress.clamp(0.0, 1.0) * tailStart).round();
    final end = reduceMotion ? words.length : endsForStart[start];
    return (start, end);
  }

  String textForRange(int start, int end) =>
      words.skip(start).take(end - start).map((word) => word.text).join();

  List<TextSpan> spansForRange(int start, int end) => [
    for (final word in words.skip(start).take(end - start))
      for (final run in word.runs) TextSpan(text: run.text, style: run.style),
  ];

  factory _MeasuredWordLayout.measure({
    required TextStyle style,
    required List<_StyledWindowRun> runs,
    required double width,
    required int maxLines,
    required TextDirection direction,
    required TextScaler textScaler,
    required Locale? locale,
  }) {
    var words = _wordWindowTokens(runs);
    if (words.isEmpty) {
      return const _MeasuredWordLayout(
        words: [],
        startsForEnd: [0],
        endsForStart: [],
      );
    }

    bool fits(List<_WindowWord> candidate, int start, int end) {
      final painter = TextPainter(
        text: TextSpan(
          style: style,
          children: [
            for (final word in candidate.skip(start).take(end - start))
              for (final run in word.runs)
                TextSpan(text: run.text, style: run.style),
          ],
        ),
        textDirection: direction,
        textScaler: textScaler,
        locale: locale,
        maxLines: maxLines,
      )..layout(maxWidth: width);
      final result = !painter.didExceedMaxLines;
      painter.dispose();
      return result;
    }

    final splitLongWords = <_WindowWord>[];
    for (final word in words) {
      if (word.text.trim().isNotEmpty && !fits([word], 0, 1)) {
        splitLongWords.addAll(_splitWordToGraphemes(word));
      } else {
        splitLongWords.add(word);
      }
    }
    words = splitLongWords;

    final startsForEnd = <int>[0];
    var start = 0;
    for (var end = 1; end <= words.length; end++) {
      while (start < end - 1 && !fits(words, start, end)) {
        start++;
      }
      startsForEnd.add(start);
    }

    final endsForStart = List<int>.filled(words.length, words.length);
    var end = words.length;
    for (var wordStart = words.length - 1; wordStart >= 0; wordStart--) {
      while (end > wordStart + 1 && !fits(words, wordStart, end)) {
        end--;
      }
      endsForStart[wordStart] = end;
    }

    return _MeasuredWordLayout(
      words: words,
      startsForEnd: startsForEnd,
      endsForStart: endsForStart,
    );
  }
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

List<_WindowWord> _splitWordToGraphemes(_WindowWord word) => [
  for (final run in word.runs)
    for (final grapheme in run.text.characters)
      _WindowWord([_StyledWindowRun(grapheme, run.style)]),
];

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
