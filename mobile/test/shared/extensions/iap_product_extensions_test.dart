import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/shared/extensions/iap_product_extensions.dart';

IapProduct product(
  StoreProductId id,
  double price, [
  String currency = 'USD',
]) => IapProduct(
  productId: id,
  title: id.wireValue,
  priceDisplay: 'Store price',
  rawPrice: price,
  currencyCode: currency,
);

void main() {
  test('calculates savings in minor units from current Store prices', () {
    expect(
      [
        product(StoreProductId.monthly, 7.99),
        product(StoreProductId.annual, 79.99),
      ].annualSavingsDisplay('en_US'),
      r'$15.89',
    );
    expect(
      [
        product(StoreProductId.monthly, 9.99),
        product(StoreProductId.annual, 99.99),
      ].annualSavingsDisplay('en_US'),
      r'$19.89',
    );
  });

  test('does not advertise missing, invalid, or nonpositive savings', () {
    final cases = <List<IapProduct>>[
      [],
      [product(StoreProductId.monthly, 7.99)],
      [
        product(StoreProductId.monthly, 7.99),
        product(StoreProductId.annual, 79.99, 'EUR'),
      ],
      [
        product(StoreProductId.monthly, 0),
        product(StoreProductId.annual, 79.99),
      ],
      [
        product(StoreProductId.monthly, double.nan),
        product(StoreProductId.annual, 79.99),
      ],
      [
        product(StoreProductId.monthly, 7.99),
        product(StoreProductId.annual, double.infinity),
      ],
      [product(StoreProductId.monthly, 5), product(StoreProductId.annual, 60)],
      [product(StoreProductId.monthly, 5), product(StoreProductId.annual, 70)],
      [
        product(StoreProductId.monthly, 7.99, ''),
        product(StoreProductId.annual, 79.99, ''),
      ],
    ];
    for (final products in cases) {
      expect(products.annualSavingsDisplay('en_US'), isNull);
    }
  });

  test('uses currency precision and locale formatting', () {
    expect(
      [
        product(StoreProductId.monthly, 1000, 'JPY'),
        product(StoreProductId.annual, 10000, 'JPY'),
      ].annualSavingsDisplay('en_US'),
      '¥2,000',
    );
    expect(
      [
        product(StoreProductId.monthly, 7.99),
        product(StoreProductId.annual, 79.99),
      ].annualSavingsDisplay('vi_VN'),
      contains('15,89'),
    );
  });
}
