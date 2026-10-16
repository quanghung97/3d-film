import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/common/widgets/markdown/streaming_error.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

export 'app_markdown_surface.dart';
export 'streaming_error.dart' show StreamingErrorSurface;

typedef AppStreamingMarkdownV2TapLinkCallback =
    void Function(String text, String? href, String title);

/// Renders an app-styled answer with the local Lifelight Markdown renderer.
class AppStreamingMarkdownV2 extends StatefulWidget {
  /// Creates a streaming Markdown view backed by `lifelight_markdown`.
  const AppStreamingMarkdownV2({
    super.key,
    this.bodyKey,
    this.surface = AppMarkdownSurface.light,
    this.text,
    this.stream,
    this.isStreaming = false,
    this.bodyStyle,
    this.textAlign = TextAlign.start,
    this.styleSheet,
    this.revealText = true,
    this.charsPerTick = 2,
    this.tickInterval = const Duration(milliseconds: 33),
    this.showStreamingIndicator = true,
    this.waitingLabel,
    this.indicatorColor,
    this.tapToSkip = true,
    this.onCompleted,
    this.selectable = false,
    this.onTapLink,
    this.isError = false,
    this.onRetryWhenError,
    this.errorSurface = StreamingErrorSurface.light,
  }) : assert(text == null || stream == null, 'Supply either text or stream'),
       assert(charsPerTick > 0, 'charsPerTick must be positive');

  /// Optional key on the actual renderer, for repeated message instances.
  final Key? bodyKey;

  /// The page surface used for readable content and waiting defaults.
  final AppMarkdownSurface surface;

  /// The full answer received so far.
  final String? text;

  /// A stream of delta chunks appended to the answer.
  final Stream<String>? stream;

  /// Whether a text source may still receive another chunk.
  final bool isStreaming;

  /// Base paragraph style; unset values use the app's default body style.
  final TextStyle? bodyStyle;

  /// Alignment for paragraph text.
  final TextAlign textAlign;

  /// Overrides for the local renderer's style sheet.
  final LifelightMarkdownStyleSheet? styleSheet;

  /// Whether new text is revealed progressively.
  final bool revealText;

  /// Characters revealed per tick at the base cadence.
  final int charsPerTick;

  /// Delay between two reveals.
  final Duration tickInterval;

  /// Whether to show animated dots while the source is active.
  final bool showStreamingIndicator;

  /// Status copy shown beside the dots before any text arrives.
  final String? waitingLabel;

  /// Colour of the animated dots and waiting copy.
  final Color? indicatorColor;

  /// Whether tapping reveals the current answer immediately.
  final bool tapToSkip;

  /// Called once after the answer has finished revealing.
  final VoidCallback? onCompleted;

  /// Whether the rendered answer can be selected.
  final bool selectable;

  /// Called when the reader taps a Markdown link.
  final AppStreamingMarkdownV2TapLinkCallback? onTapLink;

  /// Whether to show the app's retry surface instead of Markdown.
  final bool isError;

  /// Called by the retry action in the error surface.
  final VoidCallback? onRetryWhenError;

  /// Palette used for the error surface.
  final StreamingErrorSurface errorSurface;

  @override
  State<AppStreamingMarkdownV2> createState() => _AppStreamingMarkdownV2State();
}

class _AppStreamingMarkdownV2State extends State<AppStreamingMarkdownV2> {
  StreamSubscription<String>? _subscription;
  String _streamText = '';
  bool _streamIsOpen = false;
  int _streamGeneration = 0;

  @override
  void initState() {
    super.initState();
    _bindStream();
  }

