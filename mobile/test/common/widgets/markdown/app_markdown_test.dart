import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
// Inspect the local renderer's actual math options without adding an app dependency.
// ignore: depend_on_referenced_packages
import 'package:flutter_math_fork/flutter_math.dart';
// Drive every stock renderer syntax class without duplicating its palette.
// ignore: depend_on_referenced_packages
import 'package:highlight/highlight.dart' show Mode, highlight;
import 'package:lifelight/common/widgets/keys/app_markdown_key.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/common/widgets/markdown/app_reading_markdown_style.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight_markdown/custom_widgets/bidi_rich_text.dart';
import 'package:lifelight_markdown/custom_widgets/code_field.dart';
import 'package:lifelight_markdown/custom_widgets/custom_error_image.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

import '../../../support/markdown_contrast.dart';
import '../../../support/markdown_table_expectations.dart';
import '../../../visual/ui_evidence_capture.dart';

const _dark = Color(0xFF111118);
const _paper = Color(0xFFEBDECC);
const _matrix = r'''
Prosetoken **Strongtoken _Nestedtoken_** *Emtoken* ~~Striketoken~~ <u>Underlinetoken</u>

# H1token
## H2token
### H3token
#### H4token
##### H5token
###### H6token

[Linktoken **Boldlinktoken** `Linkedcode`](https://example.com) https://example.org

> Quotetoken **Quotestrongtoken**
>
> > Nestedquotetoken

- Bullettoken
  - Nestedlisttoken
1. Orderedtoken

[x] Checkedtoken
[ ] Uncheckedtoken
(x) Selectedtoken
( ) Unselectedtoken

| Headtoken | Alignheadtoken |
| :--- | ---: |
| Celltoken [Celllinktoken](https://example.com) | **Cellstrongtoken** |
| Stripetoken | `Cellcodetoken` |

Inline `Inlinecodetoken` and citation [1].

Native \(x+2\) and

\[y=3\]

---

```dart
// Commenttoken
class Example {
  final String value = "Stringtoken";
  bool run(int x) => x > 7 && true;
}
```

```unknown-language
Fallbacktoken
```

```
Plaincodetoken
```

```python
Partialcodetoken = 7
''';
const _tokens = [
  'Prosetoken',
  'Strongtoken',
  'Nestedtoken',
  'Emtoken',
  'Striketoken',
  'Underlinetoken',
  'H1token',
  'H2token',
  'H3token',
  'H4token',
  'H5token',
  'H6token',
  'Linktoken',
  'Boldlinktoken',
  'Linkedcode',
  'https://example.org',
  'Quotetoken',
  'Quotestrongtoken',
  'Nestedquotetoken',
  'Bullettoken',
  'Nestedlisttoken',
  'Orderedtoken',
  'Checkedtoken',
  'Uncheckedtoken',
  'Selectedtoken',
  'Unselectedtoken',
  'Headtoken',
  'Alignheadtoken',
  'Celltoken',
  'Celllinktoken',
  'Cellstrongtoken',
  'Stripetoken',
  'Cellcodetoken',
  'Inlinecodetoken',
  '1',
  'Commenttoken',
  'Stringtoken',
  'Fallbacktoken',
  'Plaincodetoken',
  'Partialcodetoken',
];

