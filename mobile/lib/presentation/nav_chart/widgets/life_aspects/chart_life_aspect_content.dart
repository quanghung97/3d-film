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
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'chart_life_aspect_preview.dart';

/// The selected Life Aspect's streamed reading (Figma `Text` `2174:27435`),
/// set straight on the night sky rather than on a card.
class ChartLifeAspectContent extends StatelessWidget {
  const ChartLifeAspectContent({
    required this.interpretationDeepDiveBloc,
    required this.onRetry,
    this.horizontalPadding,
    super.key,
  });

  final InterpretationDeepDiveBloc interpretationDeepDiveBloc;
  final VoidCallback onRetry;
  final double? horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ChartKey.lifeAspectContent,
      width: double.infinity,
      padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
      child:
          BlocBuilder<InterpretationDeepDiveBloc, InterpretationDeepDiveState>(
            bloc: interpretationDeepDiveBloc,
            buildWhen: (previous, current) => previous != current,
            builder: (context, state) {
              return AuthUserWrapper(
                builder: (context, user) {
                  final previewEnabled =
                      !user.isPro &&
                      interpretationDeepDiveBloc.domain !=
                          InterpretationDomain.summary &&
                      !state.status.isFailure;
                  final bodyStyle = AppReadingMarkdownStyle.body(context);
                  return ChartLifeAspectPreview(
                    enabled: previewEnabled,
                    bodyStyle: bodyStyle,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding ?? 12.w,
                    ),
                    child: AppStreamingMarkdownV2(
                      surface: AppMarkdownSurface.dark,
                      text: state.content,
                      isStreaming: state.isBusy,
                      revealText: state.isBusy,
                      tapToSkip: !previewEnabled,
                      isError: state.status.isFailure,
                      onRetryWhenError: onRetry,
                      errorSurface: StreamingErrorSurface.conversationDark,
                      waitingLabel: AppLocalizations.of(
                        context,
                      )!.conversationDetailChartGuidanceLabel,
                      indicatorColor:
                          context.appColors.text.base.whiteSecondary,
                      bodyStyle: bodyStyle,
                      styleSheet: AppReadingMarkdownStyle.styleSheet(context),
                    ),
                  );
                },
              );
            },
          ),
    );
  }
}