  @override
  void didUpdateWidget(covariant AppStreamingMarkdownV2 oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stream != oldWidget.stream) {
      _streamGeneration++;
      unawaited(_subscription?.cancel());
      _subscription = null;
      _streamText = '';
      _streamIsOpen = false;
      _bindStream();
    }
  }

  @override
  void dispose() {
    _streamGeneration++;
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _bindStream() {
    final stream = widget.stream;
    if (stream == null) {
      return;
    }
    _streamIsOpen = true;
    final generation = ++_streamGeneration;
    _subscription = stream.listen(
      (chunk) {
        if (!mounted || generation != _streamGeneration) {
          return;
        }
        setState(() => _streamText += chunk);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!mounted || generation != _streamGeneration) {
          return;
        }
        setState(() => _streamIsOpen = false);
      },
      onDone: () {
        if (!mounted || generation != _streamGeneration) {
          return;
        }
        setState(() => _streamIsOpen = false);
      },
      cancelOnError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isError) {
      return StreamingErrorWidget(
        onRetry: widget.onRetryWhenError,
        surface: widget.errorSurface,
        errorKey: AppStreamingMarkdownV2Key.error,
        retryKey: AppStreamingMarkdownV2Key.errorRetry,
      );
    }

    final text = widget.stream == null ? widget.text ?? '' : _streamText;
    final isStreaming = widget.stream == null
        ? widget.isStreaming
        : _streamIsOpen;
    final showIndicator = widget.showStreamingIndicator && isStreaming;
    final dark = widget.surface == AppMarkdownSurface.dark;
    final indicatorColor =
        widget.indicatorColor ??
        (dark
            ? context.appColors.text.base.white
            : context.appColors.text.onPrimary);
    final renderedText = isStreaming ? _sanitizePartialMarkdown(text) : text;

    if (renderedText.isEmpty && showIndicator) {
      final dots = _AnimatedDots(
        indicatorKey: AppStreamingMarkdownV2Key.caret,
        color: indicatorColor,
      );
      final waitingLabel = widget.waitingLabel;
      if (text.isNotEmpty || waitingLabel == null) {
        return dots;
      }
      return Text.rich(
        key: AppStreamingMarkdownV2Key.waitingLabel,
        TextSpan(
          style: context.textTheme.body.text4Intrinsic.copyWith(
            color:
                widget.indicatorColor ??
                (dark
                    ? context.appColors.text.base.whiteSecondary
                    : context.appColors.text.onPrimary),
          ),
          children: [
            TextSpan(text: waitingLabel),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: dots,
            ),
          ],
        ),
      );
    }

    final body = context.textTheme.body.text4
        .copyWith(
          color: dark
              ? context.appColors.text.base.white
              : context.appColors.text.onPrimary,
          height: 1.4,
        )
        .merge(widget.bodyStyle);
    final metrics = _defaultStyleSheet(context, body);
    final markdown = AppMarkdown(
      renderedText,
      rendererKey: widget.bodyKey ?? AppStreamingMarkdownV2Key.body,
      surface: widget.surface,
      style: body,
      styleSheet: widget.styleSheet?.merge(metrics) ?? metrics,
      textAlign: widget.textAlign,
      onLinkTap: (url, label) => widget.onTapLink?.call(label, url, label),
      animation: widget.revealText
          ? LifelightMarkdownAnimation.typewriter
          : LifelightMarkdownAnimation.none,
      isStreaming: isStreaming,
      charactersPerSecond:
          widget.charsPerTick /
          (widget.tickInterval.inMicroseconds / Duration.microsecondsPerSecond),
      trailingIndicator: widget.showStreamingIndicator
          ? _AnimatedDots(
              indicatorKey: AppStreamingMarkdownV2Key.caret,
              color: indicatorColor,
            )
          : null,
      tapToSkip: widget.tapToSkip,
      onCompleted: widget.onCompleted,
      snapInitialText: false,
    );
    return widget.selectable ? SelectionArea(child: markdown) : markdown;
  }

  LifelightMarkdownStyleSheet _defaultStyleSheet(
    BuildContext context,
    TextStyle body,
  ) {
    final heading = body.copyWith(fontWeight: FontWeight.w600);
    EdgeInsets headingPadding(double top) =>
        EdgeInsets.only(top: top, bottom: AppSpacing.xs);
    return LifelightMarkdownStyleSheet(
      blockSpacing: 4.h,
      heading: HeadingStyle(
        showDivider: false,
        levelTextStyles: {
          1: heading.copyWith(fontSize: body.fontSize! * 1.25),
          2: heading.copyWith(fontSize: body.fontSize! * 1.15),
          3: heading.copyWith(fontSize: body.fontSize! * 1.07),
          4: heading,
          5: heading,
          6: heading,
        },
        levelPaddings: {
          1: headingPadding(AppSpacing.md),
          2: headingPadding(AppSpacing.md),
          3: headingPadding(AppSpacing.sm),
          4: headingPadding(AppSpacing.sm),
          5: headingPadding(AppSpacing.sm),
          6: headingPadding(AppSpacing.sm),
        },
      ),
      blockQuote: BlockQuoteStyle(
        barWidth: 0,
        padding: EdgeInsets.only(left: 12.w),
        margin: EdgeInsets.zero,
        textStyle: body.copyWith(fontStyle: FontStyle.italic),
      ),
      list: ListStyle(indent: AppSpacing.lg, gapAfterMarker: AppSpacing.sm),
    );
  }
}

