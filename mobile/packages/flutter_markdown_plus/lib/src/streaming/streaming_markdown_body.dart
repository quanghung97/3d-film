// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';

import '../style_sheet.dart';
import '../widget.dart';
import 'markdown_stream_controller.dart';
import 'partial_markdown.dart';

/// Renders markdown that arrives progressively, revealed like a typewriter.
///
/// Feed it either a [text] that grows between builds — the natural shape for a
/// BLoC accumulating an answer — or a [stream] of delta chunks straight from
/// the transport. Either way the reveal is paced by a ticker rather than by
/// packet arrival, so the text flows evenly on a stuttering connection.
///
/// Markdown that is still half-written is sanitized before rendering, so a
/// `**` waiting for its closer never flashes on screen as literal text.
///
/// See also:
///
///  * [MarkdownBody], for markdown that is fully available up front.
///  * [MarkdownStreamController], which owns the pacing and can be driven
///    directly when a caller needs to share one reveal across widgets.
class StreamingMarkdownBody extends StatefulWidget {
  /// Creates a streaming markdown body.
  ///
  /// Exactly one of [text] or [stream] should be supplied.
  const StreamingMarkdownBody({
    super.key,
    this.text,
    this.stream,
    this.isStreaming = false,
    this.styleSheet,
    this.charsPerTick = 2,
    this.tickInterval = const Duration(milliseconds: 16),
    this.showStreamingIndicator = false,
    this.streamingIndicator,
    this.contentKey,
    this.revealText = true,
    this.tapToSkip = false,
    this.onCompleted,
    this.selectable = false,
    this.onTapLink,
  }) : assert(text == null || stream == null, 'Supply either text or stream, not both');

  /// Key identifying the caret, for tests and for callers that style it.
  static const ValueKey<String> caretKey = ValueKey<String>('streamingMarkdownBody.caret');

  /// The full text received so far.
  ///
  /// Growing this between builds queues the new tail; replacing it with
  /// unrelated text starts a new message.
  final String? text;

  /// A stream of delta chunks, each appended to the buffer as it arrives.
  final Stream<String>? stream;

  /// Whether a full-text source can still append content.
  ///
  /// This is used only with [text]. A stream remains active until it closes.
  /// Keep it true after the current buffer is revealed to retain the caret and
  /// defer [onCompleted] until the BLoC reports that the response has ended.
  final bool isStreaming;

  /// Whether [text] is revealed one tick at a time.
  ///
  /// Pass false for an answer that is already finished — whether it was
  /// complete at mount or just ended — so it appears whole instead of being
  /// retyped. Set it back to true only while an answer is actively generating.
  final bool revealText;

  /// Styles applied to the rendered markdown.
  final MarkdownStyleSheet? styleSheet;

  /// Characters revealed per tick at the base cadence.
  final int charsPerTick;

  /// Delay between two reveals.
  final Duration tickInterval;

  /// Whether to show a caret at the end of the revealed text while streaming.
  final bool showStreamingIndicator;

  /// The caret widget. Defaults to a thin bar matching the paragraph style.
  final Widget? streamingIndicator;

  /// Key attached to the rendered markdown body.
  ///
  /// Lets a consuming feature identify the markdown content without depending
  /// on package-private implementation widgets.
  final Key? contentKey;

  /// Whether tapping reveals the remaining text immediately.
  final bool tapToSkip;

  /// Called once each time the message finishes revealing.
  final VoidCallback? onCompleted;

  /// Whether the revealed text is selectable.
  final bool selectable;

  /// Called when the reader taps a link.
  final MarkdownTapLinkCallback? onTapLink;

  @override
  State<StreamingMarkdownBody> createState() => _StreamingMarkdownBodyState();
}

class _StreamingMarkdownBodyState extends State<StreamingMarkdownBody> with SingleTickerProviderStateMixin {
  late MarkdownStreamController _controller;

  /// A chunk stream remains active after its latest chunk is fully revealed;
  /// only `onDone` means that the response itself has finished.
  bool _streamIsOpen = false;

  /// Identifies the current stream binding. A cancelled subscription may invoke
  /// its callback later, so stale completion notifications must not close the
  /// replacement stream's lifecycle.
  int _streamGeneration = 0;