void main() {
  setUpAll(() async {
    await loadUiEvidenceFonts();
    // The evidence helper loads app fonts only. Without the package font the
    // test engine's Ahem squares look like solid code fills, not actual glyphs.
    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      for (final (family, path) in const [
        (
          'packages/lifelight_markdown/JetBrainsMono',
          'packages/lifelight_markdown/lib/fonts/JetBrainsMono-Regular.ttf',
        ),
      ]) {
        final loader = FontLoader(family)
          ..addFont(
            File(path).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
          );
        await loader.load();
      }
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    }
  });

  for (final incremental in [true, false]) {
    testWidgets(
      'forwards optional incremental rendering=$incremental without changing default',
      (tester) async {
        await _pump(
          tester,
          AppMarkdown(
            'Static **narrative**.',
            rendererKey: AppMarkdownKey.body,
            incremental: incremental,
          ),
        );
        expect(
          tester
              .widget<LifelightMarkdown>(find.byKey(AppMarkdownKey.body))
              // Verify the temporary compatibility switch forwarded by AppMarkdown.
              // ignore: deprecated_member_use
              .incremental,
          incremental,
        );
        await _pump(
          tester,
          const AppMarkdown(
            'Default **narrative**.',
            rendererKey: AppMarkdownKey.body,
          ),
        );
        expect(
          tester
              .widget<LifelightMarkdown>(find.byKey(AppMarkdownKey.body))
              // Verify the temporary compatibility switch forwarded by AppMarkdown.
              // ignore: deprecated_member_use
              .incremental,
          isTrue,
        );
      },
    );
  }

  for (final reading in [false, true]) {
    for (final surface in AppMarkdownSurface.values) {
      testWidgets(
        'table headers are bold with comfortable cell padding reading=$reading surface=$surface',
        (tester) async {
          await _pump(
            tester,
            Builder(
              builder: (context) => AppMarkdown(
                '| Thời gian | Điều dễ nhận ra |\n| --- | --- |\n'
                '| Cuối tháng 10/2026 | Một chặng ấm. |',
                rendererKey: AppMarkdownKey.body,
                surface: surface,
                style: reading ? AppReadingMarkdownStyle.body(context) : null,
                styleSheet: reading
                    ? AppReadingMarkdownStyle.styleSheet(context)
                    : null,
              ),
            ),
          );
          final samples = markdownTextSamples(
            tester,
            AppMarkdownKey.body,
            background: _dark,
          );
          for (final label in ['Thời gian', 'Điều dễ nhận ra']) {
            expect(
              samples
                  .singleWhere((sample) => sample.text == label)
                  .style
                  .fontWeight,
              FontWeight.bold,
            );
          }
          expect(
            samples
                .singleWhere((sample) => sample.text == 'Một chặng ấm.')
                .style
                .fontWeight,
            FontWeight.normal,
          );
          final cellPadding = EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          );
          final cells = _elements(tester)
              .map((element) => element.widget)
              .whereType<Padding>()
              .where((cell) => cell.padding == cellPadding);
          expect(cells, hasLength(4));
          expectMarkdownTablesFit(tester, AppMarkdownKey.body);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (390.0, 1.8),
    (900.0, 1.0),
  ]) {
    for (final streaming in [false, true]) {
      testWidgets(
        'tables fit max width $width scale=$scale streaming=$streaming',
        (tester) async {
          const table = '''
| Chủ đề | Diễn giải chi tiết | Thực hành |
| :--- | :---: | ---: |
| **Sự tập trung** | Nội dung dài cần tự xuống dòng trong chiều rộng của bảng hiện tại. | Dành thời gian nghỉ ngơi và lắng nghe bản thân. |
| Liên kết | https://example.com/a-very-long-unbroken-table-reference | `rest` |
''';
          await _pump(
            tester,
            streaming
                ? const AppStreamingMarkdownV2(
                    text: table,
                    bodyKey: AppMarkdownKey.body,
                    surface: AppMarkdownSurface.dark,
                    revealText: false,
                  )
                : const AppMarkdown(
                    table,
                    rendererKey: AppMarkdownKey.body,
                    surface: AppMarkdownSurface.dark,
                  ),
            width: width,
            scale: scale,
          );
          if (!streaming) {
            await tester.runAsync(
              () => captureUiEvidence(
                tester,
                AppMarkdownKey.evidence,
                screen: 'markdown-table',
                state:
                    '${const String.fromEnvironment('UI_EVIDENCE_STATE', defaultValue: 'after')}-wrapped-scale-$scale',
                locale: 'vi',
                theme: 'western-dark',
              ),
            );
          }
          expectMarkdownTablesFit(
            tester,
            AppMarkdownKey.body,
            expectWrappedText: true,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final vedic in [false, true]) {
    for (final surface in AppMarkdownSurface.values) {
      for (final (width, scale) in [(320.0, 1.0), (390.0, 1.0), (900.0, 1.8)]) {
        testWidgets('rendered dialect $surface vedic=$vedic $width scale=$scale', (
          tester,
        ) async {
          final background = surface == AppMarkdownSurface.dark
              ? _dark
              : _paper;
          await _pump(
            tester,
            AppMarkdown(
              _matrix,
              rendererKey: AppMarkdownKey.body,
              surface: surface,
            ),
            background: background,
            vedic: vedic,
            width: width,
            scale: scale,
          );
          expectMarkdownContrast(
            tester,
            AppMarkdownKey.body,
            background: background,
            expectedTokens: _tokens,
          );
          final samples = markdownTextSamples(
            tester,
            AppMarkdownKey.body,
            background: background,
          );
          final heading = samples.singleWhere(
            (sample) => sample.text == 'H1token',
          );
          final prose = samples.singleWhere(
            (sample) => sample.text.contains('Prosetoken'),
          );
          expect(heading.style.fontSize, greaterThan(prose.style.fontSize!));
          final maths = _elements(
            tester,
          ).where((element) => element.widget is Math);
          expect(
            maths,
            hasLength(2),
            reason: 'Both native math forms must render',
          );
          for (final element in maths) {
            final math = element.widget as Math;
            expect(math.parseError, isNull);
            expect(math.options, isNotNull);
            expect(
              markdownContrastRatio(math.options!.color, background),
              greaterThanOrEqualTo(4.5),
            );
          }
          final code = _elements(
            tester,
          ).where((element) => element.widget is CodeField);
          expect(code, hasLength(4));
          for (final element in code) {
            expect(Theme.of(element).brightness, Brightness.dark);
            final field = element.widget as CodeField;
            expect(field.style.backgroundColor?.a, 1);
          }
          final chips = <CodeTextSpan>[];
          for (final element in _elements(tester)) {
            final widget = element.widget;
            if (widget is RichText) {
              _spans(widget.text, (span) {
                if (span is CodeTextSpan) chips.add(span);
              });
            }
          }
          expect(chips, isNotEmpty);
          expect(chips.any((chip) => chip.text == 'Inlinecodetoken'), isTrue);
          if (width == 390) {
            // A short rendered matrix fits the capture, including a code island.
            await _pump(
              tester,
              AppMarkdown(
                '## Readable Markdown\n\n'
                'Prose **bold** *italic* and [a link](https://example.com).\n\n'
                '> A readable quote with `inline code`.\n\n'
                '| Header | Detail |\n| --- | --- |\n| Body | **Strong** |\n\n'
                '```dart\n// Syntax stays readable\nfinal answer = "Hello";\n```',
                rendererKey: AppMarkdownKey.body,
                surface: surface,
              ),
              background: background,
              vedic: vedic,
              width: width,
              scale: scale,
            );
            await tester.runAsync(
              () => captureUiEvidence(
                tester,
                AppMarkdownKey.evidence,
                screen: 'shared-markdown',
                state: 'after-${surface.name}-syntax',
                locale: 'en',
                theme: vedic ? 'vedic' : 'western',
              ),
            );
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets(
    'all stock syntax classes contrast on their actual dark code island',
    (tester) async {
      const classes = [
        'comment',
        'quote',
        'keyword',
        'selector-tag',
        'literal',
        'number',
        'string',
        'doctag',
        'title',
        'section',
        'type',
        'name',
        'attribute',
        'attr',
        'variable',
        'template-variable',
        'regexp',
        'link',
        'symbol',
        'bullet',
        'built_in',
        'builtin-name',
        'meta',
        'deletion',
        'addition',
        'character',
        'class',
        'code',
        'constructor',
        'emphasis',
        'formula',
        'function',
        'identifier',
        'meta-keyword',
        'meta-string',
        'module',
        'module-access',
        'module-def',
        'operator',
        'params',
        'pattern-match',
        'rest_arg',
        'selector-attr',
        'selector-class',
        'selector-id',
        'selector-pseudo',
        'strong',
        'subst',
        'tag',
        'template-tag',
        'typing',
      ];
      // A deterministic test language drives every class through the stock
      // highlighter. The test never copies the production palette's RGB values.
      final tokens = [
        for (var index = 0; index < classes.length; index++)
          'Syntax${index.toString().padLeft(2, '0')}token',
      ];
      highlight.registerLanguage(
        'contrast-fixture',
        Mode(
          contains: [
            for (var index = 0; index < classes.length; index++)
              Mode(className: classes[index], begin: tokens[index]),
          ],
        ),
      );
      for (final surface in AppMarkdownSurface.values) {
        final background = surface == AppMarkdownSurface.dark ? _dark : _paper;
        await _pump(
          tester,
          AppMarkdown(
            '```contrast-fixture\n${tokens.join(' ')}\n```',
            rendererKey: AppMarkdownKey.body,
            surface: surface,
          ),
          background: background,
        );
        final samples = markdownTextSamples(
          tester,
          AppMarkdownKey.body,
          background: background,
        );
        expectMarkdownContrast(
          tester,
          AppMarkdownKey.body,
          background: background,
          expectedTokens: tokens,
        );
        final syntax = [
          for (final token in tokens)
            samples.singleWhere((sample) => sample.text == token),
        ];
        expect(
          syntax.map((sample) => sample.foreground).toSet().length,
          greaterThanOrEqualTo(9),
          reason: 'Highlighting must not silently fall back',
        );
        expect(syntax.map((sample) => sample.background).toSet(), hasLength(1));
        expect(syntax.every((sample) => sample.background.a == 1), isTrue);
      }
    },
  );

  testWidgets(
    'native math parse errors and literal unsupported syntax remain readable',
    (tester) async {
      for (final surface in AppMarkdownSurface.values) {
        final background = surface == AppMarkdownSurface.dark ? _dark : _paper;
        await _pump(
          tester,
          AppMarkdown(
            r'Fallbacktoken \(\notARealCommand{x}\)'
            '\n\n'
            '~~~\nTildetoken\n~~~\n\n'
            '    Indentedtoken\n\n<aside>HTMLtoken</aside>',
            rendererKey: AppMarkdownKey.body,
            surface: surface,
          ),
          background: background,
        );
        final maths = _elements(
          tester,
        ).where((element) => element.widget is Math);
        expect(maths, hasLength(1));
        expect((maths.single.widget as Math).parseError, isNotNull);
        expectMarkdownContrast(
          tester,
          AppMarkdownKey.body,
          background: background,
          expectedTokens: const [
            'Fallbacktoken',
            'notARealCommand',
            'Tildetoken',
            'Indentedtoken',
            'HTMLtoken',
          ],
        );
      }
    },
  );

  testWidgets(
    'stock image decodes a cache-primed bitmap without network access',
    (tester) async {
      const provider = NetworkImage(
        'https://example.invalid/contrast-success.png',
      );
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.blue, BlendMode.src);
      final picture = recorder.endRecording();
      final bitmap = picture.toImageSync(2, 2);
      picture.dispose();
      final cache = PaintingBinding.instance.imageCache;
      addTearDown(() {
        cache.evict(provider);
        bitmap.dispose();
      });
      cache.putIfAbsent(
        provider,
        () => OneFrameImageStreamCompleter(
          Future<ImageInfo>.value(ImageInfo(image: bitmap.clone())),
        ),
      );
      for (final surface in AppMarkdownSurface.values) {
        final background = surface == AppMarkdownSurface.dark ? _dark : _paper;
        await _pump(
          tester,
          AppMarkdown(
            'Imagetoken ![controlled bitmap](https://example.invalid/contrast-success.png)',
            rendererKey: AppMarkdownKey.body,
            surface: surface,
          ),
          background: background,
        );
        for (var frame = 0; frame < 10; frame++) {
          if (_elements(tester).any(
            (element) =>
                element.widget is RawImage &&
                (element.widget as RawImage).image != null,
          )) {
            break;
          }
          await tester.pump(const Duration(milliseconds: 16));
        }
        final images = _elements(
          tester,
        ).where((element) => element.widget is RawImage);
        expect(images, hasLength(1));
        final image = (images.single.widget as RawImage).image;
        expect(image, isNotNull);
        expect(image!.width, 2);
        expect(image.height, 2);
        expect(
          _elements(tester).any(
            (element) =>
                element.widget is CustomImageError ||
                element.widget is CustomImageLoading,
          ),
          isFalse,
        );
        expectMarkdownContrast(
          tester,
          AppMarkdownKey.body,
          background: background,
          expectedTokens: const ['Imagetoken'],
        );
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'stock image fallback and loading panels pair their actual scheme colors',
    (tester) async {
      for (final surface in AppMarkdownSurface.values) {
        final background = surface == AppMarkdownSurface.dark ? _dark : _paper;
        await _pump(
          tester,
          AppMarkdown(
            'Imagetoken ![controlled fallback](https://example.invalid/contrast.png)',
            rendererKey: AppMarkdownKey.body,
            surface: surface,
          ),
          background: background,
        );
        // Await the same pending image request: Flutter tests deterministically
        // return HTTP 400, so no network or elapsed-time guess is needed.
        Object? imageError;
        await tester.runAsync(
          () => precacheImage(
            const NetworkImage('https://example.invalid/contrast.png'),
            tester.element(find.byKey(AppMarkdownKey.body)),
            onError: (error, _) => imageError = error,
          ).timeout(const Duration(seconds: 5)),
        );
        expect(imageError, isNotNull);
        for (var frame = 0; frame < 10; frame++) {
          if (_elements(
            tester,
          ).any((element) => element.widget is CustomImageError)) {
            break;
          }
          await tester.pump(const Duration(milliseconds: 16));
        }
        final errors = _elements(
          tester,
        ).where((element) => element.widget is CustomImageError);
        expect(
          errors,
          hasLength(1),
          reason: 'Stock Image errorBuilder must be exercised',
        );
        expectMarkdownContrast(
          tester,
          AppMarkdownKey.body,
          background: background,
          expectedTokens: const ['Imagetoken'],
        );
        // Exercise the same stock loading painter under the mounted renderer's
        // theme without adding production builders or a network timing dependency.
        final theme = Theme.of(errors.single);
        await _pump(
          tester,
          Theme(
            data: theme,
            child: Column(
              key: AppMarkdownKey.body,
              children: [
                Text(
                  'Loadingtoken',
                  style: TextStyle(
                    color: surface == AppMarkdownSurface.dark
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
                const SizedBox(
                  width: 80,
                  height: 80,
                  child: CustomImageLoading(progress: 0.5),
                ),
              ],
            ),
          ),
          background: background,
        );
        expectMarkdownContrast(
          tester,
          AppMarkdownKey.body,
          background: background,
          expectedTokens: const ['Loadingtoken'],
        );
        expect(
          _elements(
            tester,
          ).where((element) => element.widget is CustomImageLoading),
          hasLength(1),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'direct defaults preserve stock heading metrics and block geometry',
    (tester) async {
      const headings =
          '# H1token\n## H2token\n### H3token\n#### H4token\n##### H5token\n###### H6token';
      await _pump(
        tester,
        const AppMarkdown(
          headings,
          rendererKey: AppMarkdownKey.body,
          surface: AppMarkdownSurface.dark,
        ),
      );
      final root = tester.element(find.byKey(AppMarkdownKey.body));
      final stock = LifelightMarkdownTheme.of(root);
      final levels = [
        stock.h1,
        stock.h2,
        stock.h3,
        stock.h4,
        stock.h5,
        stock.h6,
      ];
      final samples = markdownTextSamples(
        tester,
        AppMarkdownKey.body,
        background: _dark,
      );
      for (var index = 0; index < levels.length; index++) {
        final style = samples
            .singleWhere((sample) => sample.text == 'H${index + 1}token')
            .style;
        expect(
          style.fontSize,
          levels[index]?.fontSize,
          reason: 'H${index + 1} font size',
        );
        expect(style.fontWeight, levels[index]?.fontWeight);
        expect(style.height, levels[index]?.height);
        expect(style.letterSpacing, levels[index]?.letterSpacing);
      }
      final sheet = tester
          .widget<LifelightMarkdown>(find.byKey(AppMarkdownKey.body))
          .styleSheet!;
      expect(sheet.blockSpacing, isNull);
      expect(sheet.heading?.levelPaddings, isNull);
      expect(sheet.heading?.showDivider, isNull);
      expect(sheet.blockQuote?.barWidth, isNull);
      expect(sheet.blockQuote?.padding, isNull);
      expect(sheet.blockQuote?.margin, isNull);
      expect(sheet.blockQuote?.textStyle?.fontStyle, isNull);
      expect(sheet.list?.indent, isNull);
      expect(sheet.list?.gapAfterMarker, isNull);
      expect(sheet.table?.headerTextStyle?.fontSize, isNull);
      expectMarkdownContrast(
        tester,
        AppMarkdownKey.body,
        background: _dark,
        expectedTokens: const ['H1token', 'H6token'],
      );
    },
  );

  testWidgets(
    'V2 retains original reading metrics and general heading overrides win',
    (tester) async {
      const text =
          '# H1token\n## H2token\n### H3token\n#### H4token\n##### H5token\n###### H6token';
      await _pump(
        tester,
        const AppStreamingMarkdownV2(
          text: text,
          bodyKey: AppMarkdownKey.body,
          revealText: false,
          surface: AppMarkdownSurface.dark,
          bodyStyle: TextStyle(fontSize: 20),
        ),
      );
      final sheet = tester
          .widget<LifelightMarkdown>(find.byKey(AppMarkdownKey.body))
          .styleSheet!;
      final samples = markdownTextSamples(
        tester,
        AppMarkdownKey.body,
        background: _dark,
      );
      const factors = [1.25, 1.15, 1.07, 1.0, 1.0, 1.0];
      for (var index = 0; index < factors.length; index++) {
        expect(
          samples
              .singleWhere((sample) => sample.text == 'H${index + 1}token')
              .style
              .fontSize,
          20 * factors[index],
        );
      }
      expect(sheet.blockSpacing, 4.h);
      expect(sheet.heading?.showDivider, isFalse);
      expect(
        sheet.heading?.levelPaddings?[1],
        EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      );
      expect(sheet.blockQuote?.barWidth, 0);
      expect(sheet.blockQuote?.padding, EdgeInsets.only(left: 12.w));
      expect(sheet.blockQuote?.margin, EdgeInsets.zero);
      expect(sheet.blockQuote?.textStyle?.fontStyle, FontStyle.italic);
      expect(sheet.list?.indent, AppSpacing.lg);
      expect(sheet.list?.gapAfterMarker, AppSpacing.sm);
      await _pump(
        tester,
        const AppMarkdown(
          '# Headingtoken',
          rendererKey: AppMarkdownKey.body,
          surface: AppMarkdownSurface.dark,
          styleSheet: LifelightMarkdownStyleSheet(
            heading: HeadingStyle(
              textStyle: TextStyle(fontSize: 31, fontWeight: FontWeight.w400),
            ),
          ),
        ),
      );
      final overridden = markdownTextSamples(
        tester,
        AppMarkdownKey.body,
        background: _dark,
      ).singleWhere((sample) => sample.text == 'Headingtoken').style;
      expect(overridden.fontSize, 31);
      expect(overridden.fontWeight, FontWeight.w400);
    },
  );

  testWidgets('partial styles inherit body metrics and caller fields win', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppMarkdown(
        'Prosetoken\n\n# Headingtoken\n\n**Strongtoken**\n\n> Quotetoken',
        rendererKey: AppMarkdownKey.body,
        surface: AppMarkdownSurface.dark,
        style: TextStyle(fontSize: 23, letterSpacing: 0.7),
        styleSheet: LifelightMarkdownStyleSheet(
          blockSpacing: 17,
          heading: HeadingStyle(levelTextStyles: {1: TextStyle(fontSize: 29)}),
          blockQuote: BlockQuoteStyle(
            textStyle: TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      ),
    );
    final renderer = tester.widget<LifelightMarkdown>(
      find.byKey(AppMarkdownKey.body),
    );
    expect(renderer.style?.fontSize, 23);
    expect(renderer.style?.letterSpacing, 0.7);
    expect(renderer.style?.fontFamily, isNotNull);
    expect(renderer.styleSheet?.blockSpacing, 17);
    final samples = markdownTextSamples(
      tester,
      AppMarkdownKey.body,
      background: _dark,
    );
    expect(
      samples
          .singleWhere((sample) => sample.text == 'Headingtoken')
          .style
          .fontSize,
      29,
    );
    expectMarkdownContrast(
      tester,
      AppMarkdownKey.body,
      background: _dark,
      expectedTokens: const [
        'Prosetoken',
        'Headingtoken',
        'Strongtoken',
        'Quotetoken',
      ],
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'local renderer theme preserves outer typography extensions and siblings',
    (tester) async {
      await _pump(
        tester,
        const AppMarkdown('Bodytoken', rendererKey: AppMarkdownKey.body),
      );
      final root = tester.element(find.byKey(AppMarkdownKey.body));
      final sibling = tester.element(find.byKey(AppMarkdownKey.sibling));
      final parent = Theme.of(sibling);
      final local = Theme.of(root);
      expect(local.textTheme, parent.textTheme);
      expect(local.extension<AppColors>(), same(parent.extension<AppColors>()));
      expect(local.textSelectionTheme, parent.textSelectionTheme);
      expect(local.colorScheme.brightness, Brightness.dark);
      expect(
        parent.colorScheme.brightness,
        AppTheme.western.colorScheme.brightness,
      );
      expect(local.colorScheme, isNot(parent.colorScheme));
    },
  );

  testWidgets(
    'forwards truncation alignment inline styling and stock reveal defaults',
    (tester) async {
      const inline = InlineCodeStyle(fontWeight: FontWeight.w700);
      await _pump(
        tester,
        const AppMarkdown(
          'Bodytoken `Codetoken`',
          rendererKey: AppMarkdownKey.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          inlineCodeStyle: inline,
        ),
      );
      final renderer = tester.widget<LifelightMarkdown>(
        find.byKey(AppMarkdownKey.body),
      );
      expect(renderer.maxLines, 2);
      expect(renderer.overflow, TextOverflow.ellipsis);
      expect(renderer.textAlign, TextAlign.center);
      expect(renderer.inlineCodeStyle, inline);
      expect(renderer.animation, LifelightMarkdownAnimation.none);
      expect(renderer.codeBuilder, isNull);
    },
  );

  testWidgets('link hover and callback remain readable and actionable', (
    tester,
  ) async {
    String? tapped;
    await _pump(
      tester,
      AppMarkdown(
        '[Linktoken](https://example.com)',
        rendererKey: AppMarkdownKey.body,
        surface: AppMarkdownSurface.dark,
        onLinkTap: (url, _) => tapped = url,
      ),
    );
    final box = _elements(tester).singleWhere(
      (element) =>
          element.widget is BidiRichText &&
          (element.widget as RichText).text.toPlainText() == 'Linktoken',
    );
    final paragraph = box.renderObject as RenderParagraph;
    final rect = paragraph
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 9),
        )
        .single
        .toRect();
    final position = paragraph.localToGlobal(rect.center);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: position);
    await mouse.moveTo(position);
    await tester.pump();
    expectMarkdownContrast(
      tester,
      AppMarkdownKey.body,
      background: _dark,
      expectedTokens: const ['Linktoken'],
    );
    await tester.tapAt(position);
    expect(tapped, 'https://example.com');
    await mouse.removePointer();
  });

  testWidgets('stock code copy and feedback survive the local code theme', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(
      tester,
      const AppMarkdown(
        '```dart\nfinal answer = 7;\n```',
        rendererKey: AppMarkdownKey.body,
        surface: AppMarkdownSurface.dark,
      ),
    );
    final copy = _elements(tester).singleWhere(
      (element) =>
          element.widget is Semantics &&
          (element.widget as Semantics).properties.label == 'Copy code',
    );
    final box = copy.renderObject as RenderBox;
    await tester.tapAt(box.localToGlobal(box.size.center(Offset.zero)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(copied, 'final answer = 7;');
    expect(
      _elements(tester).any(
        (element) =>
            element.widget is Semantics &&
            (element.widget as Semantics).properties.label == 'Copied!',
      ),
      isTrue,
    );
    expectMarkdownContrast(
      tester,
      AppMarkdownKey.body,
      background: _dark,
      expectedTokens: const ['dart', 'answer'],
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
    'surface and astrology rebuilds keep a live stream and renderer mounted',
    (tester) async {
      final chunks = StreamController<String>();
      await _pump(
        tester,
        AppStreamingMarkdownV2(
          stream: chunks.stream,
          bodyKey: AppMarkdownKey.body,
          revealText: false,
          surface: AppMarkdownSurface.dark,
        ),
      );
      chunks.add('Firsttoken **Strongtoken**');
      await tester.pump();
      final before = tester.element(find.byKey(AppMarkdownKey.body));
      await _pump(
        tester,
        AppStreamingMarkdownV2(
          stream: chunks.stream,
          bodyKey: AppMarkdownKey.body,
          revealText: false,
        ),
        background: _paper,
        vedic: true,
      );
      expect(tester.element(find.byKey(AppMarkdownKey.body)), same(before));
      chunks.add(' Secondtoken');
      await tester.pump();
      expectMarkdownContrast(
        tester,
        AppMarkdownKey.body,
        background: _paper,
        expectedTokens: const ['Firsttoken', 'Strongtoken', 'Secondtoken'],
      );
      await chunks.close();
      await tester.pump();
      expect(
        tester
            .widget<LifelightMarkdown>(find.byKey(AppMarkdownKey.body))
            .isStreaming,
        isFalse,
      );
    },
  );

  testWidgets(
    'contrast helper resolves span inheritance chips table rows and ancestor opacity',
    (tester) async {
      const inherited = TextStyle(color: Colors.white, fontSize: 16);
      await _pump(
        tester,
        Opacity(
          opacity: 0.3,
          child: RichText(
            key: AppMarkdownKey.body,
            text: const TextSpan(
              style: inherited,
              children: [TextSpan(text: 'Inheritedtoken')],
            ),
          ),
        ),
      );
      final faded = markdownTextSamples(
        tester,
        AppMarkdownKey.body,
        background: _dark,
      ).single;
      expect(faded.contrast, lessThan(4.5));
      expect(
        faded.foreground,
        Color.alphaBlend(Colors.white.withValues(alpha: 0.3), _dark),
      );
      await _pump(
        tester,
        const AppMarkdown(
          '| Headtoken |\n| --- |\n| Celltoken |\n\n`Chiptoken`',
          rendererKey: AppMarkdownKey.body,
          surface: AppMarkdownSurface.dark,
        ),
      );
      final samples = markdownTextSamples(
        tester,
        AppMarkdownKey.body,
        background: _dark,
      );
      expect(
        samples.singleWhere((sample) => sample.text == 'Headtoken').background,
        isNot(_dark),
      );
      expect(
        samples.singleWhere((sample) => sample.text == 'Celltoken').background,
        _dark,
      );
      expect(
        samples.singleWhere((sample) => sample.text == 'Chiptoken').background,
        isNot(_dark),
      );
      // Deliberately bad caller colors prove that local panels are not
      // accidentally ignored by the helper's contrast computation.
      await _pump(
        tester,
        const AppMarkdown(
          '| Badheadtoken |\n| --- |\n| Celltoken |\n\n`Badchiptoken`',
          rendererKey: AppMarkdownKey.body,
          surface: AppMarkdownSurface.dark,
          styleSheet: LifelightMarkdownStyleSheet(
            table: TableStyle(headerBackground: Colors.white),
            inlineCode: InlineCodeStyle(backgroundColor: Colors.white),
          ),
        ),
      );
      final bad = markdownTextSamples(
        tester,
        AppMarkdownKey.body,
        background: _dark,
      );
      expect(
        bad.singleWhere((sample) => sample.text == 'Badheadtoken').contrast,
        1,
      );
      expect(
        bad.singleWhere((sample) => sample.text == 'Badchiptoken').contrast,
        1,
      );
    },
  );
}

Iterable<Element> _elements(WidgetTester tester) sync* {
  final elements = <Element>[];
  void visit(Element element) {
    elements.add(element);
    element.visitChildren(visit);
  }

  visit(tester.element(find.byKey(AppMarkdownKey.body)));
  yield* elements;
}

void _spans(InlineSpan span, void Function(InlineSpan) visit) {
  visit(span);
  if (span is TextSpan) {
    for (final child in span.children ?? const <InlineSpan>[]) {
      _spans(child, visit);
    }
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Color background = _dark,
  bool vedic = false,
  double width = 390,
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1000);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: vedic ? AppTheme.vedic : AppTheme.western,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 1000),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            backgroundColor: background,
            body: Column(
              children: [
                const SizedBox(key: AppMarkdownKey.sibling),
                Expanded(
                  child: SingleChildScrollView(
                    child: RepaintBoundary(
                      key: AppMarkdownKey.evidence,
                      child: ColoredBox(
                        color: background,
                        child: SizedBox(width: width, child: child),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
