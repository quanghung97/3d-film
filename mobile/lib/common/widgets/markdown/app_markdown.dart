import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown_surface.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

export 'app_markdown_surface.dart';

/// App Markdown colors follow the page surface, not Material/astrology mode.
class AppMarkdown extends StatelessWidget {
  const AppMarkdown(
    this.data, {
    super.key,
    this.rendererKey,
    this.surface = AppMarkdownSurface.light,
    this.style,
    this.styleSheet,
    this.textAlign,
    this.incremental = true,
    this.maxLines,
    this.overflow,
    this.inlineCodeStyle,
    this.onLinkTap,
    this.animation = LifelightMarkdownAnimation.none,
    this.isStreaming = true,
    this.charactersPerSecond = 300,
    this.trailingIndicator,
    this.tapToSkip = false,
    this.onCompleted,
    this.snapInitialText = true,
  });

  final String data;
  final Key? rendererKey;
  final AppMarkdownSurface surface;
  final TextStyle? style;
  final LifelightMarkdownStyleSheet? styleSheet;
  final TextAlign? textAlign;
  final bool incremental;
  final int? maxLines;
  final TextOverflow? overflow;
  final InlineCodeStyle? inlineCodeStyle;
  final void Function(String url, String title)? onLinkTap;
  final LifelightMarkdownAnimation animation;
  final bool isStreaming;
  final double charactersPerSecond;
  final Widget? trailingIndicator;
  final bool tapToSkip;
  final VoidCallback? onCompleted;
  final bool snapInitialText;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dark = surface == AppMarkdownSurface.dark;
    final foreground = dark ? colors.text.base.white : colors.text.onPrimary;
    final defaultBody = context.textTheme.body.text4.copyWith(
      color: foreground,
      height: 1.4,
    );
    final body = defaultBody.merge(style);
    final ink = body.color ?? foreground;
    final panel = colors.bg.scaffold;
    final controlPanel = colors.surface.assistantBubble;
    final codeInk = colors.text.base.white;
    final codeSecondary = colors.text.base.whiteSecondary;
    final tableFill = dark ? controlPanel : ink.withValues(alpha: 0.08);
    final markerFill = dark ? colors.text.base.white : colors.text.onPrimary;
    final defaults = LifelightMarkdownStyleSheet(
      strongStyle: TextStyle(color: ink, fontWeight: FontWeight.bold),
      emphasisStyle: TextStyle(color: ink, fontStyle: FontStyle.italic),
      heading: HeadingStyle(
        textStyle: TextStyle(color: ink),
        dividerColor: ink,
      ),
      blockQuote: BlockQuoteStyle(
        barColor: ink,
        textStyle: TextStyle(color: ink),
      ),
      list: ListStyle(
        bulletColor: ink,
        markerTextStyle: TextStyle(color: ink),
      ),
      link: LinkStyle(
        color: ink,
        hoverColor: ink,
        decoration: TextDecoration.underline,
        decorationColor: ink,
      ),
      inlineCode: InlineCodeStyle(
        color: ink,
        backgroundColor: tableFill,
        borderColor: ink,
      ),
      checkbox: CheckboxStyle(
        checkedColor: markerFill,
        uncheckedColor: markerFill,
        checkColor: dark ? panel : colors.text.base.white,
      ),
      table: TableStyle(
        borderColor: ink,
        headerBackground: tableFill,
        headerTextStyle: TextStyle(color: ink, fontWeight: FontWeight.bold),
        cellPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        rowStripeColor: ink.withValues(alpha: 0.04),
      ),
      // The stock light highlighter has low-contrast tokens. Keep its stock
      // rendering/scaling/copy behavior, but always select its dark palette.
      codeBlock: CodeBlockStyle(backgroundColor: panel, textColor: codeInk),
      sourceTag: SourceTagStyle(
        backgroundColor: tableFill,
        textStyle: body.copyWith(color: ink),
      ),
      hr: HrStyle(color: ink),
      latex: LatexStyle(textStyle: body.copyWith(color: ink)),
    );
    final parent = Theme.of(context);
    final scheme = ColorScheme.dark(
      primary: codeInk,
      onPrimary: panel,
      surface: panel,
      onSurface: codeInk,
      onSurfaceVariant: codeSecondary,
      surfaceContainer: panel,
      surfaceContainerHighest: controlPanel,
      outline: codeSecondary,
      outlineVariant: codeSecondary,
      error: dark
          ? const ColorScheme.dark().error
          : const ColorScheme.light().error,
    );
    return Theme(
      data: parent.copyWith(
        colorScheme: scheme,
        iconTheme: parent.iconTheme.copyWith(color: foreground),
      ),
      child: DefaultTextStyle.merge(
        style: body,
        child: LifelightMarkdown(
          data,
          key: rendererKey,
          style: body,
          styleSheet: styleSheet?.merge(defaults) ?? defaults,
          textAlign: textAlign,
          // Static centered documents need the single-paragraph layout until
          // the incremental renderer honors alignment across block segments.
          // ignore: deprecated_member_use
          incremental: incremental,
          maxLines: maxLines,
          overflow: overflow,
          inlineCodeStyle: inlineCodeStyle,
          onLinkTap: onLinkTap,
          animation: animation,
          isStreaming: isStreaming,
          charactersPerSecond: charactersPerSecond,
          trailingIndicator: trailingIndicator,
          tapToSkip: tapToSkip,
          onCompleted: onCompleted,
          snapInitialText: snapInitialText,
        ),
      ),
    );
  }
}
