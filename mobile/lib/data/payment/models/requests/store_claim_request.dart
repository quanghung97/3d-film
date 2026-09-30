import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

part 'store_claim_request.g.dart';

/// Request body shared by `POST /payments/verify` and `POST /payments/restore`.
@JsonSerializable(includeIfNull: false)
class StoreClaimRequest {
  const StoreClaimRequest({
    required this.provider,
    required this.receiptData,
    this.productRef,
  });

  /// `provider` is the exact `apple` or `google` Store provider enum.
  final StorePaymentProvider provider;

  /// `productRef` is the approved Apple product ID; omit it for Google because
  /// Play purchase updates omit the base plan and the backend verifies it.
  final StoreProductId? productRef;

  /// `receiptData` is an opaque terminal Store proof sent only to the backend.
  final String receiptData;

  Map<String, dynamic> toJson() => _$StoreClaimRequestToJson(this);
}
