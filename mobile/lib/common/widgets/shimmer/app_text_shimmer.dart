import 'package:flutter/material.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import 'package:astara/core/theme/app_radius.dart';

/// Faint sweep for dark surfaces; the bars are masked by these two colors.
const _base = Color(0x0FFFFFFF);
const _highlight = Color(0x24FFFFFF);

/// Placeholder that lays out exactly like [text] would: one bar per wrapped
/// line, with that line's measured width and height.
class AppTextShimmer extends StatelessWidget {
  const AppTextShimmer({
    required this.text,
    required this.style,
    this.maxLines,
    super.key,
  });

  final String text;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: maxLines,
      )..layout(maxWidth: constraints.maxWidth);
      final lines = painter.computeLineMetrics();
      painter.dispose();
      return _Bars(
        bars: [
          for (final line in lines) (width: line.width, height: line.height),
        ],
      );
    },
  );
}

/// Placeholder for content whose text is not known yet; each entry is a line
/// as a fraction of the available width at [lineHeight].
class AppLinesShimmer extends StatelessWidget {
  const AppLinesShimmer({
    required this.widthFactors,
    required this.lineHeight,
    super.key,
  });

  final List<double> widthFactors;
  final double lineHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _Bars(
      bars: [
        for (final factor in widthFactors)
          (width: constraints.maxWidth * factor, height: lineHeight),
      ],
    ),
  );
}

class _Bars extends StatelessWidget {
  const _Bars({required this.bars});

  final List<({double width, double height})> bars;

  @override
  Widget build(BuildContext context) => AppShimmerV2(
    baseColor: _base,
    highlightColor: _highlight,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final bar in bars)
          SizedBox(
            width: double.infinity,
            height: bar.height,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: SizedBox(width: bar.width, height: bar.height * 0.62),
              ),
            ),
          ),
      ],
    ),
  );
}
