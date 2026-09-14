import 'package:flutter/foundation.dart';

/// Stable widget keys for [AppBarWrapper].
abstract final class AppBarWrapperKey {
  static const bar = ValueKey<String>('common.appBarWrapper.bar');
  static const backButton = ValueKey<String>('common.appBarWrapper.backButton');
  static const title = ValueKey<String>('common.appBarWrapper.title');
  static const description = ValueKey<String>(
    'common.appBarWrapper.description',
  );
  static const trailing = ValueKey<String>('common.appBarWrapper.trailing');
}
