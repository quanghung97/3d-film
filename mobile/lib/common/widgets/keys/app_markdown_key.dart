import 'package:flutter/foundation.dart';

abstract final class AppMarkdownKey {
  static const body = ValueKey<String>('common.appMarkdown.body');
  static const evidence = ValueKey<String>('common.appMarkdown.evidence');
  static const sibling = ValueKey<String>('common.appMarkdown.sibling');
  static const surfaceToggle = ValueKey<String>(
    'common.appMarkdown.surfaceToggle',
  );
}
