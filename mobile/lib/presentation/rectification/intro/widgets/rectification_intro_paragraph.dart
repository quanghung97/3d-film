import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Intro paragraph with one highlighted phrase from the rectification copy.
class RectificationIntroParagraph extends StatelessWidget {
  const RectificationIntroParagraph({
    required this.textKey,
    required this.text,
    required this.highlight,
    super.key,
  });

  final Key textKey;
  final String text;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final baseStyle = context.textTheme.body.text3Intrinsic.medium.copyWith(
      color: colors.text.base.white,
    );

    return Text.rich(
      _highlightedParagraph(
        text: text,
        highlight: highlight,
        baseStyle: baseStyle,
        highlightStyle: baseStyle.copyWith(
          color: colors.text.yellow.primary,
        ),
      ),
      key: textKey,
    );
  }
}

TextSpan _highlightedParagraph({
  required String text,
  required String highlight,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  final index = text.indexOf(highlight);
  if (index < 0) return TextSpan(text: text, style: baseStyle);

  return TextSpan(
    children: [
      TextSpan(text: text.substring(0, index), style: baseStyle),
      TextSpan(text: highlight, style: highlightStyle),
      TextSpan(
        text: text.substring(index + highlight.length),
        style: baseStyle,
      ),
    ],
  );
}
