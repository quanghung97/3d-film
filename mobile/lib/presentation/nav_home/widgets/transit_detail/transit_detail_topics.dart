import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'transit_detail_reading.dart';

/// Shows a horizontally scrollable row of selectable topic tabs.
class TransitDetailTopics extends StatefulWidget {
  const TransitDetailTopics({
    required this.event,
    required this.onAsk,
    required this.onAskAboutSelection,
    this.initialTopicId,
    super.key,
  });

  final TransitEvent event;
  final String? initialTopicId;
  final ValueChanged<String>? onAsk;
  final ValueChanged<String>? onAskAboutSelection;

  @override
  State<TransitDetailTopics> createState() => _TransitDetailTopicsState();
}

class _TransitDetailTopicsState extends State<TransitDetailTopics> {
  static const _visibleTopicCount = 2.3;
  static const _maxTopicLabelLines = 2;
  // Preserve a usable logical-pixel minimum for each tappable topic.
  static const _minimumTopicHitTarget = 48.0;

  late String _selectedTopicId;
  late final ScrollController _topicScrollController;
  bool _needsInitialTopicPosition = true;
  int _initialPositionGeneration = 0;

  @override
  void initState() {
    super.initState();
    _selectedTopicId = _topicFor(
      widget.event.topics,
      widget.initialTopicId,
    ).topicId;
    _topicScrollController = ScrollController();
  }

  @override
  void didUpdateWidget(covariant TransitDetailTopics oldWidget) {
    super.didUpdateWidget(oldWidget);
    final eventChanged = oldWidget.event.id != widget.event.id;
    final initialTopicChanged =
        oldWidget.initialTopicId != widget.initialTopicId;
    final topicsChanged = !listEquals(
      oldWidget.event.topics,
      widget.event.topics,
    );
    final selectedTopicMissing = !widget.event.topics.any(
      (topic) => topic.topicId == _selectedTopicId,
    );
    if (eventChanged || initialTopicChanged || selectedTopicMissing) {
      _selectedTopicId = _topicFor(
        widget.event.topics,
        widget.initialTopicId,
      ).topicId;
    }
    _needsInitialTopicPosition =
        eventChanged ||
        initialTopicChanged ||
        topicsChanged ||
        selectedTopicMissing;
    if (_needsInitialTopicPosition) _initialPositionGeneration++;
  }

  TransitEventTopic _topicFor(List<TransitEventTopic> topics, String? topicId) {
    for (final topic in topics) {
      if (topic.topicId == topicId) return topic;
    }
    return topics.first;
  }

  int get _selectedTopicIndex => widget.event.topics.indexWhere(
    (topic) => topic.topicId == _selectedTopicId,
  );

  void _selectTopic(String topicId) {
    if (_selectedTopicId == topicId) return;
    setState(() => _selectedTopicId = topicId);
  }

  double _measureTopicHeight(
    BuildContext context,
    double labelWidth,
    TextStyle labelStyle,
  ) {
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    var tallestLabel = 0.0;

    for (final topic in widget.event.topics) {
      final painter = TextPainter(
        text: TextSpan(text: topic.label, style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
        locale: locale,
        maxLines: _maxTopicLabelLines,
        ellipsis: '…',
      )..layout(maxWidth: labelWidth);
      if (painter.height > tallestLabel) tallestLabel = painter.height;
      painter.dispose();
    }

    final contentHeight = tallestLabel + context.h(12);
    return contentHeight < _minimumTopicHitTarget
        ? _minimumTopicHitTarget
        : contentHeight;
  }

  void _positionInitialTopic(
    double viewportWidth,
    double topicWidth,
    double topicSpacing,
  ) {
    if (!_needsInitialTopicPosition) return;
    final generation = ++_initialPositionGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_topicScrollController.hasClients ||
          generation != _initialPositionGeneration) {
        return;
      }
      final position = _topicScrollController.position;
      final selectedStart = _selectedTopicIndex * (topicWidth + topicSpacing);
      final targetOffset = selectedStart - (viewportWidth - topicWidth) / 2;
      _topicScrollController.jumpTo(
        targetOffset.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
      _needsInitialTopicPosition = false;
    });
  }

  @override
  void dispose() {
    _topicScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topics = widget.event.topics;
    final selectedIndex = _selectedTopicIndex;
    final selectedTopic = topics[selectedIndex];
    final colors = context.appColors;
    final labelStyle = context.textTheme.body.text4Intrinsic.semibold.copyWith(
      color: colors.text.base.white,
    );
    return TransitDetailReading(
      event: widget.event,
      topic: selectedTopic,
      contentPadding: EdgeInsets.symmetric(horizontal: 24.r),
      tabs: LayoutBuilder(
        builder: (context, constraints) {
          final viewportWidth = constraints.maxWidth;
          final topicSpacing = context.w(8);
          final topicWidth =
              (viewportWidth - 2 * topicSpacing) / _visibleTopicCount;
          final labelHorizontalInset = context.r(8);
          final topicHeight = _measureTopicHeight(
            context,
            topicWidth - labelHorizontalInset * 2,
            labelStyle,
          );
          _positionInitialTopic(viewportWidth, topicWidth, topicSpacing);
          return SingleChildScrollView(
            key: HomeKey.transitOrbitDetailTopicTabs,
            controller: _topicScrollController,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (index, topic) in topics.indexed) ...[
                  if (index > 0) SizedBox(width: topicSpacing),
                  SizedBox(
                    width: topicWidth,
                    height: topicHeight,
                    child: Opacity(
                      opacity: topic.topicId == _selectedTopicId ? 1 : 0.62,
                      child: Semantics(
                        key: HomeKey.transitOrbitDetailTopicTab(topic.topicId),
                        label: topic.label,
                        button: true,
                        selected: topic.topicId == _selectedTopicId,
                        onTap: () => _selectTopic(topic.topicId),
                        child: ExcludeSemantics(
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.xxs),
                            child: InkWell(
                              onTap: () => _selectTopic(topic.topicId),
                              borderRadius: BorderRadius.circular(
                                AppRadius.xxs,
                              ),
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xxs,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (topic.topicId == _selectedTopicId)
                                      Positioned.fill(
                                        child: Assets
                                            .images
                                            .imageJournalButtonOrnateBg
                                            .image(
                                              fit: BoxFit.fill,
                                              color: Colors.black.withValues(
                                                alpha: 0.35,
                                              ),
                                              colorBlendMode: BlendMode.srcATop,
                                            ),
                                      )
                                    else
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: colors.text.base.white
                                              .withValues(alpha: 0.04),
                                          border: Border.all(
                                            color: colors.text.base.white
                                                .withValues(alpha: 0.22),
                                            width: context.w(1),
                                          ),
                                        ),
                                      ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.r,
                                        vertical: context.h(6),
                                      ),
                                      child: Center(
                                        child: Text(
                                          topic.label,
                                          key:
                                              HomeKey.transitOrbitDetailTopicTabLabel(
                                                topic.topicId,
                                              ),
                                          style: labelStyle,
                                          textAlign: TextAlign.center,
                                          maxLines: _maxTopicLabelLines,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
      onAsk: widget.onAsk,
      onAskAboutSelection: widget.onAskAboutSelection,
    );
  }
}
