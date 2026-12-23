import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/analytics_param.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/analytics/analytics_value.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';

/// One logged analytics call, captured as the wire values Firebase would see.
class LoggedEvent {
  const LoggedEvent(this.name, this.parameters);

  final String name;
  final Map<String, Object>? parameters;

  @override
  String toString() => 'LoggedEvent($name, $parameters)';
}

/// One recorded user-property write. A null [value] is a clear.
class LoggedUserProperty {
  const LoggedUserProperty(this.name, this.value);

  final String name;
  final Object? value;

  @override
  String toString() => 'LoggedUserProperty($name, $value)';
}

/// One recorded revenue event.
class LoggedPurchase {
  const LoggedPurchase({
    required this.productId,
    required this.plan,
    required this.value,
    required this.currency,
  });

  final String productId;
  final String plan;
  final double value;
  final String currency;

  @override
  String toString() => 'LoggedPurchase($productId, $plan, $value, $currency)';
}

/// Records what was logged so specs can assert on event names, parameters and
/// user properties without a real Firebase SDK.
class FakeAnalyticsService implements IAnalyticsService {
  final events = <LoggedEvent>[];
  final userProperties = <LoggedUserProperty>[];
  final purchases = <LoggedPurchase>[];
  final appStoreTransactions = <String>[];
  final screens = <AnalyticsScreen>[];

  int tutorialMarkers = 0;
  final checkoutProducts = <StoreProductId>[];

  @override
  Future<void> markTutorialPending() async {
    tutorialMarkers++;
  }

  @override
  Future<void> logCheckoutInitiated(StoreProductId productId) async {
    checkoutProducts.add(productId);
  }

  @override
  Future<void> logScreenView(AnalyticsScreen screen) async {
    screens.add(screen);
  }

  /// Names in the order they were logged — the usual assertion.
  List<String> get names => events.map((e) => e.name).toList();

  /// Parameters of the first [event], or null when it never fired.
  Map<String, Object>? parametersOf(AnalyticsEvent event) {
    for (final logged in events) {
      if (logged.name == event.wireName) return logged.parameters;
    }
    return null;
  }

  /// Whether [event] was logged at least once.
  bool logged(AnalyticsEvent event) => names.contains(event.wireName);

  /// The last value written for [property], or null when it was never written.
  Object? propertyOf(AnalyticsUserProperty property) {
    for (final logged in userProperties.reversed) {
      if (logged.name == property.wireName) return logged.value;
    }
    return null;
  }

  @override
  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<AnalyticsParam, AnalyticsValue>? parameters,
    VerifiedPurchaseEnvironment? purchaseEnvironment,
  }) async {
    final wireParameters = parameters?.map(
      (param, value) => MapEntry(param.wireName, value.wireValue),
    );
    // Firebase rejects anything that is not a String or a num, and does it
    // with a runtime assertion the real service swallows — so a bad parameter
    // type ships silently and the event is simply never recorded. Reproduce
    // that constraint here, where it fails loudly instead. AnalyticsValue
    // makes it unreachable from Dart; this guards the encoding itself.
    wireParameters?.forEach((key, value) {
      if (value is! String && value is! num) {
        throw ArgumentError.value(
          value,
          key,
          'analytics parameters must be String or num (Firebase constraint)',
        );
      }
    });
    events.add(LoggedEvent(event.wireName, wireParameters));
  }

  @override
  Future<void> logPurchase({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
    required String plan,
    required double value,
    required String currency,
  }) async {
    purchases.add(
      LoggedPurchase(
        productId: productId,
        plan: plan,
        value: value,
        currency: currency,
      ),
    );
  }

  @override
  Future<void> logAppStoreTransaction(
    String transactionId, {
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
  }) async {
    appStoreTransactions.add(transactionId);
  }

  @override
  Future<void> setUserProperty(
    AnalyticsUserProperty property,
    AnalyticsValue? value,
  ) async {
    userProperties.add(LoggedUserProperty(property.wireName, value?.wireValue));
  }
}
