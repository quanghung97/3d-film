// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Hides markdown syntax that has been opened but not yet closed.
///
/// While a response is streamed in, the visible text regularly ends in the
/// middle of a construct — `**quan tr` before its closing `**` arrives. Handing
/// that to the parser renders the literal markers, which then disappear a few
/// frames later as the text snaps into its formatted form. Trimming the
/// dangling opener keeps the prose stable: characters only ever gain styling,
/// they never appear and vanish.
///
/// The scan is deliberately shallow. It resolves the constructs that actually
/// flicker in practice — emphasis, inline code, links and fenced blocks — and
/// leaves everything else to the real parser, which sees the final text once
/// the message completes.
String sanitizePartialMarkdown(String text) {
  if (text.isEmpty) {
    return text;
  }

  final _Scanner scanner = _Scanner(text)..scan();

  // An unterminated fence is closed rather than hidden: the code inside is
  // already legible, and hiding it would blank out a whole block mid-answer.
  if (scanner.openFence != null) {
    final String fence = scanner.openFence!;
    return text.endsWith('\n') ? '$text$fence' : '$text\n$fence';
  }

  return scanner.apply();
}

/// Walks the text once, tracking which constructs are still open at the end.
class _Scanner {
  _Scanner(this.text);

  final String text;

  /// The fence that opened a still-unterminated code block, if any.
  String? openFence;

  /// Where to cut the text so no dangling opener remains visible. Only set for
  /// a half-written link, whose `[`/`](` scaffolding carries no prose.
  int? truncationIndex;

  /// Marker spans to remove in place. Their content is real prose, so only the
  /// `*`, `_` or `` ` `` characters are dropped while the words stay visible.
  final List<_MarkerSpan> _strays = <_MarkerSpan>[];

  void scan() {
    final List<String> lines = text.split('\n');
    int lineStart = 0;

    for (final String line in lines) {
      final String trimmed = line.trimLeft();

      if (openFence != null) {
        if (trimmed.startsWith(openFence!)) {
          openFence = null;
        }
        lineStart += line.length + 1;
        continue;
      }

      final String? fence = _fenceOf(trimmed);
      if (fence != null) {
        openFence = fence;
        lineStart += line.length + 1;
        continue;
      }

      _scanInline(line, lineStart);
      lineStart += line.length + 1;
    }
  }

  /// Rewrites the text with every unresolved opener hidden.
  String apply() {
    if (truncationIndex != null) {
      return text.substring(0, truncationIndex);
    }
    if (_strays.isEmpty) {
      return text;
    }

    final StringBuffer out = StringBuffer();
    int cursor = 0;
    for (final _MarkerSpan span in _strays) {
      out
        ..write(text.substring(cursor, span.start))
        ..write(text.substring(span.start, span.end).replaceAll(RegExp(r'[*_`]'), ''));
      cursor = span.end;
    }
    out.write(text.substring(cursor));
    return out.toString();
  }

  /// Returns the fence token (``` or ~~~) opening [trimmed], or null.
  String? _fenceOf(String trimmed) {
    for (final String token in const <String>['```', '~~~']) {
      if (trimmed.startsWith(token)) {
        return token;
      }
    }
    return null;
  }

  void _scanInline(String line, int lineStart) {
    // A leading list bullet or heading marker is block syntax, not emphasis.
    int i = _skipBlockPrefix(line);

    while (i < line.length) {
      final String char = line[i];

      if (char == r'\') {
        // A trailing backslash is a half-written escape; anything else escapes
        // the next character, so neither can open a run.
        if (i == line.length - 1 && lineStart + i == text.length - 1) {
          truncationIndex = _min(truncationIndex, lineStart + i);
        }
        i += 2;
        continue;
      }

      if (char == '`' ||
          ((char == '*' || char == '_') && _canOpenEmphasis(line, i))) {
        final int runLength = _runLength(line, i, char);
        final int close = _findClose(line, i + runLength, char * runLength);
        if (close == -1) {
          // Unclosed: drop the marker run itself, keep the prose after it.
          _strays.add(_MarkerSpan(lineStart + i, lineStart + i + runLength));
          i += runLength;
          continue;
        }
        i = close + runLength;
        continue;
      }

      if (char == '[') {
        final int end = _findLinkEnd(line, i);
        if (end == -1) {
          // A half-written link is pure scaffolding — its label reads as prose
          // only once the target arrives, so hide it until then.
          truncationIndex = _min(truncationIndex, lineStart + i);
          return;
        }
        i = end;
        continue;
      }

      i++;
    }
  }

  /// Skips a leading list bullet, blockquote or heading so their markers are
  /// not mistaken for emphasis openers.
  int _skipBlockPrefix(String line) {
    final RegExpMatch? match = _blockPrefix.firstMatch(line);
    return match?.end ?? 0;
  }

  /// Whether [line] at [offset] can start an emphasis run under the relevant
  /// Markdown delimiter rule: it must lead into non-whitespace text and cannot
  /// be an arithmetic/operator character following a word or digit.
  bool _canOpenEmphasis(String line, int offset) {
    final int next = offset + 1;
    if (next >= line.length || _isWhitespace(line[next])) {
      return false;
    }
    if (offset == 0) {
      return true;
    }

    final String previous = line[offset - 1];
    return _isWhitespace(previous) || _isPunctuation(previous);
  }

  bool _isWhitespace(String character) => RegExp(r'\s').hasMatch(character);

  bool _isPunctuation(String character) => RegExp(r'[^\w\s]').hasMatch(character);

  int _runLength(String line, int start, String char) {
    int end = start;
    while (end < line.length && line[end] == char) {
      end++;
    }
    return end - start;
  }

  /// Finds [token] at or after [from], skipping escaped characters.
  int _findClose(String line, int from, String token) {
    int i = from;
    while (i < line.length) {
      if (line[i] == r'\') {
        i += 2;
        continue;
      }
      if (line.startsWith(token, i)) {
        return i;
      }
      i++;
    }
    return -1;
  }

  /// Returns the offset just past a complete `[label](target)`, or -1 when the
  /// link is still being written.
  int _findLinkEnd(String line, int start) {
    final int labelEnd = _findClose(line, start + 1, ']');
    if (labelEnd == -1 || labelEnd + 1 >= line.length) {
      return -1;
    }
    if (line[labelEnd + 1] != '(') {
      // A bare `[text]` is not a link; let the parser render it literally.
      return labelEnd + 1;
    }
    final int targetEnd = _findClose(line, labelEnd + 2, ')');
    return targetEnd == -1 ? -1 : targetEnd + 1;
  }
}

/// A run of marker characters to strip, as `[start, end)` in the full text.
class _MarkerSpan {
  const _MarkerSpan(this.start, this.end);

  /// Offset of the first marker character.
  final int start;

  /// Offset just past the last marker character.
  final int end;
}

int? _min(int? a, int b) => a == null || b < a ? b : a;

/// Leading block syntax: list bullets, ordered markers, quotes and headings.
final RegExp _blockPrefix = RegExp(r'^\s*(?:(?:[-*+]|\d+[.)])\s+|>+\s*|#{1,6}\s+)');