String _sanitizePartialMarkdown(String text) {
  final lines = text.split('\n');
  final output = StringBuffer();
  String? openFence;

  for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
    final line = lines[lineIndex];
    final trimmed = line.trimLeft();
    final fenceMatch = RegExp(r'^(`{3,}|~{3,})').firstMatch(trimmed);

    if (openFence != null) {
      output.write(line);
      if (trimmed.startsWith(openFence)) {
        openFence = null;
      }
    } else if (fenceMatch != null) {
      openFence = fenceMatch.group(1);
      output.write(line);
    } else {
      output.write(_sanitizePartialInlineMarkdown(line));
    }

    if (lineIndex < lines.length - 1) {
      output.write('\n');
    }
  }

  if (openFence != null) {
    if (!text.endsWith('\n')) {
      output.write('\n');
    }
    output.write(openFence);
  }

  return output.toString();
}

String _sanitizePartialInlineMarkdown(String line) {
  // A hash-only line may be the first delta of an ATX heading. The parser
  // treats it as text until the heading's required space and title arrive.
  if (RegExp(r'^\s*#{1,6}\s*$').hasMatch(line)) {
    return '';
  }

  final output = StringBuffer();
  final blockPrefix = RegExp(
    r'^\s*(?:#{1,6}\s+|>\s?|[-+*]\s+|\d+[.)]\s+)',
  ).firstMatch(line);
  var index = blockPrefix?.end ?? 0;

  output.write(line.substring(0, index));
  while (index < line.length) {
    final char = line[index];
    if (char == r'\') {
      if (index < line.length - 1) {
        output.write(line.substring(index, index + 2));
        index += 2;
      } else {
        index++;
      }
      continue;
    }

    if (char == '[') {
      final labelEnd = _findUnescaped(line, ']', index + 1);
      if (labelEnd == -1) {
        break;
      }
      if (labelEnd + 1 < line.length && line[labelEnd + 1] == '(') {
        final targetEnd = _findUnescaped(line, ')', labelEnd + 2);
        if (targetEnd == -1) {
          break;
        }
        output.write(line.substring(index, targetEnd + 1));
        index = targetEnd + 1;
        continue;
      }
    }

    if (char == '`' || char == '*' || char == '_') {
      final runLength = _markerRunLength(line, index, char);
      final canOpen = char == '`' || _canOpenEmphasis(line, index, runLength);
      if (canOpen) {
        final marker = char * runLength;
        final close = _findUnescaped(line, marker, index + runLength);
        if (close == -1) {
          index += runLength;
          continue;
        }
        output.write(line.substring(index, close + runLength));
        index = close + runLength;
        continue;
      }
      output.write(line.substring(index, index + runLength));
      index += runLength;
      continue;
    }

    output.write(char);
    index++;
  }

  return output.toString();
}

int _findUnescaped(String text, String marker, int start) {
  var index = text.indexOf(marker, start);
  while (index != -1) {
    var backslashes = 0;
    for (
      var previous = index - 1;
      previous >= 0 && text[previous] == r'\';
      previous--
    ) {
      backslashes++;
    }
    if (backslashes.isEven) {
      return index;
    }
    index = text.indexOf(marker, index + marker.length);
  }
  return -1;
}

int _markerRunLength(String text, int start, String marker) {
  var end = start;
  while (end < text.length && text[end] == marker) {
    end++;
  }
  return end - start;
}

bool _canOpenEmphasis(String text, int start, int runLength) {
  final next = start + runLength;
  if (next >= text.length || RegExp(r'\s').hasMatch(text[next])) {
    return false;
  }
  if (start == 0) {
    return true;
  }
  final previous = text[start - 1];
  return RegExp(r'\s|[^\w\s]').hasMatch(previous);
}

/// The three animated dots used by the streaming Markdown indicators.
class _AnimatedDots extends StatefulWidget {
  const _AnimatedDots({required this.color, this.indicatorKey});

  final Color color;
  final Key? indicatorKey;

  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 1000);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    key: widget.indicatorKey,
    animation: _controller,
    builder: (context, child) => Padding(
      padding: EdgeInsetsDirectional.only(start: 4.w),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (index) => Padding(
            padding: EdgeInsetsDirectional.only(end: index < 2 ? 2.w : 0),
            child: Opacity(
              opacity: _opacityFor(index),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: 3.r),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  double _opacityFor(int index) {
    const dotCount = 3;
    final shifted = (_controller.value - (index / dotCount)) % 1.0;
    final wave = 1 - ((shifted - 0.5).abs() * 2);
    return 0.25 + (wave.clamp(0.0, 1.0) * 0.75);
  }
}
