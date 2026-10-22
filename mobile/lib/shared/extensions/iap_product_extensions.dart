import 'package:intl/intl.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

extension IapProductSavings on List<IapProduct> {
  /// Annual savings against twelve monthly renewals in the same Store currency.
  String? annualSavingsDisplay(String locale) {
    final monthly = where(
      (p) => p.productId == StoreProductId.monthly,
    ).firstOrNull;
    final annual = where(
      (p) => p.productId == StoreProductId.annual,
    ).firstOrNull;
    if (monthly == null ||
        annual == null ||
        monthly.currencyCode.isEmpty ||
        monthly.currencyCode != annual.currencyCode ||
        !monthly.rawPrice.isFinite ||
        !annual.rawPrice.isFinite ||
        monthly.rawPrice <= 0 ||
        annual.rawPrice <= 0) {
      return null;
    }
    final formatter = NumberFormat.simpleCurrency(
      locale: locale,
      name: annual.currencyCode,
    );
    final scale = switch (formatter.decimalDigits) {
      0 => 1,
      3 => 1000,
      4 => 10000,
      _ => 100,
    };
    final savings =
        (monthly.rawPrice * scale).round() * 12 -
        (annual.rawPrice * scale).round();
    return savings > 0 ? formatter.format(savings / scale) : null;
  }
}
