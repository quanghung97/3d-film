import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/markdown/markdown_text.dart';

void main() {
  test('ordinary paragraphs and line breaks are not formatted Markdown', () {
    for (final source in [
      '',
      'Plain prose.',
      'First\nsecond\n\nthird',
      r'Keep file_name and $5.',
    ]) {
      expect(source.hasMarkdownFormatting, isFalse, reason: source);
    }
  });

  test(
    'detects supported inline and block formatting using the renderer dialect',
    () {
      for (final source in [
        '**Bold**',
        '*Italic*',
        '# Heading',
        '> Quote',
        '- One\n- Two',
        '1. One',
        '`code`',
        '```text\ncode\n```',
        '[link](https://example.com)',
        '~~strike~~',
        '<u>underline</u>',
        '| A | B |\n| --- | --- |\n| C | D |',
        r'\(x+y\)',
        '---',
        '[1]',
      ]) {
        expect(source.hasMarkdownFormatting, isTrue, reason: source);
      }
    },
  );
}
