import 'package:flutter/foundation.dart';

/// Stable widget keys for [AppAskPriestButton].
abstract final class AppAskPriestButtonKey {
  static const action = ValueKey<String>('common.askPriestButton.action');
  static const art = ValueKey<String>('common.askPriestButton.art');
  static const title = ValueKey<String>('common.askPriestButton.title');
  static const description = ValueKey<String>(
    'common.askPriestButton.description',
  );
  static const captureBoundary = ValueKey<String>(
    'common.askPriestButton.captureBoundary',
  );
}
