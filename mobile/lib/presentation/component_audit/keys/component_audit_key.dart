import 'package:flutter/foundation.dart';

/// Test keys for the component audit gallery
/// (`lib/presentation/component_audit/component_audit_screen.dart`).
abstract final class ComponentAuditKey {
  /// Draggable debug shortcut above the app's routed content.
  static const launcher = ValueKey<String>('componentAudit.launcher');

  /// The scrollable list of component entries on the index screen.
  static const list = ValueKey<String>('componentAudit.list');

  /// Backdrop light/dark toggle, so components can be checked on both grounds.
  static const backdropToggle = ValueKey<String>(
    'componentAudit.backdropToggle',
  );

  /// The detail page's scrollable body.
  static const detailBody = ValueKey<String>('componentAudit.detailBody');

  /// One row in the index list, addressed by the component's stable id.
  static ValueKey<String> entry(String id) =>
      ValueKey<String>('componentAudit.entry.$id');

  /// The heading of one state group inside a detail page.
  static ValueKey<String> stateGroup(String label) =>
      ValueKey<String>('componentAudit.stateGroup.$label');

  /// The preview surface of one state group inside a detail page.
  static ValueKey<String> statePreview(String label) =>
      ValueKey<String>('componentAudit.statePreview.$label');

  /// Action that surfaces a real overlay toast of one type, so its
  /// drag-to-dismiss behaviour can be exercised from the gallery.
  static ValueKey<String> toastTrigger(String type) =>
      ValueKey<String>('componentAudit.toastTrigger.$type');
}
