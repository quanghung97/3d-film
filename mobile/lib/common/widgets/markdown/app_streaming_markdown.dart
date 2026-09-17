import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

export 'package:flutter_markdown_plus/flutter_markdown_plus.dart'
    show MarkdownStyleSheet;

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
    this.showCaret = true,
    this.tapToSkip = true,
    this.onCompleted,
    this.selectable = false,
    this.onTapLink,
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
  final bool showCaret;

  /// Whether tapping reveals the rest of the answer immediately.
  final bool tapToSkip;

  /// Called once each time the answer finishes revealing.
  final VoidCallback? onCompleted;

  /// Whether the revealed answer is selectable.
  final bool selectable;

  /// Called when the reader taps a link.
  final MarkdownTapLinkCallback? onTapLink;

  @override
  Widget build(BuildContext context) {
    return StreamingMarkdownBody(
      text: text,
      contentKey: AppStreamingMarkdownKey.body,
      stream: stream,
      isStreaming: isStreaming,
      revealText: revealText,
      styleSheet: _defaultStyleSheet(context).merge(styleSheet),
      charsPerTick: charsPerTick,
      tickInterval: tickInterval,
      showCaret: showCaret,
      caret: showCaret ? _Caret(color: context.appColors.text.onPrimary) : null,
      tapToSkip: tapToSkip,
      onCompleted: onCompleted,
      selectable: selectable,
      onTapLink: onTapLink,
    );
  }

  /// The app's answer styling: serif body copy on the parchment surface.
  MarkdownStyleSheet _defaultStyleSheet(BuildContext context) {
    final answerStyle = context.textTheme.body.text4.copyWith(
      color: context.appColors.text.onPrimary,
      height: 1.3,
    );

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: answerStyle,
      pPadding: EdgeInsets.zero,
      blockquote: answerStyle.copyWith(fontStyle: FontStyle.italic),
      blockquotePadding: EdgeInsets.only(left: 12.w),
      blockSpacing: 4.h,
    );
  }
}

/// The blinking bar marking where the next word will land.
class _Caret extends StatefulWidget {
  const _Caret({required this.color});

  final Color color;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      key: AppStreamingMarkdownKey.caret,
      opacity: _blink.drive(
        TweenSequence<double>(<TweenSequenceItem<double>>[
          TweenSequenceItem(tween: ConstantTween<double>(1), weight: 1),
          TweenSequenceItem(tween: ConstantTween<double>(0), weight: 1),
        ]),
      ),
      child: Container(
        width: 2.w,
        height: 14.h,
        margin: EdgeInsetsDirectional.only(start: 2.w, bottom: 2.h),
        color: widget.color,
      ),
    );
  }
}
