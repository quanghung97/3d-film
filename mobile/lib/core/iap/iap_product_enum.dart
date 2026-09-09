/// Mock subscription products shown on the Paywall screen.
///
/// TODO(replace-store-ids): these ids are placeholders — replace with the
/// real App Store Connect / Play Console product identifiers once the store
/// listing exists.
enum AppSubscriptionProduct {
  weekly('com.example.app.plan.weekly', r'$4.99'),
  monthly('com.example.app.plan.monthly', r'$14.99'),
  annual('com.example.app.plan.annual', r'$89.99');

  const AppSubscriptionProduct(this.id, this.priceDisplay);

  final String id;
  final String priceDisplay;

  static AppSubscriptionProduct? fromId(String id) {
    for (final product in values) {
      if (product.id == id) return product;
    }
    return null;
  }
}
