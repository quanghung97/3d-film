import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// The selected Life Aspect's streamed reading (Figma `Text` `2174:27435`),
/// set straight on the night sky rather than on a card.
class ChartLifeAspectContent extends StatelessWidget {
  const ChartLifeAspectContent({
    required this.interpretationDeepDiveBloc,
    required this.onRetry,
    super.key,
  });

  final InterpretationDeepDiveBloc interpretationDeepDiveBloc;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ChartKey.lifeAspectContent,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 24.h),
      child:
          BlocBuilder<InterpretationDeepDiveBloc, InterpretationDeepDiveState>(
            bloc: interpretationDeepDiveBloc,
            buildWhen: (previous, current) => previous != current,
            builder: (context, state) {
              return AppStreamingMarkdownV2(
                text: state.content,
                isStreaming: state.isBusy,
                revealText: state.isBusy,
                isError: state.status.isFailure,
                onRetryWhenError: onRetry,
                errorSurface: StreamingErrorSurface.conversationDark,
                waitingLabel: AppLocalizations.of(
                  context,
                )!.conversationDetailChartGuidanceLabel,
                indicatorColor: context.appColors.text.base.whiteSecondary,
                textAlign: TextAlign.center,
                bodyStyle: _markdownBodyStyle(context),
                styleSheet: _markdownStyle(context),
              );
            },
          ),
    );
  }

  TextStyle _markdownBodyStyle(BuildContext context) =>
      AppTypography.of(context).body.text4Intrinsic.copyWith(
        color: context.appColors.text.base.whiteSecondary,
      );

  LifelightMarkdownStyleSheet _markdownStyle(BuildContext context) {
    final colors = context.appColors;
    final body = _markdownBodyStyle(context);
    final heading = body.copyWith(fontWeight: FontWeight.w600);

    EdgeInsets headingPadding(double top) =>
        EdgeInsets.only(top: top, bottom: AppSpacing.xs);

    return LifelightMarkdownStyleSheet(
      blockSpacing: AppSpacing.sm,
      strongStyle: body.copyWith(fontWeight: FontWeight.w600),
      emphasisStyle: body.copyWith(fontStyle: FontStyle.italic),
      heading: HeadingStyle(
        showDivider: false,
        levelTextStyles: {
          1: heading.copyWith(fontSize: body.fontSize! * 1.15),
          2: heading.copyWith(fontSize: body.fontSize! * 1.08),
          3: heading,
          4: heading,
          5: heading,
          6: heading,
        },
        levelPaddings: {
          1: headingPadding(AppSpacing.md),
          2: headingPadding(AppSpacing.md),
          3: headingPadding(AppSpacing.sm),
          4: headingPadding(AppSpacing.sm),
          5: headingPadding(AppSpacing.sm),
          6: headingPadding(AppSpacing.sm),
        },
      ),
      blockQuote: BlockQuoteStyle(
        barColor: colors.border.secondary,
        barWidth: 2.w,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        textStyle: body.copyWith(fontStyle: FontStyle.italic),
      ),
      list: ListStyle(
        bulletColor: body.color,
        markerTextStyle: body,
        indent: AppSpacing.lg,
        gapAfterMarker: AppSpacing.sm,
      ),
      table: TableStyle(
        headerTextStyle: body.copyWith(fontWeight: FontWeight.w600),
      ),
      link: LinkStyle(
        color: colors.text.base.white,
        decoration: TextDecoration.underline,
      ),
    );
  }
}
