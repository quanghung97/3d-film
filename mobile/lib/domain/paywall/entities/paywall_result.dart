import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

/// Identifies the workflow that opened the paywall.
enum PaywallTrigger { ordinary, onboarding }

/// Typed result returned when the paywall route is closed.
final class PaywallResult {
  const PaywallResult({
    required this.trigger,
    required this.verified,
    this.snapshot,
  });

  /// Workflow that initiated the paywall.
  final PaywallTrigger trigger;

  /// True only after the backend returned a Pro snapshot.
  final bool verified;

  /// Backend snapshot associated with a verified result, when available.
  final PaymentStateSnapshotEntity? snapshot;

  /// Creates a successful result carrying the authoritative snapshot.
  const PaywallResult.verified(
    PaywallTrigger trigger,
    PaymentStateSnapshotEntity snapshot,
  ) : this(trigger: trigger, verified: true, snapshot: snapshot);

  /// Creates a cancellation/non-entitling result.
  const PaywallResult.cancelled(PaywallTrigger trigger)
    : this(trigger: trigger, verified: false);
}
