import 'package:lifelight_markdown/plusparse/plusparse.dart';

/// Uses the renderer's dialect without mistaking plain prose for formatting.
extension MarkdownText on String {
  bool get hasMarkdownFormatting {
    bool formatted(MdNode node) => switch (node) {
      MdParagraph(:final children) => children.any(formatted),
      MdText() || MdLineBreak() => false,
      _ => true,
    };
    return Plusparse.parse(this).children.any(formatted);
  }
}
