import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// The server-authored explanation for the settled cycle, above its action.
class ChartLifeCycleMeaning extends StatefulWidget {
  const ChartLifeCycleMeaning({required this.text, super.key});

  final String text;

  @override
  State<ChartLifeCycleMeaning> createState() => _ChartLifeCycleMeaningState();
}

class _ChartLifeCycleMeaningState extends State<ChartLifeCycleMeaning> {
  late bool _markdown;

  @override
  void initState() {
    super.initState();
    _classify();
  }

  @override
  void didUpdateWidget(ChartLifeCycleMeaning oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _classify();
  }

  void _classify() {
    bool formatted(MdNode node) => switch (node) {
      MdParagraph(:final children) => children.any(formatted),
      MdText() || MdLineBreak() => false,
      _ => true,
    };
    _markdown = Plusparse.parse(widget.text).children.any(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.body.text4Normal140.copyWith(
      color: context.appColors.text.base.whiteSecondary,
    );
    return _markdown
        ? AppMarkdown(
            widget.text,
            rendererKey: ChartKey.cycleMeaningMarkdown,
            surface: AppMarkdownSurface.dark,
            style: style,
          )
        : Text(widget.text, key: ChartKey.cycleMeaningText, style: style);
  }
}
