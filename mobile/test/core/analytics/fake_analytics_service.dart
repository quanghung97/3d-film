import 'package:lifelight/core/analytics/i_analytics_service.dart';

/// One logged analytics call.
class LoggedEvent {
  const LoggedEvent(this.name, this.parameters);

  final String name;
  final Map<String, Object>? parameters;

  @override
  String toString() => 'LoggedEvent($name, $parameters)';
}

/// Records what was logged so specs can assert on event names and parameters
/// without a real Firebase SDK.
class FakeAnalyticsService implements IAnalyticsService {
  final events = <LoggedEvent>[];

  /// Names in the order they were logged — the usual assertion.
  List<String> get names => events.map((e) => e.name).toList();

  /// Parameters of the first [name] event, or null when it never fired.
  Map<String, Object>? parametersOf(String name) {
    for (final event in events) {
      if (event.name == name) return event.parameters;
    }
    return null;
  }

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    events.add(LoggedEvent(name, parameters));
  }
}
