import 'package:flutter/foundation.dart';

/// Test keys for the welcome feature (`lib/presentation/welcome/`).
abstract final class WelcomeKey {
  /// Primary call to action, continuing into onboarding.
  static const getStartedButton = ValueKey<String>('welcome.getStartedButton');

  /// Debug-only entry to the design-system gallery.
  static const componentAuditButton = ValueKey<String>(
    'welcome.componentAuditButton',
  );
}
