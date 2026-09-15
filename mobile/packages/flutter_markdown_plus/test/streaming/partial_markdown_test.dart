import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sanitizePartialMarkdown', () {
    test('leaves complete markdown untouched', () {
      expect(sanitizePartialMarkdown('**bold** and _italic_'), '**bold** and _italic_');
      expect(sanitizePartialMarkdown('plain text'), 'plain text');
      expect(sanitizePartialMarkdown(''), '');
    });

    test('hides an unclosed bold marker', () {
      expect(sanitizePartialMarkdown('Lời khuyên **quan tr'), 'Lời khuyên quan tr');
    });

    test('hides an unclosed italic marker', () {
      expect(sanitizePartialMarkdown('a _partial'), 'a partial');
      expect(sanitizePartialMarkdown('a *partial'), 'a partial');
    });

    test('hides an unclosed inline code marker', () {
      expect(sanitizePartialMarkdown('run `flutter te'), 'run flutter te');
    });

    test('keeps the closed pair when a later marker opens', () {
      expect(sanitizePartialMarkdown('**done** then **par'), '**done** then par');
    });

    test('does not treat a list bullet as an emphasis marker', () {
      expect(sanitizePartialMarkdown('* item one'), '* item one');
      expect(sanitizePartialMarkdown('- item one'), '- item one');
    });

    test('does not treat a heading hash as an unclosed marker', () {
      expect(sanitizePartialMarkdown('# Heading'), '# Heading');
    });

    test('closes an unterminated fenced code block so it renders as code', () {
      expect(sanitizePartialMarkdown('```dart\nvoid main() {'), '```dart\nvoid main() {\n```');
    });

    test('leaves a terminated fenced code block untouched', () {
      const complete = '```dart\nvoid main() {}\n```';
      expect(sanitizePartialMarkdown(complete), complete);
    });

    test('does not sanitize emphasis inside a fenced code block', () {
      const code = '```\na ** b\n```';
      expect(sanitizePartialMarkdown(code), code);
    });

    test('hides a half-written link', () {
      expect(sanitizePartialMarkdown('see [the do'), 'see ');
      expect(sanitizePartialMarkdown('see [docs](http'), 'see ');
    });

    test('keeps a complete link', () {
      expect(sanitizePartialMarkdown('see [docs](https://a.b)'), 'see [docs](https://a.b)');
    });

    test('hides a lone trailing backslash escape', () {
      expect(sanitizePartialMarkdown(r'literal \'), 'literal ');
    });

    test('does not mistake an escaped marker for an opener', () {
      expect(sanitizePartialMarkdown(r'2 \* 3 = 6'), r'2 \* 3 = 6');
    });
  });
}