  /// Guards [StreamingMarkdownBody.onCompleted] so it reports the end of a
  /// message rather than firing on every idle frame.
  bool _notifiedComplete = false;

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _bindSource();
  }

  @override
  void didUpdateWidget(StreamingMarkdownBody oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.charsPerTick != oldWidget.charsPerTick || widget.tickInterval != oldWidget.tickInterval) {
      _controller.updatePacing(
        charsPerTick: widget.charsPerTick,
        tickInterval: widget.tickInterval,
      );
    }

    if (widget.stream != oldWidget.stream) {
      _notifiedComplete = false;
      _streamIsOpen = false;
      _streamGeneration++;
      _controller.reset();
      _bindSource();
      return;
    }

    if (widget.text != oldWidget.text) {
      _notifiedComplete = false;
      if (widget.text == null) {
        _controller.reset();
      } else {
        _controller.setText(widget.text!);
        // Text handed to a message that is no longer revealing is a finished
        // answer — often the server's canonical copy replacing the deltas.
        // Typing it out again would replay an answer the reader already saw.
        if (!widget.revealText) {
          _controller.skipToEnd();
        }
      }
    }

    if (widget.isStreaming != oldWidget.isStreaming) {
      _notifyIfComplete();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onReveal)
      ..dispose();
    super.dispose();
  }

  MarkdownStreamController _createController() => MarkdownStreamController(
        vsync: this,
        charsPerTick: widget.charsPerTick,
        tickInterval: widget.tickInterval,
      )..addListener(_onReveal);

  /// Points the controller at whichever source this widget was given.
  void _bindSource() {
    final Stream<String>? stream = widget.stream;
    if (stream != null) {
      _streamIsOpen = true;
      final int generation = ++_streamGeneration;
      _controller.attach(
        stream,
        onDone: () {
          if (!mounted || generation != _streamGeneration) {
            return;
          }
          _streamIsOpen = false;
          _notifyIfComplete();
          setState(() {});
        },
      );
      return;
    }

    _streamIsOpen = false;

    final String? text = widget.text;
    if (text == null) {
      return;
    }
    _controller.setText(text);

    // Text already present at mount is history, not a live answer, so a caller
    // that reopens a finished message can show it whole instead of retyping it.
    if (!widget.revealText) {
      _controller.skipToEnd();
    }
  }

  void _onReveal() {
    if (!mounted) {
      return;
    }
    _notifyIfComplete();
    setState(() {});
  }

  /// Notifies only after both the reveal and its selected data source finish.
  void _notifyIfComplete() {
    if (!_controller.isComplete || _sourceIsStreaming) {
      _notifiedComplete = false;
      return;
    }
    if (_notifiedComplete) {
      return;
    }
    _notifiedComplete = true;
    widget.onCompleted?.call();
  }

  bool get _sourceIsStreaming => widget.stream != null ? _streamIsOpen : widget.isStreaming;

  @override
  Widget build(BuildContext context) {
    final String visible = _controller.visibleText;
    final bool streaming = !_controller.isComplete || _sourceIsStreaming;
    final bool showIndicator = widget.showStreamingIndicator && streaming;

    final String renderedText = _sourceIsStreaming ? sanitizePartialMarkdown(visible) : visible;

    // Chưa có text: chỉ hiển thị animated dots.
    if (showIndicator && renderedText.isEmpty) {
      return _wrapTapToSkip(
        widget.streamingIndicator ??
            _DefaultStreamingIndicator(
              style: widget.styleSheet?.p,
            ),
      );
    }

    Widget body = MarkdownBody(
      key: widget.contentKey,
      data: renderedText,
      styleSheet: widget.styleSheet,
      selectable: widget.selectable,
      onTapLink: widget.onTapLink,
    );

    // Có text: indicator nằm ở trailing edge của rendered markdown.
    if (showIndicator) {
      const indicatorWidth = 20.0;

      body = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              end: indicatorWidth,
            ),
            child: body,
          ),
          PositionedDirectional(
            end: 0,
            bottom: 4,
            child: widget.streamingIndicator ??
                _DefaultStreamingIndicator(
                  style: widget.styleSheet?.p,
                ),
          ),
        ],
      );
    }

    return _wrapTapToSkip(body);
  }

  Widget _wrapTapToSkip(Widget child) {
    if (!widget.tapToSkip) {
      return child;
    }

    return GestureDetector(
      onTap: _controller.skipToEnd,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}

/// A thin bar sized to the paragraph text, marking where the next word lands.
class _DefaultStreamingIndicator extends StatelessWidget {
  const _DefaultStreamingIndicator({this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final TextStyle resolved = style ?? DefaultTextStyle.of(context).style;
    final double height = resolved.fontSize ?? 14;

    return Container(
      key: StreamingMarkdownBody.caretKey,
      width: 2,
      height: height,
      margin: const EdgeInsetsDirectional.only(start: 2, bottom: 2),
      color: resolved.color ?? DefaultTextStyle.of(context).style.color,
    );
  }
}
