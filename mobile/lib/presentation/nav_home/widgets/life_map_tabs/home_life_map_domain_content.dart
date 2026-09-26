import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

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
                    return AppStreamingMarkdown(
                      text: state.content,
                      isStreaming: state.isBusy,
                      revealText: state.isBusy,
                      isError: state.status.isFailure,
                      onRetryWhenError: onRetry,
                      waitingLabel: AppLocalizations.of(
                        context,
                      )!.conversationDetailChartGuidanceLabel,
                      indicatorColor: context.appColors.text.onPrimary,
                      styleSheet: _markdownStyle(context),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final colors = context.appColors;
    final body = AppTypography.of(
      context,
    ).body.text4Intrinsic.copyWith(color: colors.text.onPrimary, height: 1.4);
    final heading = body.copyWith(fontWeight: FontWeight.w600);

    EdgeInsets headingPadding(double top) =>
        EdgeInsets.only(top: top, bottom: AppSpacing.xs);

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      h1: heading.copyWith(fontSize: body.fontSize! * 1.15),
      h2: heading.copyWith(fontSize: body.fontSize! * 1.08),
      h3: heading,
      h4: heading,
      h5: heading,
      h6: heading,
      h1Padding: headingPadding(AppSpacing.md),
      h2Padding: headingPadding(AppSpacing.md),
      h3Padding: headingPadding(AppSpacing.sm),
      h4Padding: headingPadding(AppSpacing.sm),
      h5Padding: headingPadding(AppSpacing.sm),
      h6Padding: headingPadding(AppSpacing.sm),
      strong: body.copyWith(fontWeight: FontWeight.w600),
      em: body.copyWith(fontStyle: FontStyle.italic),
      blockquote: body.copyWith(
        color: colors.text.secondary,
        fontStyle: FontStyle.italic,
      ),
      blockquotePadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: colors.border.secondary, width: 2.w),
        ),
      ),
      listBullet: body,
      listIndent: AppSpacing.lg,
      listBulletPadding: EdgeInsets.only(right: AppSpacing.sm),
      tableHead: body.copyWith(fontWeight: FontWeight.w600),
      tableBody: body,
      a: body.copyWith(
        color: colors.text.onPrimary,
        decoration: TextDecoration.underline,
      ),
      pPadding: EdgeInsets.zero,
      blockSpacing: AppSpacing.sm,
    );
  }
}
