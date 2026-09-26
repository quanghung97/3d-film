import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_key.dart';
import 'package:lifelight/common/widgets/markdown/streaming_error.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

export 'package:flutter_markdown_plus/flutter_markdown_plus.dart'
    show MarkdownStyleSheet;
export 'streaming_error.dart' show StreamingErrorSurface;

/// Renders a streamed AI answer as markdown, revealed like a typewriter.
///
/// Supply either a [text] that grows as the answer accumulates, or a [stream]
/// of delta chunks straight from the transport. The reveal is paced by a
/// ticker rather than by chunk arrival, so the text flows evenly even when the
/// network delivers it in bursts, and partial markdown is hidden until its
/// syntax closes.
class AppStreamingMarkdown extends StatelessWidget {
  /// Creates a streaming markdown view.
  ///
  /// Exactly one of [text] or [stream] should be supplied.
  const AppStreamingMarkdown({
    super.key,
    this.text,
    this.stream,
    this.isStreaming = false,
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
  }) : assert(
         text == null || stream == null,
         'Supply either text or stream, not both',
       );

  /// The full answer received so far.
  final String? text;

  /// A stream of delta chunks, appended to the answer as they arrive.
  final Stream<String>? stream;

  /// Whether a BLoC-driven [text] answer can still receive another chunk.
  ///
  /// It keeps the caret visible and postpones [onCompleted] after the revealed
  /// buffer catches up. A stream source remains active until it closes instead.
  final bool isStreaming;

  /// Whether [text] is typed out or shown at once.
  ///
  /// Pass false for an answer that is already finished — whether it was
  /// complete at mount or just ended — so it is never retyped. Keep it true
  /// only while an answer is actively generating.
  final bool revealText;

  /// Overrides merged over the app's default markdown styling.
  final MarkdownStyleSheet? styleSheet;

  /// Characters revealed per tick at the base cadence.
  final int charsPerTick;

  /// Delay between two reveals.
  ///
  /// Paired with [charsPerTick] this sets the reading cadence — the default
  /// reveals roughly 60 characters per second.
  final Duration tickInterval;

  /// Whether to show a caret while the answer is still being revealed.
  final bool showStreamingIndicator;

  /// Status copy shown beside the animated dots before [text] has any
  /// content, e.g. "Looking to your chart for insight and guidance".
  ///
  /// Ignored once [text] is non-empty, where the dots trail the revealed
  /// answer instead.
  final String? waitingLabel;

  /// Colour of the animated dots and [waitingLabel], for a surface the
  /// default white-on-dark pair cannot be read against (e.g. the light
  /// rectification assistant bubble). Defaults to that white pair.
  final Color? indicatorColor;

  /// Whether tapping reveals the rest of the answer immediately.
  final bool tapToSkip;

  /// Called once each time the answer finishes revealing.
  final VoidCallback? onCompleted;

  /// Whether the revealed answer is selectable.
  final bool selectable;

  /// Whether the markdown body is in an error state.
  final bool isError;

  /// Called when the reader taps a link.
  final MarkdownTapLinkCallback? onTapLink;

  final VoidCallback? onRetryWhenError;

  /// Surface palette used by the error state.
  final StreamingErrorSurface errorSurface;

  @override
  Widget build(BuildContext context) {
    if (isError) {
      return StreamingErrorWidget(
        onRetry: onRetryWhenError,
        surface: errorSurface,
      );
    }

    return StreamingMarkdownBody(
      text: text,
      contentKey: AppStreamingMarkdownKey.body,
      stream: stream,
      isStreaming: isStreaming,
      revealText: revealText,
      styleSheet: _defaultStyleSheet(context).merge(styleSheet),
      charsPerTick: charsPerTick,
      tickInterval: tickInterval,
      showStreamingIndicator: showStreamingIndicator,
      streamingIndicator: showStreamingIndicator
          ? _streamingIndicator(context)
          : null,
      tapToSkip: tapToSkip,
      onCompleted: onCompleted,
      selectable: selectable,
      onTapLink: onTapLink,
    );
  }

  /// The dots alone, or paired with [waitingLabel] before any text arrives.
  Widget _streamingIndicator(BuildContext context) {
    final dots = _AnimatedDots(
      color: indicatorColor ?? context.appColors.text.base.white,
    );
    final label = waitingLabel;
    if (label == null || (text != null && text!.isNotEmpty)) {
      return dots;
    }
    final labelStyle = context.textTheme.body.text4Intrinsic.copyWith(
      color: indicatorColor ?? context.appColors.text.base.whiteSecondary,
    );
    return Text.rich(
      key: AppStreamingMarkdownKey.waitingLabel,
      TextSpan(
        style: labelStyle,
        children: [
          TextSpan(text: label),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: dots,
          ),
        ],
      ),
    );
  }

  /// The app's answer styling: serif body copy on the parchment surface.
  MarkdownStyleSheet _defaultStyleSheet(BuildContext context) {
    final answerStyle = context.textTheme.body.text4.copyWith(
      color: context.appColors.text.onPrimary,
      height: 1.4,
    );

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: answerStyle,
      pPadding: EdgeInsets.zero,
      blockquote: answerStyle.copyWith(fontStyle: FontStyle.italic),
      blockquotePadding: EdgeInsets.only(left: 12.w),
      blockSpacing: 4.h,
      tableHead: answerStyle.copyWith(fontWeight: FontWeight.w600),
      tableBody: answerStyle,
    );
  }
}

/// Animated trailing dots shown while the answer is streaming.
class _AnimatedDots extends StatefulWidget {
  const _AnimatedDots({required this.color});

  final Color color;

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
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      key: AppStreamingMarkdownKey.caret,
      animation: _controller,
      builder: (context, child) {
        return Padding(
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
        );
      },
    );
  }

  double _opacityFor(int index) {
    const dotCount = 3;

    final shifted = (_controller.value - (index / dotCount)) % 1.0;

    final wave = 1 - ((shifted - 0.5).abs() * 2);

    return 0.25 + (wave.clamp(0.0, 1.0) * 0.75);
  }
}
