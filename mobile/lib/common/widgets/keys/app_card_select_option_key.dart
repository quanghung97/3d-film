import 'package:flutter/foundation.dart';

/// Test keys for [AppCardSelectOption]
/// (`lib/common/widgets/app_card_select_option.dart`).
abstract final class AppCardSelectOptionKey {
  /// The tappable option row.
  static const option = ValueKey<String>('common.appCardSelectOption.option');

  /// The option's label.
  static const label = ValueKey<String>('common.appCardSelectOption.label');

  /// The circular selection indicator.
  static const indicator = ValueKey<String>(
    'common.appCardSelectOption.indicator',
  );

  /// The optional trailing glyph.
  static const trailingIcon = ValueKey<String>(
    'common.appCardSelectOption.trailingIcon',
  );
}
