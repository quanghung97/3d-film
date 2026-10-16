import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight_markdown/custom_widgets/custom_divider.dart';
import 'package:lifelight_markdown/custom_widgets/custom_error_image.dart';
import 'package:lifelight_markdown/custom_widgets/indent_widget.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// A visible text run, after span inheritance, local fills and group opacity.
class MarkdownTextSample {
  const MarkdownTextSample({
    required this.text,
    required this.style,
    required this.foreground,
    required this.background,
  });

  final String text;
  final TextStyle style;
  final Color foreground;
  final Color background;

  double get contrast => markdownContrastRatio(foreground, background);
}

double markdownContrastRatio(Color foreground, Color background) {
  final ink = Color.alphaBlend(foreground, background).computeLuminance();
  final paper = background.computeLuminance();
  return (math.max(ink, paper) + 0.05) / (math.min(ink, paper) + 0.05);
}

/// Traverses only the selected renderer, including mounted WidgetSpan children.
List<MarkdownTextSample> markdownTextSamples(
  WidgetTester tester,
  Key rootKey, {
  required Color background,
}) {
  final root = tester.element(find.byKey(rootKey));
  final samples = <MarkdownTextSample>[];
  void visit(Element element) {
    final widget = element.widget;
    if (widget is RichText) {
      void spans(InlineSpan span, TextStyle inherited, Color? chip) {
        final style = inherited.merge(span.style);
        final fill = span is CodeTextSpan
            ? span.codeStyle.backgroundColor
            : chip;
        if (span is TextSpan) {
          final text = span.text;
          if (text != null && text.trim().isNotEmpty) {
            final colors = _effectiveColors(
              element,
              root,
              style.foreground?.color ?? style.color ?? Colors.black,
              background,
              fill ?? style.background?.color ?? style.backgroundColor,
            );
            samples.add(
              MarkdownTextSample(
                text: text,
                style: style,
                foreground: colors.$1,
                background: colors.$2,
              ),
            );
          }
          for (final child in span.children ?? const <InlineSpan>[]) {
            spans(child, style, fill);
          }
        }
      }

      spans(widget.text, DefaultTextStyle.of(element).style, null);
    }
    element.visitChildren(visit);
  }

  visit(root);
  return samples;
}

