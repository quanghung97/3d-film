import 'package:flutter/foundation.dart';

/// Test keys for [AppToast] (`lib/common/widgets/toast/app_toast.dart`).
abstract final class AppToastKey {
  /// The toast card itself — the drag target that dismisses it.
  static const card = ValueKey<String>('common.appToast.card');

  /// The leading status glyph, whose tint carries the toast's type.
  static const icon = ValueKey<String>('common.appToast.icon');

  /// The bold serif heading above the message.
  static const title = ValueKey<String>('common.appToast.title');

  /// The message body. Callers may override it via `AppToast.messageKey`.
  static const message = ValueKey<String>('common.appToast.message');
}
