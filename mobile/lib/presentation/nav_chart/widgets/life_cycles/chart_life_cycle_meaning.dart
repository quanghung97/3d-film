import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/common/widgets/markdown/markdown_text.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// The server-authored explanation for the previewed cycle, above its action.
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

  void _classify() => _markdown = widget.text.hasMarkdownFormatting;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.body.text4Normal140.copyWith(
      color: context.appColors.text.base.whiteSecondary,
    );
    return Padding(
      // Leaves a readable inset even at the summary motion's 12.w endpoint.
      padding: EdgeInsets.symmetric(horizontal: context.w(24)),
      child: _markdown
          ? Center(
              child: AppMarkdown(
                widget.text,
                rendererKey: ChartKey.cycleMeaningMarkdown,
                surface: AppMarkdownSurface.dark,
                style: style,
                textAlign: TextAlign.center,
                incremental: false,
              ),
            )
          : Text(
              widget.text,
              key: ChartKey.cycleMeaningText,
              style: style,
              textAlign: TextAlign.center,
            ),
    );
  }
}