/// Checks real rendered text, not the renderer's requested stylesheet.
/// [expectedTokens] makes missing parser/fixture content a failure, not a pass.
void expectMarkdownContrast(
  WidgetTester tester,
  Key rootKey, {
  required Color background,
  required Iterable<String> expectedTokens,
  double minimumTextContrast = 4.5,
  double minimumControlContrast = 3,
}) {
  final root = tester.element(find.byKey(rootKey));
  final samples = markdownTextSamples(tester, rootKey, background: background);
  expect(samples, isNotEmpty, reason: 'The keyed Markdown must render text');
  final text = samples.map((sample) => sample.text).join();
  for (final token in expectedTokens) {
    expect(
      text,
      contains(token),
      reason: 'Missing rendered fixture token $token',
    );
  }
  for (final sample in samples) {
    expect(
      sample.contrast,
      greaterThanOrEqualTo(minimumTextContrast),
      reason:
          'Rendered "${sample.text}" uses ${sample.foreground} on '
          '${sample.background} (${sample.contrast.toStringAsFixed(2)}:1)',
    );
  }
  void controls(Element element) {
    final widget = element.widget;
    void check(Color ink, {Color? fill, String? label}) {
      final pair = _effectiveColors(element, root, ink, background, fill);
      expect(
        markdownContrastRatio(pair.$1, pair.$2),
        greaterThanOrEqualTo(minimumControlContrast),
        reason: label,
      );
    }

    final scheme = Theme.of(element).colorScheme;
    if (widget is Checkbox) {
      final fill =
          widget.fillColor?.resolve({
            if (widget.value == true) WidgetState.selected,
          }) ??
          widget.activeColor ??
          scheme.primary;
      check(
        widget.value == true ? fill : widget.side?.color ?? scheme.onSurface,
        label: 'Task marker',
      );
      if (widget.value == true) {
        check(
          widget.checkColor ?? scheme.onPrimary,
          fill: fill,
          label: 'Task tick',
        );
      }
    }
    if (widget is Radio<bool>) {
      check(
        widget.fillColor?.resolve(const {}) ?? scheme.primary,
        label: 'Radio marker',
      );
    }
    if (widget is BlockQuoteWidget && widget.width > 0) {
      check(widget.color, label: 'Quote bar');
    }
    if (widget is CustomDivider) {
      check(widget.color ?? scheme.outline, label: 'Horizontal rule');
    }
    if (widget is Table && widget.border != null) {
      final border = widget.border!;
      for (final side in [
        border.top,
        border.bottom,
        border.left,
        border.right,
        border.horizontalInside,
        border.verticalInside,
      ]) {
        if (side.style != BorderStyle.none && side.width > 0) {
          check(side.color, label: 'Table grid');
        }
      }
    }
    if (widget is CustomImageError) {
      final fill = widget.backgroundColor ?? scheme.surfaceContainerHighest;
      check(
        widget.iconColor ?? scheme.onSurfaceVariant,
        fill: fill,
        label: 'Image fallback glyph',
      );
      check(
        widget.outlineColor ?? scheme.outline,
        fill: fill,
        label: 'Image fallback outline',
      );
    }
    if (widget is CustomImageLoading) {
      final fill = widget.backgroundColor ?? scheme.surfaceContainerHighest;
      check(
        widget.iconColor ?? scheme.onSurfaceVariant,
        fill: fill,
        label: 'Image loading glyph',
      );
      check(
        widget.outlineColor ?? scheme.outline,
        fill: fill,
        label: 'Image loading outline',
      );
    }
    if (widget is Icon) {
      final color = widget.color ?? IconTheme.of(element).color;
      expect(
        color,
        isNotNull,
        reason: 'A rendered icon must have an ink color',
      );
      final pair = _effectiveColors(element, root, color!, background, null);
      expect(
        markdownContrastRatio(pair.$1, pair.$2),
        greaterThanOrEqualTo(minimumControlContrast),
        reason: 'Rendered control ${widget.icon}',
      );
    }
    element.visitChildren(controls);
  }

  controls(root);
}

(Color, Color) _effectiveColors(
  Element element,
  Element root,
  Color ink,
  Color background,
  Color? textFill,
) {
  final path = <Element>[element];
  element.visitAncestorElements((ancestor) {
    path.add(ancestor);
    return true;
  });
  var inside = false;
  var paper = background;
  final groups = <(double, Color)>[];
  final ordered = path.reversed.toList();
  for (var index = 0; index < ordered.length; index++) {
    final ancestor = ordered[index];
    inside = inside || identical(ancestor, root);
    final widget = ancestor.widget;
    // Opacity outside the keyed renderer still affects readable excerpts.
    if (widget is Opacity) groups.add((widget.opacity, paper));
    if (widget is FadeTransition) groups.add((widget.opacity.value, paper));
    if (!inside) continue;
    Color? fill;
    if (widget is ColoredBox) fill = widget.color;
    if (widget is DecoratedBox && widget.decoration is BoxDecoration) {
      fill = (widget.decoration as BoxDecoration).color;
    }
    if (widget is Material && widget.type != MaterialType.transparency) {
      fill = widget.color;
    }
    if (widget is Table && index + 1 < ordered.length) {
      final child = ordered[index + 1].widget;
      for (final row in widget.children) {
        if (row.children.contains(child) && row.decoration is BoxDecoration) {
          fill = (row.decoration as BoxDecoration).color;
        }
      }
    }
    if (fill != null) paper = Color.alphaBlend(fill, paper);
  }
  if (textFill != null) paper = Color.alphaBlend(textFill, paper);
  var foreground = Color.alphaBlend(ink, paper);
  for (final (opacity, outside) in groups.reversed) {
    foreground = Color.alphaBlend(
      foreground.withValues(alpha: foreground.a * opacity),
      outside,
    );
    paper = Color.alphaBlend(
      paper.withValues(alpha: paper.a * opacity),
      outside,
    );
  }
  return (foreground, paper);
}
