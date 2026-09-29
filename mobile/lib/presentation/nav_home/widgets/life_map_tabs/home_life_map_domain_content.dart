import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

class HomeLifeMapDomainContent extends StatelessWidget {
  const HomeLifeMapDomainContent({
    required this.interpretationDeepDiveBloc,
    required this.onRetry,
    super.key,
  });

  final InterpretationDeepDiveBloc interpretationDeepDiveBloc;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: HomeKey.lifeMapDomainContent,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned(
            left: 0,
            bottom: 2.h,
            right: 0,
            child: Assets.images.lifemap.lifemapCarpetDecoration.image(),
          ),
          Positioned(
            left: 0,
            bottom: 24.h,
            child: Assets.images.lifemap.lifemapSun.image(height: 71.h),
          ),
          Positioned(
            right: 0,
            bottom: 32.h,
            child: Assets.images.imageLifemapStarburst.image(height: 104.h),
          ),

          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 16.w,
            ).copyWith(top: 16.h, bottom: 104.h),
            width: double.infinity,
            child:
                BlocBuilder<
                  InterpretationDeepDiveBloc,
                  InterpretationDeepDiveState
                >(
                  bloc: interpretationDeepDiveBloc,
                  buildWhen: (previous, current) => previous != current,
                  builder: (context, state) {
                    return AppStreamingMarkdownV2(
                      text: state.content,
                      isStreaming: state.isBusy,
                      revealText: state.isBusy,
                      isError: state.status.isFailure,
                      onRetryWhenError: onRetry,
                      waitingLabel: AppLocalizations.of(
                        context,
                      )!.conversationDetailChartGuidanceLabel,
                      indicatorColor: context.appColors.text.onPrimary,
                      bodyStyle: _markdownBodyStyle(context),
                      styleSheet: _markdownStyle(context),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  TextStyle _markdownBodyStyle(BuildContext context) =>
      AppTypography.of(context).body.text4Intrinsic.copyWith(
        color: context.appColors.text.onPrimary,
        height: 1.4,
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
        textStyle: body.copyWith(
          color: colors.text.secondary,
          fontStyle: FontStyle.italic,
        ),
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
        color: colors.text.onPrimary,
        decoration: TextDecoration.underline,
      ),
    );
  }
}
