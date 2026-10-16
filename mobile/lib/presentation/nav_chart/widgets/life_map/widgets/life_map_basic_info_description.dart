import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

class LifeMapBasicInfoDescription extends StatelessWidget {
  const LifeMapBasicInfoDescription({
    required this.kind,
    required this.status,
    this.meaning,
    this.textKey,
    this.textAlign,
    this.textStyle,
    super.key,
  });

  final LifeMapBasicInfoKind kind;
  final AppBlocStatus status;
  final String? meaning;
  final Key? textKey;
  final TextAlign? textAlign;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style =
        textStyle ??
        context.textTheme.body.text4Normal140.copyWith(
          color: context.appColors.text.base.white,
        );
    if (status == AppBlocStatus.initial || status == AppBlocStatus.loading) {
      final white = context.appColors.text.base.white;
      return SizedBox(
        key: ChartKey.basicInfoLoading(kind.name),
        width: double.infinity,
        child: ExcludeSemantics(
          child: AppShimmerV2(
            baseColor: white.withValues(alpha: 0.08),
            highlightColor: white.withValues(alpha: 0.24),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DescriptionSkeletonLine(widthFactor: 1),
                _DescriptionSkeletonLine(widthFactor: 0.92),
                _DescriptionSkeletonLine(widthFactor: 0.68),
              ],
            ),
          ),
        ),
      );
    }
    if (status == AppBlocStatus.failure) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.lifeMapBasicInfoFailure,
            key: ChartKey.basicInfoStatus(kind.name),
            style: style,
          ),
          SizedBox(height: AppSpacing.sm),
          AppButton(
            buttonKey: ChartKey.basicInfoRetry(kind.name),
            label: l10n.tryAgain,
            variant: AppButtonVariant.link,
            onPressed: () => context.read<LifeMapBasicInfoCubit>().retry(kind),
          ),
        ],
      );
    }
    return Text(
      meaning?.trim().isNotEmpty == true
          ? meaning!
          : l10n.lifeMapChartValueUnavailable,
      key: textKey ?? ChartKey.basicInfoStatus(kind.name),
      style: style,
      textAlign: textAlign,
    );
  }
}

class _DescriptionSkeletonLine extends StatelessWidget {
  const _DescriptionSkeletonLine({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 19.6.h,
    child: Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: Container(
          height: 10.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xxs),
          ),
        ),
      ),
    ),
  );
}
