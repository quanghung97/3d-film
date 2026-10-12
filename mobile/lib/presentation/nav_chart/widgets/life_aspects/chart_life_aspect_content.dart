import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_reading_markdown_style.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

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
                bodyStyle: AppReadingMarkdownStyle.body(context),
                styleSheet: AppReadingMarkdownStyle.styleSheet(context),
              );
            },
          ),
    );
  }
}
