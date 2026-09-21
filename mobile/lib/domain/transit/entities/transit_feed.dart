import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';

part 'transit_feed.freezed.dart';

/// Everything one read of the panchanga feed returns.
///
/// Events and aspects arrive in the same payload, so they travel together
/// rather than as two repository calls that would fetch the same fortnight
/// twice. Either collection may legitimately be empty.
@freezed
abstract class TransitFeed with _$TransitFeed {
  const factory TransitFeed({
    /// Gochara events: what each planet just did.
    @Default(<TransitEvent>[]) List<TransitEvent> events,

    /// Drishti aspect cycles active in the window.
    @Default(<TransitAspect>[]) List<TransitAspect> aspects,
  }) = _TransitFeed;
}
