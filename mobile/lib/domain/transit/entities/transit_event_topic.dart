import 'package:freezed_annotation/freezed_annotation.dart';

part 'transit_event_topic.freezed.dart';

/// One editorial angle offered for an upcoming transit.
@freezed
abstract class TransitEventTopic with _$TransitEventTopic {
  const factory TransitEventTopic({
    /// Stable identifier for this topic within the transit card.
    required String topicId,

    /// Short label used to identify the topic in detail navigation.
    required String label,

    /// Editorial heading shown when this topic is selected.
    required String title,

    /// Story written for this topic.
    required String narrative,

    /// Suggested question for starting a conversation about this topic.
    required String chatQuestion,
  }) = _TransitEventTopic;
}
