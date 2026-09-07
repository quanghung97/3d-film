/// Mock subscription products shown on the Paywall screen.
///
/// TODO(replace-store-ids): these ids are placeholders — replace with the
/// real App Store Connect / Play Console product identifiers once the store
/// listing exists.
enum AppSubscriptionProduct {
  weekly('com.example.app.plan.weekly', 'Weekly', r'$4.99'),
  monthly('com.example.app.plan.monthly', 'Monthly', r'$14.99'),
  annual('com.example.app.plan.annual', 'Annual', r'$89.99');

  const AppSubscriptionProduct(this.id, this.title, this.priceDisplay);

  final String id;
  final String title;
  final String priceDisplay;
}
