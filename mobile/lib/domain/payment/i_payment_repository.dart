import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

/// Authoritative backend payment operations for verified Store purchases.
abstract interface class IPaymentRepository {
  /// Verifies one terminal Store proof and returns its authoritative snapshot.
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  });

  /// Restores one terminal Store proof and returns its authoritative snapshot.
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  });

  /// Fetches the current server-authoritative entitlement and display snapshot.
  Future<PaymentStateSnapshotEntity> getEntitlement();
}
