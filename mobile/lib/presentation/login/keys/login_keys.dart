import 'package:flutter/material.dart';

abstract final class LoginKey {
  static const welcomeTitle = ValueKey<String>('login.welcomeTitle');

  /// Debug-only entry to the design-system gallery.
  static const componentAuditButton = ValueKey<String>(
    'login.componentAuditButton',
  );
}
