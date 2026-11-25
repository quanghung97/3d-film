import 'package:flutter/material.dart';
import 'package:astara/common/widgets/app_segmented_tabs.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'transit_detail_reading.dart';

/// Lets the reader switch between the editorial angles for a transit.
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
  late String _selectedTopicId;

  @override
  void initState() {
    super.initState();
    _selectedTopicId = _topicFor(
      widget.event.topics,
      widget.initialTopicId,
    ).topicId;
  }

  @override
  void didUpdateWidget(covariant TransitDetailTopics oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.event.topics.any(
      (topic) => topic.topicId == _selectedTopicId,
    )) {
      _selectedTopicId = _topicFor(
        widget.event.topics,
        widget.initialTopicId,
      ).topicId;
    }
  }

  TransitEventTopic _topicFor(List<TransitEventTopic> topics, String? topicId) {
    for (final topic in topics) {
      if (topic.topicId == topicId) return topic;
    }
    return topics.first;
  }

  @override
  Widget build(BuildContext context) {
    final topics = widget.event.topics;
    final selectedIndex = topics.indexWhere(
      (topic) => topic.topicId == _selectedTopicId,
    );
    final selectedTopic = topics[selectedIndex];

    return TransitDetailReading(
      event: widget.event,
      topic: selectedTopic,
      tabs: AppSegmentedTabs(
        key: HomeKey.transitOrbitDetailTopicTabs,
        maxItemsPerRow: 3,
        items: [
          for (final topic in topics)
            AppSegmentedTabItem(
              label: topic.label,
              itemKey: HomeKey.transitOrbitDetailTopicTab(topic.topicId),
              labelKey: HomeKey.transitOrbitDetailTopicTabLabel(topic.topicId),
              labelViewportKey: HomeKey.transitOrbitDetailTopicTabViewport(
                topic.topicId,
              ),
              animateOverflow: true,
              isExpanded: true,
            ),
        ],
        selectedIndex: selectedIndex,
        onChanged: (index) =>
            setState(() => _selectedTopicId = topics[index].topicId),
      ),
      onAsk: widget.onAsk,
      onAskAboutSelection: widget.onAskAboutSelection,
    );
  }
}
