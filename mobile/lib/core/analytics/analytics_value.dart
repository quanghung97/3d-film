import 'package:meta/meta.dart';

/// A single analytics parameter value, already encoded for the wire.
///
/// Firebase accepts only `String` and `num` parameters and enforces it with a
/// runtime assertion: passing a `bool` throws *inside* `logEvent`, and because
/// analytics failures are deliberately swallowed the event is then never
/// recorded at all — silently, in production.
///
/// So a parameter map is `Map<AnalyticsParam, AnalyticsValue>`, and the only
/// way to produce an [AnalyticsValue] is one of these constructors. A `bool`,
/// `DateTime`, enum, or entity cannot be placed in the map: it is a compile
/// error, not a lost event. [AnalyticsValue.flag] is how a boolean fact is
/// expressed, and it encodes to a string before it can reach the SDK.
@immutable
final class AnalyticsValue {
  const AnalyticsValue._(this.wireValue);

  /// Free text or an opaque identifier.
  const AnalyticsValue.text(String value) : this._(value);

  /// A count, duration, or other numeric measure.
  const AnalyticsValue.count(num value) : this._(value);

  /// A boolean fact, encoded as `'true'`/`'false'` — never as a `bool`.
  const AnalyticsValue.flag({required bool value})
    : this._(value ? 'true' : 'false');

  /// The `String` or `num` handed to the analytics SDK.
  final Object wireValue;

  @override
  bool operator ==(Object other) =>
      other is AnalyticsValue && other.wireValue == wireValue;

  @override
  int get hashCode => wireValue.hashCode;

  @override
  String toString() => 'AnalyticsValue($wireValue)';
}
